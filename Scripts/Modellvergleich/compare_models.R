# Run after refit_a1.R. All reported effects use incidence per 100,000.
source("Scripts/Modellvergleich/comparison_setup.R")
suppressPackageStartupMessages(library(ggplot2))

nb <- readRDS(file.path(DIR_CLEAN, "kreis_nb.rds"))
degree <- lengths(nb$nb)
adj <- Matrix::sparseMatrix(i = rep(seq_along(degree), degree), j = unlist(nb$nb),
                            x = rep(1 / degree, degree))
set.seed(20261121)
permutations <- replicate(999, sample.int(length(degree)))
manifest <- readRDS(file.path(out, "a1_sample.rds"))
scales <- c(LMM1 = "Gaussian incidence", LMM2 = "Gaussian incidence",
            LMM3 = "Gaussian log1p incidence", LMM4 = "Gaussian log1p incidence", A1 = "NB2 cases")

# Average each age-specific rate over the same 400 district covariate profiles.
standardized_rate <- function(m, nm, x, age) {
  par <- m$fit$par
  beta <- which(names(par) == "beta")
  theta <- which(names(par) == "theta")
  disp <- which(names(par) == "betadisp")
  eta <- as.vector(x %*% par[beta])
  gradient <- numeric(length(par))
  if (nm %in% c("LMM1", "LMM2")) {
    gradient[beta] <- colMeans(x)
    return(list(rate = mean(eta), gradient = gradient))
  }
  rank1 <- length(theta) > 1L
  re <- if (rank1) par[theta[age]] else exp(par[theta])
  # Gaussian dispersion coefficients are log residual standard deviations.
  error_var <- if (nm == "A1") 0 else exp(2 * par[disp[age]])
  exp_mean <- exp(eta + (re^2 + error_var) / 2)
  if (nm == "A1") exp_mean <- 1e5 * exp_mean
  gradient[beta] <- colMeans(x * exp_mean)
  gradient[theta[if (rank1) age else 1L]] <- mean(exp_mean) * (if (rank1) re else re^2)
  if (nm != "A1") gradient[disp[age]] <- mean(exp_mean) * error_var
  list(rate = mean(exp_mean) - if (nm == "A1") 0 else 1, gradient = gradient)
}

verification <- information <- diagnostics <- age_variances <- age_correlations <- effects <- tests <- list()
for (w in WAVES) {
  d <- wave_sample(w)
  expected <- manifest[phase == w]
  stopifnot(identical(as.list(d[names(expected)]), as.list(expected)))
  x <- offset_model(d)
  age <- as.integer(d$grp)
  district <- match(d$ags, nb$ags)
  cell <- cbind(district, age)
  stopifnot(all(table(district, age) == 1L))
  fits <- readRDS(file.path(out, paste0(w, "_models.rds")))
  fits$A1 <- readRDS(file.path(comparison, paste0(w, "_A1.rds")))

  kt_levels <- levels(d$kt)
  designs <- lapply(kt_levels, function(kt_level) {
    new <- d
    new$kt <- factor(kt_level, kt_levels)
    offset_model(new)
  })
  for (nm in model_names) {
    m <- fits[[nm]]
    key <- paste(w, nm)
    frame <- model.frame(m)
    response <- model.response(frame)
    inputs <- c("grp", "ags", "kt", "state", "z_sgb2", "z_p65", "z_ltour")
    raw <- nm %in% c("LMM1", "LMM2")
    same_rows <- identical(rownames(frame), rownames(d))
    same_x <- identical(model.matrix(m), x)
    same_values <- all(vapply(inputs, function(v) identical(frame[[v]], d[[v]]), logical(1)))
    same_exposure <- if (nm == "A1") identical(model.offset(frame), d$lpop) else
      is.null(model.offset(frame)) && isTRUE(all.equal(d$cuminc, d$cases / d$pop_rki * 1e5))
    expected_y <- if (nm == "A1") d$cases else if (raw) d$cuminc else log1p(d$cuminc)
    stopifnot(same_rows, same_x, same_values, same_exposure, identical(unname(response), expected_y),
              is.null(model.weights(frame)), converged(m))
    verification[[key]] <- data.table(wave = w, model = nm, rows = nobs(m), fixed_columns = ncol(x),
      same_rows = same_rows, same_design = same_x, same_covariates = same_values, same_exposure = same_exposure)

    ll <- logLik(m)
    information[[key]] <- data.table(wave = w, model = nm, likelihood_scale = scales[[nm]],
      logLik = as.numeric(ll), parameters = attr(ll, "df"), n_bic = nobs(m), AIC = AIC(m), BIC = BIC(m))

    random_var <- diag(district_cov(m))[age]
    fitted_native <- fitted(m)
    eta <- as.vector(x %*% fixef(m)$cond)
    dispersion <- predict(m, type = "disp")
    if (nm %in% c("LMM3", "LMM4")) {
      expected_sd <- exp(as.vector(fixef(m)$disp))[age]
      stopifnot(isTRUE(all.equal(as.vector(dispersion), expected_sd)))
    }
    if (nm == "A1") {
      unit <- 1e5 / d$pop_rki
      conditional <- fitted_native * unit
      native_variance <- fitted_native + fitted_native^2 / dispersion
      incidence_variance <- native_variance * unit^2
      marginal <- exp(eta + random_var / 2) * 1e5
    } else {
      native_variance <- dispersion^2
      if (raw) {
        conditional <- fitted_native
        marginal <- eta
        incidence_variance <- native_variance
      } else {
        conditional <- expm1(fitted_native + native_variance / 2)
        incidence_variance <- (1 + conditional)^2 * expm1(native_variance)
        marginal <- expm1(eta + (native_variance + random_var) / 2)
      }
    }
    r_native <- (response - fitted_native) / sqrt(native_variance)
    r <- (d$cuminc - conditional) / sqrt(incidence_variance)
    r_age <- matrix(NA_real_, length(degree), length(GR_COARSE))
    r_age[cell] <- r
    cross_age <- cor(r_age)
    pair <- which(lower.tri(cross_age), arr.ind = TRUE)
    age_correlations[[key]] <- data.table(wave = w, model = nm,
      age_a = GR_COARSE[pair[, 2]], age_b = GR_COARSE[pair[, 1]], correlation = cross_age[pair])
    z <- rowMeans(r_age)
    z <- z - mean(z)
    moran_i <- sum(z * (adj %*% z)) / sum(z^2)
    z_perm <- matrix(z[permutations], nrow = length(z))
    moran_perm <- colSums(z_perm * as.matrix(adj %*% z_perm)) / sum(z^2)
    diagnostics[[key]] <- data.table(
      wave = w, model = nm, moran_i = moran_i, moran_p_positive = (1 + sum(moran_perm >= moran_i)) / 1000,
      residual_incidence_skew = mean((r - mean(r))^3) / sd(r)^3, residual_incidence_abs_gt3 = mean(abs(r) > 3),
      residual_native_abs_gt3 = mean(abs(r_native) > 3),
      mean_abs_cross_age_residual_correlation = mean(abs(cross_age[pair])),
      negative_conditional_means = sum(conditional < 0), negative_marginal_means = sum(marginal < 0))
    age_variances[[key]] <- data.table(age_group = d$grp, dispersion, native_variance, incidence_variance,
                                      random_var, r, r_native)[,
      .(dispersion = dispersion[1], median_native_residual_variance = median(native_variance),
        median_incidence_residual_variance = median(incidence_variance),
        random_effect_variance_native = random_var[1], conditional_incidence_pearson_sd = sd(r),
        conditional_native_pearson_sd = sd(r_native)), by = age_group][, `:=`(
          wave = w, model = nm, dispersion_parameter = if (nm == "A1") "NB2 theta" else "Gaussian SD")]

    vc <- m$sdr$cov.fixed
    stopifnot(identical(colnames(vc), names(m$fit$par)))
    estimates <- vector("list", 3L * length(GR_COARSE))
    log_irr <- rd <- rep(NA_real_, length(estimates))
    g_log <- g_rd <- matrix(NA_real_, length(estimates), nrow(vc))
    for (a in seq_along(GR_COARSE)) {
      rates <- lapply(designs, function(xx) standardized_rate(m, nm, xx[age == a, , drop = FALSE], a))
      ref <- rates[[1]]
      for (t in 2:4) {
        i <- (t - 2L) * length(GR_COARSE) + a
        alt <- rates[[t]]
        rd[i] <- alt$rate - ref$rate
        g_rd[i, ] <- alt$gradient - ref$gradient
        rd_se <- sqrt(drop(g_rd[i, ] %*% vc %*% g_rd[i, ]))
        if (min(ref$rate, alt$rate) > 0) {
          log_irr[i] <- log(alt$rate / ref$rate)
          g_log[i, ] <- alt$gradient / alt$rate - ref$gradient / ref$rate
        }
        log_se <- sqrt(drop(g_log[i, ] %*% vc %*% g_log[i, ]))
        estimates[[i]] <- data.table(wave = w, model = nm, age_group = GR_COARSE[a],
          contrast = paste0("T", t, " vs T1"), reference_rate = ref$rate, contrast_rate = alt$rate,
          irr = exp(log_irr[i]), irr_lower95 = exp(log_irr[i] - qnorm(.975) * log_se),
          irr_upper95 = exp(log_irr[i] + qnorm(.975) * log_se),
          rd = rd[i], rd_lower95 = rd[i] - qnorm(.975) * rd_se, rd_upper95 = rd[i] + qnorm(.975) * rd_se)
      }
    }
    effects[[key]] <- rbindlist(estimates)
    # Test equality across ages for all three contrasts on each common effect scale.
    difference <- matrix(0, 18L, 21L)
    other <- which(rep(seq_along(GR_COARSE), 3) != 1L)
    reference <- 1L + (other - 1L) %/% length(GR_COARSE) * length(GR_COARSE)
    difference[cbind(seq_along(other), other)] <- 1
    difference[cbind(seq_along(other), reference)] <- -1
    tests[[key]] <- rbindlist(lapply(c("log IRR", "RD"), function(effect_scale) {
      b <- if (effect_scale == "log IRR") log_irr else rd
      g <- if (effect_scale == "log IRR") g_log else g_rd
      statistic <- NA_real_
      if (all(is.finite(b))) {
        delta <- drop(difference %*% b)
        j <- difference %*% g
        statistic <- drop(crossprod(delta, solve(j %*% vc %*% t(j), delta)))
      }
      data.table(wave = w, model = nm, effect_scale = effect_scale, df = nrow(difference),
                 chi_square = statistic, p = pchisq(statistic, nrow(difference), lower.tail = FALSE))
    }))
  }
}

info <- rbindlist(information)
info[, `:=`(delta_AIC = if (.N > 1) AIC - min(AIC) else NA_real_,
             delta_BIC = if (.N > 1) BIC - min(BIC) else NA_real_), by = .(wave, likelihood_scale)]
tests <- rbindlist(tests)
tests[, p_holm := p.adjust(p, method = "holm", n = length(WAVES)), by = .(model, effect_scale)]
effects <- rbindlist(effects)
diag <- rbindlist(diagnostics)

# Confirm that standardization recovers the original A1 log-IRR interaction test.
archived <- fread(file.path(DIR_TAB_ARCHIV, "a1faktor_tests.csv"))[test == "alle Typen", .(wave, original = chi2)]
checked <- merge(archived, tests[model == "A1" & effect_scale == "log IRR"], by = "wave")
stopifnot(nrow(checked) == length(WAVES), max(abs(checked$original - checked$chi_square)) < 0.2)
ref <- effects[model == "A1"]
agreement <- merge(effects[model != "A1"], ref[, .(wave, age_group, contrast, a1_irr = irr,
  a1_significant = irr_lower95 > 1 | irr_upper95 < 1)], by = c("wave", "age_group", "contrast"))
agreement <- agreement[, .(comparisons = sum(is.finite(irr)),
  same_direction = sum(sign(irr - 1) == sign(a1_irr - 1), na.rm = TRUE),
  same_pointwise_ci_decision = sum((irr_lower95 > 1 | irr_upper95 < 1) == a1_significant, na.rm = TRUE),
  median_absolute_irr_difference = median(abs(irr - a1_irr), na.rm = TRUE)), by = .(model)]

fwrite(rbindlist(verification), file.path(comparison, "comparison_sample_checks.csv"))
fwrite(info, file.path(comparison, "information_criteria.csv"))
fwrite(diag, file.path(comparison, "residual_comparison.csv"))
fwrite(rbindlist(age_variances), file.path(comparison, "age_variance.csv"))
fwrite(rbindlist(age_correlations), file.path(comparison, "cross_age_residual_correlation.csv"))
fwrite(effects, file.path(comparison, "kreistyp_effects.csv"))
fwrite(tests, file.path(comparison, "joint_age_tests.csv"))
fwrite(agreement, file.path(comparison, "a1_effect_agreement.csv"))

effects[, `:=`(age_group = factor(age_group, rev(GR_COARSE)), model = factor(model, model_names))]
for (w in WAVES) for (effect in c("irr", "rd")) {
  plot_data <- effects[wave == w]
  p <- ggplot(plot_data, aes(x = .data[[effect]], y = age_group, colour = model)) +
    geom_vline(xintercept = if (effect == "irr") 1 else 0, linewidth = .35, colour = "grey45") +
    geom_pointrange(aes(xmin = .data[[paste0(effect, "_lower95")]],
                        xmax = .data[[paste0(effect, "_upper95")]]),
                    position = position_dodge(width = .7), linewidth = .4, size = 1.2) +
    facet_wrap(vars(contrast), nrow = 1, scales = if (effect == "rd") "free_x" else "fixed") +
    labs(title = w, x = if (effect == "irr") "Incidence rate ratio" else "Incidence rate difference per 100,000",
         y = "Age group", colour = NULL) + theme_minimal(base_size = 12) +
    theme(legend.position = "bottom")
  if (effect == "irr") p <- p + scale_x_log10()
  ggsave(file.path(comparison, paste0("forest_", w, "_", effect, ".png")), p, width = 11, height = 5.5, dpi = 160)
}
p <- ggplot(diag, aes(wave, moran_i, group = model, colour = model)) +
  geom_line() + geom_point() + labs(x = "Wave", y = "Moran's I", colour = NULL) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")
ggsave(file.path(comparison, "moran_comparison.png"), p, width = 6.5, height = 4, dpi = 160)
