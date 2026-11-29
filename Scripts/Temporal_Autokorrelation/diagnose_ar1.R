# Compare accepted AR fits and saved baselines without fitting or refitting.
source("Scripts/Temporal_Autokorrelation/ar1_setup.R")
write_table <- function(d, name) fwrite(d, file.path(ar_out, paste0(name, ".csv")))
ags <- readRDS(file.path(DIR_CLEAN, "kreis_nb.rds"))$ags
set.seed(20261128)
bootstrap_weights <- rmultinom(999L, length(ags), rep(1, length(ags)))
old_code <- parse("Scripts/Zeitliche_Aufloesung/diagnose_temporal.R")
acf_function <- Filter(function(e) is.call(e) && identical(e[[1]], quote(`<-`)) &&
  identical(e[[2]], quote(calendar_acf)), as.list(old_code))
stopifnot(length(acf_function) == 1L)
eval(acf_function[[1L]])

wald <- function(m, w, model) {
  beta <- fixef(m)$cond
  kt <- levels(model.frame(m)$kt)[-1L]
  terms <- as.vector(outer(paste0("grp", GR_COARSE, ":kt"), kt, paste0))
  index <- matrix(match(terms, names(beta)), nrow = length(GR_COARSE))
  stopifnot(!anyNA(index))
  alt <- as.vector(index[-1L, , drop = FALSE])
  ref <- rep(index[1L, ], each = length(GR_COARSE) - 1L)
  test <- matrix(0, length(alt), length(beta))
  test[cbind(seq_along(alt), alt)] <- 1
  test[cbind(seq_along(ref), ref)] <- -1
  effects <- drop(test %*% beta)
  v <- test %*% vcov(m)$cond %*% t(test)
  statistic <- drop(crossprod(effects, solve(v, effects)))
  data.table(model = model, wave = w, df = nrow(test), chi_square = statistic,
             p = pchisq(statistic, nrow(test), lower.tail = FALSE))
}
baseline_irr <- fread(file.path(model_out, "wave_target_irr.csv"))[wave %in% selected & model %in% c("A1", "B1")]
baseline_wald <- fread(file.path(comparison, "joint_age_tests.csv"))[
  model == "A1" & effect_scale == "log IRR", .(wave, archive_chi_square = chi_square, a1_holm_all8 = p_holm)]
status <- joint <- ar_parameters <- effects <- correlations <- list()
for (w in selected) {
  path <- function(suffix) file.path(ar_out, paste0(w, suffix))
  b1 <- read_b1(w)
  a1 <- readRDS(file.path(comparison, paste0(w, "_A1.rds")))
  joint[[paste("A1", w)]] <- wald(a1, w, "A1")
  joint[[paste("B1", w)]] <- wald(b1, w, "B1")
  timing <- fread(file.path(model_out, paste0("B1_", w, "_attempts.csv")))
  stopifnot(converged(b1))
  status[[paste("B1", w)]] <- data.table(model = "B1", wave = w, status = "converged",
    code = b1$fit$convergence, positive_hessian = b1$sdr$pdHess, n = nobs(b1),
    max_abs_gradient = max(abs(b1$sdr$gradient.fixed)), fixed_dispersion = attr(b1, "theta_fix"),
    accepted_seconds = tail(timing$seconds, 1L), completed_attempt_seconds = sum(timing$seconds),
    AIC = AIC(b1))
  history <- if (file.exists(path("_attempts.csv"))) fread(path("_attempts.csv")) else data.table()
  if (!file.exists(path("_B1_AR1.rds"))) {
    status[[paste("AR1", w)]] <- data.table(model = "B1-AR1", wave = w,
      status = if (nrow(history)) "no accepted fit" else "not run",
      completed_attempt_seconds = if (nrow(history)) sum(history$seconds, na.rm = TRUE) else NA_real_)
    next
  }

  m <- readRDS(path("_B1_AR1.rds"))
  d <- ar_sample(w, b1)
  check_b1_frame(m, d)
  re <- ranef(m, condVar = FALSE)$cond
  vc_re <- VarCorr(m)$cond
  stopifnot(converged(m), isTRUE(all.equal(getME(m, "X"), getME(b1, "X"))),
    identical(getME(m, "Xdisp"), getME(b1, "Xdisp")),
    setequal(names(re), c("ags", "kreis_age")), setequal(names(vc_re), names(re)))
  selected_attempt <- history[id == attr(m, "fit_attempt_id")]
  stopifnot(nrow(selected_attempt) == 1L, selected_attempt$status == "converged")
  b1_cap <- attr(b1, "theta_fix")
  ar_cap <- attr(m, "theta_fix")
  status[[paste("AR1", w)]] <- data.table(model = "B1-AR1", wave = w, status = "converged",
    code = m$fit$convergence, positive_hessian = m$sdr$pdHess, n = nobs(m),
    max_abs_gradient = max(abs(m$sdr$gradient.fixed)), fixed_dispersion = ar_cap,
    accepted_seconds = selected_attempt$seconds, completed_attempt_seconds = sum(history$seconds, na.rm = TRUE),
    AIC = AIC(m), delta_AIC_vs_B1 = AIC(m) - AIC(b1), same_dispersion_constraints = identical(b1_cap, ar_cap),
    accepted_runtime_ratio_vs_B1 = selected_attempt$seconds / tail(timing$seconds, 1L))
  joint[[paste("AR1", w)]] <- wald(m, w, "B1-AR1")

  ind <- attr(m, "ar1_parameter_index")
  block <- vc_re$kreis_age
  sd_ar <- unname(attr(block, "stddev")[1L])
  rho <- unname(attr(block, "correlation")[1L, 2L])
  theta <- getME(m, "theta")
  theta_ar <- theta[ind$kreis_age]
  from_theta <- function(x) x / sqrt(1 + x^2)
  stopifnot(abs(sd_ar - exp(theta_ar[1L])) < 1e-8, abs(rho - from_theta(theta_ar[2L])) < 1e-8,
            all(abs(diag(block) - sd_ar^2) < 1e-8))
  ti <- which(names(m$fit$par) == "theta")[ind$kreis_age]
  stopifnot(identical(names(m$fit$par), colnames(m$sdr$cov.fixed)))
  se <- sqrt(diag(m$sdr$cov.fixed))[ti]
  limits <- qnorm(c(.025, .975))
  rho_ci <- from_theta(theta_ar[2L] + limits * se[2L])
  sd_ci <- exp(theta_ar[1L] + limits * se[1L])
  ar_parameters[[w]] <- data.table(wave = w, weekly_rho = rho,
    rho_lower95 = rho_ci[1L], rho_upper95 = rho_ci[2L],
    stationary_sd = sd_ar, sd_lower95 = sd_ci[1L], sd_upper95 = sd_ci[2L],
    innovation_sd = sd_ar * sqrt(1 - rho^2))

  # Use the same population standardization as A1 and B1, integrating both Gaussian effects.
  beta <- fixef(m)$cond
  v <- vcov(m)$cond
  eta <- as.vector(getME(m, "X") %*% beta) + d$lpop
  age <- match(d$grp, GR_COARSE)
  group_levels <- levels(d$kt)
  load <- theta[ind$ags]
  stopifnot(max(abs(diag(vc_re$ags) - load^2)) < 1e-8)
  type_beta <- matrix(0, length(GR_COARSE), length(group_levels))
  terms <- paste0("grp", GR_COARSE, ":kt")
  for (i in 2:4) type_beta[, i] <- beta[paste0(terms, group_levels[i])]
  ref_mu <- exp(eta - type_beta[cbind(age, as.integer(d$kt))] + (load[age]^2 + sd_ar^2) / 2)
  data <- as.data.table(d)
  standard <- data[, .(rate = 1e5 * sum(ref_mu[.I]) / sum(exposure)), by = .(ags, grp)][,
    .(reference_rate = mean(rate)), by = grp]
  effects[[w]] <- rbindlist(lapply(2:4, function(i) {
    x <- copy(standard)
    names <- paste0(terms[match(x$grp, GR_COARSE)], group_levels[i])
    x[, `:=`(log_irr = unname(beta[names]), se_log_irr = unname(sqrt(diag(v)[names])))]
    x[, `:=`(model = "B1-AR1", wave = w, contrast = paste0("T", i, " vs T1"), irr = exp(log_irr),
      comparison_rate = reference_rate * exp(log_irr), lower95 = exp(log_irr + limits[1L] * se_log_irr),
      upper95 = exp(log_irr + limits[2L] * se_log_irr))]
    x
  }))

  # Compare conditional residuals and residuals marginal over the fitted AR process.
  ran <- re$ags
  fixed_rank <- eta + ran[[1L]][match(d$ags, rownames(ran))] * load[age]
  mu <- as.vector(fitted(m))
  theta_nb <- exp(as.vector(fixef(m)$disp))[age]
  mu_ar_marginal <- exp(fixed_rank + sd_ar^2 / 2)
  variance_ar_marginal <- mu_ar_marginal + mu_ar_marginal^2 * ((1 + 1 / theta_nb) * exp(sd_ar^2) - 1)
  data[, `:=`(mu = mu, variance = mu + mu^2 / theta_nb)]
  data[, r := (cases - mu) / sqrt(variance)]
  correl <- list(data[, calendar_acf(.SD), by = grp][, diagnostic := "Conditional weekly"])
  wave_start <- wave_info[id == w, start]
  rolled <- data[, .(r = sum(cases - mu) / sqrt(sum(variance)), start = min(start),
    end = max(end), duration = sum(duration)),
    by = .(ags, grp, block = as.integer(start - wave_start) %/% 28L)]
  correl[[2L]] <- rolled[, calendar_acf(.SD), by = grp][, diagnostic := "Conditional on C1 windows"]
  data[, r := (cases - mu_ar_marginal) / sqrt(variance_ar_marginal)]
  correl[[3L]] <- data[, calendar_acf(.SD), by = grp][, diagnostic := "Weekly marginal over AR component"]
  correlations[[w]] <- rbindlist(correl)[, wave := w]
}
write_table(rbindlist(status, fill = TRUE), "fit_comparison")
tests <- merge(rbindlist(joint), baseline_wald, by = "wave")
stopifnot(max(abs(tests[model == "A1", chi_square - archive_chi_square])) < .2)
tests[, p_holm_selected3 := if (.N == length(selected)) p.adjust(p, "holm") else NA_real_, by = model]
tests[, holm_decision_selected3 := p_holm_selected3 < .05]
tests[tests[model == "A1", .(wave, a1_decision_selected3 = holm_decision_selected3)], on = "wave",
  same_holm_decision_as_A1 := holm_decision_selected3 == i.a1_decision_selected3]
write_table(tests, "joint_age_tests")
all_irr <- rbindlist(c(list(baseline_irr), effects), use.names = TRUE)
write_table(all_irr, "wave_irr")
reference <- all_irr[model %in% c("A1", "B1"),
  .(wave, grp, contrast, reference_model = model, ref_beta = log_irr, ref_se = se_log_irr, ref_lo = lower95, ref_hi = upper95)]
comparison <- merge(all_irr[model != "A1"], reference, by = c("wave", "grp", "contrast"), allow.cartesian = TRUE)
comparison <- comparison[model != reference_model]
comparison[, `:=`(delta_log_irr = log_irr - ref_beta, se_ratio = se_log_irr / ref_se,
  interval_overlap = lower95 <= ref_hi & ref_lo <= upper95, direction_agreement = sign(log_irr) == sign(ref_beta),
  interval_decision_agreement = (lower95 > 1 | upper95 < 1) == (ref_lo > 1 | ref_hi < 1))]
write_table(comparison, "wave_irr_agreement")

if (length(correlations)) {
  write_table(rbindlist(ar_parameters), "ar_parameters")
  estimates <- rbindlist(correlations)
  write_table(estimates, "ar1_calendar_acf")
  keys <- c("wave", "grp", "lag_days", "lag_weeks")
  baseline <- baseline_acf[model == "B1" & wave %in% names(correlations)]
  baseline[, diagnostic := ifelse(basis == "native", "Conditional weekly", "Conditional on C1 windows")]
  cols <- c(keys, "diagnostic", "rho", "paired_periods", "district_pairs")
  paired <- merge(estimates[diagnostic != "Weekly marginal over AR component"],
                  baseline[, ..cols], by = c(keys, "diagnostic"), suffixes = c("_AR1", "_B1"))
  stopifnot(nrow(paired) == nrow(baseline), all(paired$paired_periods_AR1 == paired$paired_periods_B1),
            all(paired$district_pairs_AR1 == paired$district_pairs_B1))
  paired[, delta_rho := rho_AR1 - rho_B1]
  write_table(paired, "acf_B1_vs_AR1")
}
cat("Compared ", length(ar_parameters), " accepted AR(1) fits without optimization.\n", sep = "")
