# Audit saved Wald tests and record which comparisons hold dispersion constraints fixed.
source("Scripts/Temporal_Autokorrelation/validation_setup.R")
saved_tests <- fread(file.path(ar_out, "joint_age_tests.csv"))
saved_irr <- fread(file.path(ar_out, "wave_irr.csv"))
attempts <- fread(file.path(ar_out, "fit_comparison.csv"))
contrasts <- results <- attribution <- caps <- list()
for (w in validation_waves) {
  fitted <- list(A1 = read_a1(w), B1 = read_b1(w), `B1-AR1` = read_ar(w))
  d <- ar_sample(w, fitted$B1)
  check_b1_frame(fitted[["B1-AR1"]], d)
  stopifnot(isTRUE(all.equal(getME(fitted$B1, "X"), getME(fitted[["B1-AR1"]], "X"))),
    identical(getME(fitted$B1, "Xdisp"), getME(fitted[["B1-AR1"]], "Xdisp")))
  components <- lapply(names(fitted), function(model) joint_components(fitted[[model]], model == "A1"))
  names(components) <- names(fitted)
  for (nm in names(fitted)) {
    key <- paste(w, nm)
    z <- components[[nm]]
    statistic <- chi_square(z$delta, z$covariance)
    old <- saved_tests[wave == w & model == nm]
    stopifnot(nrow(old) == 1L, abs(statistic - old$chi_square) < 1e-8)
    compare <- copy(z$contrast$effect_keys)
    compare[, `:=`(estimate = drop(z$contrast$effects %*% z$b),
      se = sqrt(diag(z$contrast$effects %*% z$vc %*% t(z$contrast$effects))))]
    compare <- merge(compare, saved_irr[wave == w & model == nm], by = c("grp", "contrast"))
    se_error <- max(abs(compare$se - compare$se_log_irr))
    stopifnot(nrow(compare) == 21L, max(abs(compare$estimate - compare$log_irr)) < 1e-9, se_error < 1e-9)
    results[[key]] <- data.table(wave = w, model = nm, df = 18L, chi_square = statistic,
      p = pchisq(statistic, 18, lower.tail = FALSE), max_se_error = se_error)
    nonzero <- which(z$contrast$test != 0, arr.ind = TRUE)
    contrasts[[key]] <- data.table(wave = w, model = nm,
      contrast = z$contrast$test_keys$contrast[nonzero[, 1L]],
      age_vs_0_5 = z$contrast$test_keys$grp[nonzero[, 1L]],
      coefficient = colnames(z$contrast$test)[nonzero[, 2L]], weight = z$contrast$test[nonzero])
    caps[[key]] <- data.table(wave = w, model = nm, grp = GR_COARSE,
      fixed = dispersion_fixed(fitted[[nm]]), theta = exp(as.vector(fixef(fitted[[nm]])$disp)))
  }
  b <- components$B1
  ar <- components[["B1-AR1"]]
  cap_b1 <- dispersion_fixed(fitted$B1)
  cap_ar <- dispersion_fixed(fitted[["B1-AR1"]])
  same_caps <- identical(cap_b1, cap_ar) &&
    isTRUE(all.equal(as.vector(fixef(fitted$B1)$disp)[cap_b1], as.vector(fixef(fitted[["B1-AR1"]])$disp)[cap_ar]))
  stopifnot(identical(same_caps, attempts[wave == w & model == "B1-AR1", same_dispersion_constraints]))
  attribution[[w]] <- data.table(wave = w, same_caps = same_caps,
    ar_fixed_ages = paste(GR_COARSE[cap_ar], collapse = "|"),
    matched_B1_needed = !same_caps,
    wald_B1 = chi_square(b$delta, b$covariance),
    wald_AR1_estimates_B1_covariance = chi_square(ar$delta, b$covariance),
    wald_B1_estimates_AR1_covariance = chi_square(b$delta, ar$covariance),
    wald_AR1 = chi_square(ar$delta, ar$covariance),
    interpretation = if (same_caps) "AR block added with unrestricted NB dispersion in both fits"
      else "AR block and fixed NB dispersion differ. Separate attribution needs matched B1.")
}
test <- rbindlist(results)
stopifnot(all(vapply(split(test$wave, test$model), function(w) length(w) == 3L && setequal(w, selected), FALSE)))
test[, holm_selected3 := {
  ix <- order(p)
  ans <- numeric(.N)
  ans[ix] <- pmin(1, cummax(p[ix] * rev(seq_len(.N))))
  ans
}, by = model]
test <- merge(test, saved_tests[, .(model, wave, p_holm_selected3, a1_holm_all8)], by = c("wave", "model"))
stopifnot(max(abs(test$holm_selected3 - test$p_holm_selected3)) < 1e-9)
write_validation(test, "wald_validation")
write_validation(rbindlist(contrasts), "wald_contrast_matrix")
write_validation(rbindlist(caps), "dispersion_constraints")
write_validation(rbindlist(attribution), "wald_attribution_screen")
cat("Verified all nine joint tests, registered contrasts, covariance and three-wave Holm values.\n")

# Separate the cap-only and the AR additions once the matched B1 fits are available.
matched_waves <- validation_waves[validation_waves != "W8"]
matched <- setNames(lapply(matched_waves, function(w) {
  path <- file.path(validation_out, paste0(w, "_B1_matched.rds"))
  if (!file.exists(path)) return(NULL)
  m <- readRDS(path)
  ar <- read_ar(w)
  b1 <- read_b1(w)
  check_b1_frame(m, ar_sample(w, b1))
  stopifnot(converged(m), identical(dispersion_fixed(m), dispersion_fixed(ar)),
    all(as.vector(fixef(m)$disp)[dispersion_fixed(m)] == as.vector(fixef(ar)$disp)[dispersion_fixed(ar)]))
  c0 <- joint_components(b1)
  cm <- joint_components(m)
  ca <- joint_components(ar)
  data.table(wave = w,
    wald_B1 = chi_square(c0$delta, c0$covariance),
    wald_B1_matched = chi_square(cm$delta, cm$covariance),
    wald_AR1 = chi_square(ca$delta, ca$covariance),
    p_B1_matched = pchisq(chi_square(cm$delta, cm$covariance), 18L, lower.tail = FALSE),
    median_abs_log_irr_change_caps_only = median(abs(cm$contrast$effects %*% (cm$b - c0$b))),
    median_abs_log_irr_change_AR_with_caps_held = median(abs(cm$contrast$effects %*% (ca$b - cm$b))))
}), matched_waves)
available <- Filter(Negate(is.null), matched)
if (length(available)) {
  comparison_matched <- rbindlist(available)
  if (length(available) == length(matched_waves)) {
    # W8 already has matching constraints, so use its original free B1 test.
    p_all <- c(comparison_matched$p_B1_matched, test[wave == "W8" & model == "B1", p])
    comparison_matched[, p_holm_matched3 := p.adjust(p_all, "holm")[seq_len(.N)]]
    comparison_matched[, w8_p_holm_matched3 := tail(p.adjust(p_all, "holm"), 1L)]
  }
  write_validation(comparison_matched, "matched_dispersion_comparison")
}
