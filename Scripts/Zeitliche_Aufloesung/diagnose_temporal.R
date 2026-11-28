# Diagnose and compare existing fits without estimating temporal extensions.
source("Scripts/Zeitliche_Aufloesung/temporal_inputs.R")
suppressPackageStartupMessages(library(ggplot2))
nb <- readRDS(file.path(DIR_CLEAN, "kreis_nb.rds"))
ags <- nb$ags
district_order <- ags
degree <- lengths(nb$nb)
adj <- Matrix::sparseMatrix(i = rep(seq_along(degree), degree), j = unlist(nb$nb),
                            x = rep(1 / degree, degree))
set.seed(20261121)
permutation <- replicate(999L, sample.int(length(ags)))
moran <- function(r) {
  z <- r - mean(r)
  j <- sum(z * (adj %*% z)) / sum(z^2)
  zp <- matrix(z[permutation], nrow = length(z))
  perm <- colSums(zp * as.matrix(adj %*% zp)) / sum(z^2)
  c(moran_i = j, p_positive = (1 + sum(perm >= j)) / 1000)
}
write_table <- function(x, name) fwrite(x, file.path(model_out, paste0(name, ".csv")))

# Keep all time pairs of each resampled district together for the ACF intervals.
set.seed(20261128)
groups <- split(cv$ags, as.character(cv$kt))
draws <- 999L
bootstrap_weights <- rmultinom(draws, length(ags), rep(1, length(ags)))
type_weights <- lapply(groups, function(g) rmultinom(draws, length(g), rep(1, length(g))))
calendar_acf <- function(x) {
  periods <- unique(x[, .(start, end, duration)])[order(start)]
  mid <- (as.numeric(periods$start) + as.numeric(periods$end)) / 2
  ij <- combn(nrow(periods), 2L)
  gaps <- mid[ij[2L, ]] - mid[ij[1L, ]]
  cell <- cbind(match(x$ags, ags), match(x$start, periods$start))
  z <- matrix(NA_real_, length(ags), nrow(periods))
  z[cell] <- x$r
  stopifnot(!anyNA(z))
  z <- sweep(z, 2L, colMeans(z))
  rbindlist(lapply(sort(unique(gaps)), function(gap) {
    take <- gaps == gap
    a <- z[, ij[1L, take], drop = FALSE]
    b <- z[, ij[2L, take], drop = FALSE]
    moments <- rbind(rowSums(a * b), rowSums(a^2), rowSums(b^2))
    totals <- rowSums(moments)
    rho <- totals[1L] / sqrt(totals[2L] * totals[3L])
    pooled <- moments %*% bootstrap_weights
    ci <- quantile(pooled[1L, ] / sqrt(pooled[2L, ] * pooled[3L, ]), c(.025, .975), names = FALSE)
    data.table(lag_days = gap, lag_weeks = gap / 7, paired_periods = sum(take),
      full_duration_pairs = sum(periods$duration[ij[1L, take]] == periods$duration[ij[2L, take]]),
      district_pairs = sum(take) * length(ags), rho = rho, lower95_district = ci[1L], upper95_district = ci[2L])
  }))
}

# Time-specific observed/expected contrasts assess deviations from constant Kreistyp ratios.
calibration <- function(d) {
  dates <- sort(unique(d$start))
  by_type <- lapply(names(groups), function(type) {
    x <- d[kt == type]
    ids <- groups[[type]]
    cell <- cbind(match(x$start, dates), match(x$ags, ids))
    obs <- mu <- matrix(NA_real_, length(dates), length(ids))
    obs[cell] <- x$cases
    mu[cell] <- x$mu
    stopifnot(!anyNA(obs), !anyNA(mu), all(mu > 0))
    list(log_oe = log(rowSums(obs)) - log(rowSums(mu)),
      boot = log(obs %*% type_weights[[type]]) - log(mu %*% type_weights[[type]]),
      cases = rowSums(obs), expected = rowSums(mu))
  })
  rbindlist(lapply(2:4, function(i) {
    delta <- by_type[[i]]$boot - by_type[[1L]]$boot
    alpha <- .05 / length(dates)
    ci <- t(apply(delta, 1L, function(v) {
      if (sum(!is.na(v)) < .95 * draws) return(c(NA_real_, NA_real_))
      quantile(v, c(alpha / 2, 1 - alpha / 2), type = 1L, na.rm = TRUE, names = FALSE)
    }))
    rate <- by_type[[i]]$log_oe - by_type[[1L]]$log_oe
    rate[is.nan(rate)] <- NA_real_
    data.table(start = dates, contrast = paste0(substr(names(groups)[i], 1, 2), " vs T1"),
      cases = by_type[[i]]$cases, expected = by_type[[i]]$expected,
      ref_cases = by_type[[1L]]$cases, ref_expected = by_type[[1L]]$expected,
      log_oe_ratio = rate, simultaneous_lower = ci[, 1L], simultaneous_upper = ci[, 2L],
      bootstrap_defined = rowSums(!is.na(delta)))
  }))
}

age_diagnostics <- acf <- spatial <- cross_age <- bin_cross_age <- bin_spatial <- time_check <- effects <- fits <- list()
for (w in WAVES) for (model in c("A1", "B1", "C1")) {
  path <- if (model == "A1") file.path(comparison, paste0(w, "_A1.rds")) else
    file.path(model_out, paste0(model, "_", w, ".rds"))
  key <- paste(model, w)
  if (!file.exists(path)) {
    fits[[key]] <- data.table(model = model, wave = w, status = "No accepted fit")
    next
  }
  m <- readRDS(path)
  if (model == "A1") {
    d <- as.data.table(wave_sample(w), keep.rownames = "row_id")
    d[, `:=`(exposure = pop_rki * n_weeks, start = wave_info[id == w, start],
              end = wave_info[id == w, end], duration = n_weeks)]
    x <- offset_model(d)
  } else {
    sample <- temporal_sample(w, model)
    x <- Matrix::sparse.model.matrix(fixed_temporal, sample)
    d <- as.data.table(sample, keep.rownames = "row_id")
  }
  beta <- fixef(m)$cond
  stopifnot(converged(m), identical(d$row_id, rownames(model.frame(m))),
            identical(colnames(x), names(beta)))
  fits[[key]] <- data.table(model = model, wave = w, status = "Converged", rows = nrow(d),
    periods = uniqueN(d$start), fixed_columns = length(beta), code = m$fit$convergence,
    positive_hessian = m$sdr$pdHess, theta_fixed = attr(m, "theta_fix"),
    max_abs_gradient = max(abs(m$sdr$gradient.fixed)))
  eta <- as.vector(x %*% beta) + d$lpop
  age <- match(d$grp, GR_COARSE)
  groups_age <- paste0("grp", GR_COARSE)
  u <- ranef(m, condVar = FALSE)$cond$ags
  loadings <- as.vector(m$fit$par[names(m$fit$par) == "theta"])
  stopifnot(length(loadings) == length(GR_COARSE), identical(colnames(u), groups_age))
  # The installed version returns the rank-one latent score in the first ranef column.
  effect <- u[[1L]][match(d$ags, rownames(u))] * loadings[age]
  mu <- exp(eta + effect)
  stopifnot(isTRUE(all.equal(mu, as.vector(fitted(m)), tolerance = 1e-7)))
  theta <- exp(as.vector(fixef(m)$disp))[age]
  variance <- mu + mu^2 / theta
  re_var <- diag(district_cov(m))[age]
  stopifnot(isTRUE(all.equal(unname(re_var), loadings[age]^2)))
  d[, `:=`(mu = mu, variance = variance, r = (cases - mu) / sqrt(variance), theta = theta, re_var = re_var)]
  roll <- d[, .(r = sum(cases - mu) / sqrt(sum(variance))), by = .(ags, grp)]
  age_diagnostics[[key]] <- d[, .(theta = theta[1L], rows = .N, mean_pearson = mean(r),
    mean_squared_pearson = mean(r^2), abs_pearson_gt3 = mean(abs(r) > 3),
    observed_zero = mean(cases == 0), expected_zero = mean(dnbinom(0, mu = mu, size = theta)),
    rank1_district_variance = re_var[1L]),
    by = grp][, `:=`(model = model, wave = w)]
  wave_matrix <- matrix(NA_real_, length(ags), length(GR_COARSE))
  wave_matrix[cbind(match(roll$ags, ags), match(roll$grp, GR_COARSE))] <- roll$r
  stopifnot(!anyNA(wave_matrix))
  correlation <- cor(wave_matrix)
  ipairs <- which(lower.tri(correlation), arr.ind = TRUE)
  cross_age[[key]] <- data.table(model = model, wave = w, age1 = GR_COARSE[ipairs[, 1L]],
    age2 = GR_COARSE[ipairs[, 2L]], rho = correlation[ipairs])
  spatial[[key]] <- as.data.table(as.list(moran(rowMeans(wave_matrix))))[,
    `:=`(model = model, wave = w, mean_abs_cross_age_rho = mean(abs(correlation[ipairs])))]

  # Standardize each counterfactual Kreistyp over the same district-age wave exposure targets.
  ref <- levels(d$kt)
  ref_population <- d[, .(exposure = sum(exposure)), by = .(ags, grp)]
  vc <- vcov(m)$cond
  effects[[key]] <- rbindlist(lapply(2:4, function(i) {
    term <- paste0(groups_age, ":kt", ref[i])
    original <- coef_by_type <- matrix(0, length(GR_COARSE), 4L)
    for (j in 2:4) coef_by_type[, j] <- beta[paste0(groups_age, ":kt", ref[j])]
    original <- coef_by_type[cbind(age, as.integer(d$kt))]
    ref_mu <- exp(eta - original + re_var / 2)
    target <- d[, .(ref_counts = sum(ref_mu[.I]),
                    comparison_counts = sum(ref_mu[.I] * exp(coef_by_type[age[.I], i]))),
                by = .(ags, grp)]
    target <- merge(target, ref_population, by = c("ags", "grp"))[,
      .(reference_rate = 1e5 * mean(ref_counts / exposure),
        comparison_rate = 1e5 * mean(comparison_counts / exposure)), by = grp]
    idx <- match(target$grp, GR_COARSE)
    b <- unname(beta[term[idx]])
    se <- unname(sqrt(diag(vc)[term[idx]]))
    stopifnot(max(abs(log(target$comparison_rate / target$reference_rate) - b)) < 1e-8)
    target[, `:=`(model = model, wave = w, contrast = paste0("T", i, " vs T1"),
      log_irr = b, se_log_irr = se, irr = exp(b), lower95 = exp(b - qnorm(.975) * se),
      upper95 = exp(b + qnorm(.975) * se))]
    target
  }))
  if (model == "A1") next

  acf[[key]] <- d[, calendar_acf(.SD), by = grp][, `:=`(model = model, basis = "native", wave = w)]
  if (model == "B1") {
    boundary <- wave_info[id == w, start]
    grid <- d[, .(r = sum(cases - mu) / sqrt(sum(variance)), start = min(start),
      end = max(end), duration = sum(duration)),
      by = .(ags, grp, grid_bin = as.integer(start - boundary) %/% 28L)]
    acf[[paste(key, "rolled")]] <- grid[, calendar_acf(.SD), by = grp][,
      `:=`(model = model, basis = "rolled to 4 weeks", wave = w)]
  }
  bin_spatial[[key]] <- d[, .(district_resid = mean(r)), by = .(start, end, ags)][,
    as.list(moran(district_resid[match(district_order, as.character(ags))])),
    by = .(start, end)][, `:=`(model = model, wave = w)]
  bin_cross_age[[key]] <- d[, {
    residual_matrix <- matrix(NA_real_, length(district_order), length(GR_COARSE))
    residual_matrix[cbind(match(ags, district_order), match(grp, GR_COARSE))] <- r
    stopifnot(!anyNA(residual_matrix))
    bin_cor <- cor(residual_matrix)
    .(mean_absolute_rho = mean(abs(bin_cor[lower.tri(bin_cor)])),
      max_absolute_rho = max(abs(bin_cor[lower.tri(bin_cor)])))
  }, by = .(start, end)][, `:=`(model = model, wave = w)]
  time_check[[key]] <- d[, calibration(.SD), by = grp][, `:=`(model = model, wave = w)]
}

status <- rbindlist(fits, fill = TRUE)
write_table(status, "fit_status")
attempt_files <- list.files(model_out, pattern = "^[BC]1_W[1-8]_attempts[.]csv$", full.names = TRUE)
write_table(rbindlist(lapply(attempt_files, fread), fill = TRUE), "fit_attempts")
all_effects <- rbindlist(effects)
write_table(all_effects, "wave_target_irr")
reference <- all_effects[model == "A1", .(wave, grp, contrast, a1_log_irr = log_irr,
  a1_se = se_log_irr, a1_lower = lower95, a1_upper = upper95)]
paired <- merge(all_effects[model != "A1"], reference, by = c("wave", "grp", "contrast"))
paired[, `:=`(log_irr_delta = log_irr - a1_log_irr, se_ratio = se_log_irr / a1_se,
              overlapping_ci = lower95 <= a1_upper & a1_lower <= upper95,
              same_ci_decision = (lower95 > 1 | upper95 < 1) == (a1_lower > 1 | a1_upper < 1))]
write_table(paired, "wave_irr_comparison")
write_table(rbindlist(age_diagnostics), "dispersion_by_age")
write_table(rbindlist(spatial), "moran_wave")
write_table(rbindlist(cross_age), "cross_age_wave")
write_table(rbindlist(bin_cross_age), "cross_age_by_bin")
write_table(rbindlist(bin_spatial), "moran_by_bin")
acf <- rbindlist(acf)
write_table(acf, "calendar_acf")
residual_ratios <- rbindlist(time_check)
write_table(residual_ratios, "time_kreistyp_calibration")
calibration_summary <- residual_ratios[, .(periods = .N, defined = sum(is.finite(log_oe_ratio)),
  max_abs_log_oe_ratio = max(abs(log_oe_ratio), na.rm = TRUE),
  opposite_signs = any(log_oe_ratio > 0, na.rm = TRUE) && any(log_oe_ratio < 0, na.rm = TRUE),
  intervals_exclude_zero = sum(simultaneous_lower > 0 | simultaneous_upper < 0, na.rm = TRUE),
  supported_reversal = any(simultaneous_lower > 0, na.rm = TRUE) &&
    any(simultaneous_upper < 0, na.rm = TRUE)), by = .(model, wave, grp, contrast)]
write_table(calibration_summary, "time_kreistyp_summary")

theme_set(theme_minimal(base_size = 11) + theme(panel.grid.minor = element_blank()))
p <- ggplot(acf[basis == "native" & lag_weeks <= 12], aes(lag_weeks, rho, colour = model)) +
  geom_hline(yintercept = 0, colour = "grey55") +
  geom_point(position = position_jitter(width = 0, height = 0), alpha = .55, size = 1.2) +
  facet_wrap(vars(wave), ncol = 4) + labs(x = "Calendar lag in weeks (bin midpoints)",
    y = "Residual correlation across district-period pairs", colour = "Model") +
  theme(legend.position = "bottom")
ggsave(file.path(model_out, "calendar_acf.png"), p, width = 10, height = 5.3, dpi = 160)
p <- ggplot(paired, aes(a1_log_irr, log_irr, colour = model)) +
  geom_abline(slope = 1, intercept = 0, colour = "grey55") + geom_point(alpha = .65, size = 1.35) +
  facet_wrap(vars(wave), ncol = 4) +
  labs(x = "A1 log IRR", y = "Temporal model log IRR", colour = "Model") +
  theme(legend.position = "bottom")
ggsave(file.path(model_out, "wave_target_irr.png"), p, width = 10, height = 5.3, dpi = 160)

write_table(data.table(
  item = c("B1 and C1", "Person-week exposure", "Residual ACF", "Moran and cross-age comparisons",
           "Time-varying Kreistyp screen", "IRR target", "Model fitting"),
  definition_or_limitation = c(
    "A separate NB2 fit per wave. Categorical age-by-period baselines, wave-constant age-by-Kreistyp effects, rank-one Kreis effects and age-specific dispersion.",
    "C1 uses the wave-start four-week grid and retains shorter edge bins. Alignment checks are descriptive.",
    "Conditional Pearson residuals are centered by period. Lags use actual bin midpoints and stay within waves. Pointwise Kreis bootstrap intervals ignore spatial dependence and refitting uncertainty.",
    "Wave residuals use summed conditional model variances under independence. Permutation p-values are exploratory. Per-bin diagnostics retain the native temporal resolution.",
    "Observed-to-expected ratios compare each Kreistyp with T1. Bootstrap percentiles retain district trajectories and adjust within each series across periods. Spatial dependence, model refitting and comparisons across series are outside these intervals.",
    "Rates are averaged equally across identical Kreis profiles on wave person-week exposure. The shared age-specific log contrast yields the model coefficient. Unadjusted model-based intervals and their overlap are descriptive. A formal difference test would require paired uncertainty.",
    "The NB2 likelihood is evaluated on A1 cases including fractional age allocations. The A1 dispersion boundary rule is retained. Attempts are recorded without cross-resolution AIC comparisons."
  )), "analysis_notes")
