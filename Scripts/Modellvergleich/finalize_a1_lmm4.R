# Reuse the comparison outputs and saved full fits without refitting.
source("Scripts/Modellvergleich/comparison_setup.R")
suppressPackageStartupMessages(library(ggplot2))
final <- file.path(comparison, "a1_vs_lmm4")
dir.create(final, showWarnings = FALSE)
models <- c("A1", "LMM4")

cv <- as.data.table(read.csv(gzfile(file.path(comparison, "cv_predictions.csv.gz")),
                            colClasses = c(ags = "character")))
# Recover the corrected Gaussian means from the saved equal-tail intervals.
cv_checks <- cv[model %in% c("LMM3", "LMM4"), {
  lower <- log1p(lower95)
  upper <- log1p(upper95)
  implied_sd <- (upper - lower) / (2 * qnorm(.975))
  .(error = max(abs(expm1((lower + upper) / 2 + implied_sd^2 / 2) - predicted)), n = .N)
}, by = .(wave, model)]
stopifnot(nrow(cv_checks) == 16L, all(cv_checks$n == 398L * 7L),
          all(is.finite(cv_checks$error) & cv_checks$error < 1e-7))
cv <- cv[model %in% models]
pair <- dcast(cv, wave + age_group + ags + fold + observed ~ model,
              value.var = c("predicted", "lower95", "upper95"))
stopifnot(nrow(pair) == 8L * 7L * 398L, !anyNA(pair),
          !anyDuplicated(pair, by = c("wave", "age_group", "ags")))
pair[, `:=`(error_A1 = predicted_A1 - observed, error_LMM4 = predicted_LMM4 - observed,
  covered_A1 = observed >= lower95_A1 & observed <= upper95_A1,
  covered_LMM4 = observed >= lower95_LMM4 & observed <= upper95_LMM4)]
pair[, `:=`(absolute_error_difference = abs(error_A1) - abs(error_LMM4),
  squared_error_difference = error_A1^2 - error_LMM4^2, signed_error_difference = error_A1 - error_LMM4,
  coverage_difference = as.integer(covered_A1) - as.integer(covered_LMM4))]
fwrite(pair[, .(wave, age_group, ags, fold, observed, error_A1, error_LMM4,
  absolute_error_difference, squared_error_difference, signed_error_difference, coverage_difference)],
  file.path(final, "paired_kreis_errors.csv.gz"))

# Taper district score covariances by centroid distance; pool repeated rows within district.
geo <- readRDS(file.path(DIR_CLEAN, "kreis_geo.rds"))
stopifnot(identical(sf::st_crs(geo)$epsg, 25832L))
ags_order <- sort(unique(pair$ags))
geo <- geo[match(ags_order, geo$ags), ]
stopifnot(identical(as.character(geo$ags), ags_order))
xy <- sf::st_coordinates(sf::st_centroid(sf::st_geometry(geo)))
distance_km <- as.matrix(dist(xy)) / 1000
kernels <- list(iid = diag(length(ags_order)))
for (km in c(100, 200, 300)) {
  r <- pmin(distance_km / km, 1)
  kernels[[paste0(km, "km")]] <- (1 - r)^4 * (1 + 4 * r)
}

score_pairs <- function(d) {
  district <- d[, .(a1_mae = mean(abs(error_A1)), lmm_mae = mean(abs(error_LMM4)),
                   a1_mse = mean(error_A1^2), lmm_mse = mean(error_LMM4^2),
                   a1_bias = mean(error_A1), lmm_bias = mean(error_LMM4),
                   a1_cover = 100 * mean(covered_A1), lmm_cover = 100 * mean(covered_LMM4),
                   rows = .N), by = ags][match(ags_order, ags)]
  n <- nrow(district)
  stopifnot(identical(district$ags, ags_order), uniqueN(district$rows) == 1L)
  a1_rmse <- sqrt(mean(district$a1_mse))
  lmm_rmse <- sqrt(mean(district$lmm_mse))
  a1 <- c(mean(district$a1_mae), a1_rmse, mean(district$a1_bias), mean(district$a1_cover))
  lmm <- c(mean(district$lmm_mae), lmm_rmse, mean(district$lmm_bias), mean(district$lmm_cover))
  score <- with(district, cbind(a1_mae - lmm_mae,
    (a1_mse - a1_rmse^2) / (2 * a1_rmse) - (lmm_mse - lmm_rmse^2) / (2 * lmm_rmse),
    a1_bias - lmm_bias, a1_cover - lmm_cover))
  score <- sweep(score, 2L, colMeans(score))
  result <- data.table(metric = c("MAE", "RMSE", "Bias", "Coverage (pp)"), districts = n,
                       observations = nrow(d), A1 = a1, LMM4 = lmm, difference_A1_minus_LMM4 = a1 - lmm)
  for (bandwidth in names(kernels)) {
    variance <- colSums(score * (kernels[[bandwidth]] %*% score)) / (n * (n - 1))
    stopifnot(all(variance >= -1e-12))
    margin <- qnorm(.975) * sqrt(pmax(0, variance))
    result[, (paste0(c("lower95_", "upper95_"), bandwidth)) :=
      list(difference_A1_minus_LMM4 - margin, difference_A1_minus_LMM4 + margin)]
  }
  result
}

cv_summary <- rbindlist(list(
  score_pairs(pair)[, `:=`(scope = "Overall", wave = "", age_group = "")],
  pair[, score_pairs(.SD), by = wave][, `:=`(scope = "Wave", age_group = "")],
  pair[, score_pairs(.SD), by = age_group][, `:=`(scope = "Age", wave = "")],
  pair[, score_pairs(.SD), by = .(wave, age_group)][, scope := "Wave and age"]
), use.names = TRUE)
setcolorder(cv_summary, c("scope", "wave", "age_group", "metric"))
fwrite(cv_summary, file.path(final, "cv_paired_summary.csv"))

all_effects <- fread(file.path(comparison, "kreistyp_effects.csv"))
effects <- all_effects[model %in% models]
effects[, `:=`(log_irr = log(irr), log_irr_ci_width = log(irr_upper95) - log(irr_lower95),
               rd_ci_width = rd_upper95 - rd_lower95)]
effect_pair <- dcast(effects, wave + age_group + contrast ~ model,
  value.var = c("irr", "irr_lower95", "irr_upper95", "log_irr", "log_irr_ci_width", "rd_ci_width"))
effect_pair[, `:=`(log_irr_difference = log_irr_A1 - log_irr_LMM4,
                   absolute_irr_difference = abs(irr_A1 - irr_LMM4),
                   mean_log_irr = (log_irr_A1 + log_irr_LMM4) / 2,
                   ci_overlap = pmax(irr_lower95_A1, irr_lower95_LMM4) <=
                                pmin(irr_upper95_A1, irr_upper95_LMM4))]
effect_summary <- function(d) d[, .(comparisons = .N, mean_abs_log_irr = mean(abs(log_irr_difference)),
  median_abs_log_irr = median(abs(log_irr_difference)), max_abs_log_irr = max(abs(log_irr_difference)),
  mean_log_irr_difference = mean(log_irr_difference), overlapping_irr_cis = sum(ci_overlap),
  median_log_irr_width_A1 = median(log_irr_ci_width_A1), median_log_irr_width_LMM4 = median(log_irr_ci_width_LMM4),
  median_log_irr_width_ratio_A1_over_LMM4 = median(log_irr_ci_width_A1 / log_irr_ci_width_LMM4),
  A1_narrower_log_irr_cis = sum(log_irr_ci_width_A1 < log_irr_ci_width_LMM4),
  median_rd_width_A1 = median(rd_ci_width_A1), median_rd_width_LMM4 = median(rd_ci_width_LMM4),
  median_rd_width_ratio_A1_over_LMM4 = median(rd_ci_width_A1 / rd_ci_width_LMM4))]
fwrite(rbindlist(c(list(effect_summary(effect_pair)[, wave := "Overall"]),
                   lapply(WAVES, function(w) effect_summary(effect_pair[wave == w])[, wave := w]))),
       file.path(final, "log_irr_agreement_and_ci_widths.csv"))
fwrite(effect_pair, file.path(final, "paired_irr_effects.csv"))

top <- effect_pair[order(-absolute_irr_difference)][1:5]
top[, rank := .I]
fwrite(top, file.path(final, "largest_irr_gaps.csv"))

moran <- fread(file.path(comparison, "residual_comparison.csv"))[model %in% models]
moran <- dcast(moran, wave ~ model, value.var = c("moran_i", "moran_p_positive"))
moran[, moran_i_difference := moran_i_A1 - moran_i_LMM4]
joint <- fread(file.path(comparison, "joint_age_tests.csv"))[model %in% models]
joint <- dcast(joint, wave + effect_scale ~ model, value.var = c("p_holm", "chi_square"))
joint[, same_holm_decision := (p_holm_A1 < .05) == (p_holm_LMM4 < .05)]
fwrite(merge(joint, moran, by = "wave"), file.path(final, "holm_and_moran.csv"))

# Reload the interval function for validation without launching the original CV.
cv_code <- parse("Scripts/Modellvergleich/grouped_cv.R")
assignments <- Filter(function(e) is.call(e) && identical(e[[1]], quote(`<-`)) &&
  is.symbol(e[[2]]) && as.character(e[[2]]) %in% c("z", "normal_weights", "nb_interval"), as.list(cv_code))
stopifnot(length(assignments) == 3L)
for (e in assignments) eval(e)
# Integrate means independently with normal quadrature on the saved full fits.
nq <- 25L
jacobi <- matrix(0, nq, nq)
jacobi[cbind(seq_len(nq - 1L), 2:nq)] <- sqrt(seq_len(nq - 1L))
quadrature <- eigen(jacobi + t(jacobi), symmetric = TRUE)
normal_exp_mean <- function(sigma) as.vector(exp(outer(sigma, quadrature$values)) %*%
                                             quadrature$vectors[1L, ]^2)
contexts <- validation <- list()
for (w in WAVES) {
  d <- wave_sample(w)
  ages <- as.integer(d$grp)
  fits <- readRDS(file.path(out, paste0(w, "_models.rds")))[c("LMM3", "LMM4")]
  fits$A1 <- readRDS(file.path(comparison, paste0(w, "_A1.rds")))
  exposure <- d$pop_rki
  cv_pop <- data.table(ags = as.character(d$ags), age_group = as.character(d$grp), exposure)
  check_cv <- merge(pair[wave == w], cv_pop, by = c("ags", "age_group"), all.x = TRUE)
  cv_counts <- c(check_cv$lower95_A1, check_cv$upper95_A1) * check_cv$exposure / 1e5
  cv_count_error <- max(abs(cv_counts - round(cv_counts)))
  stopifnot(nrow(check_cv) == 398L * 7L, cv_count_error < 1e-7, all(cv_counts >= 0))
  for (nm in c(models, "LMM3")) {
    m <- fits[[nm]]
    is_nb <- nm == "A1"
    fixed_eta <- as.vector(offset_model(d) %*% fixef(m)$cond)
    eta_error <- max(abs(as.vector(predict(m, re.form = NA, type = "link")) -
                         (fixed_eta + if (is_nb) d$lpop else 0)))
    re_sd <- sqrt(diag(district_cov(m)))[ages]
    dispersion <- predict(m, type = "disp")
    re_factor <- normal_exp_mean(re_sd)
    error_factor <- if (is_nb) 1 else normal_exp_mean(dispersion)
    marginal <- function(eta) if (is_nb) 1e5 * exp(eta) * re_factor else
      exp(eta) * re_factor * error_factor - 1
    analytic <- if (is_nb) 1e5 * exp(fixed_eta + re_sd^2 / 2) else
      expm1(fixed_eta + (re_sd^2 + dispersion^2) / 2)
    integration_error <- max(abs(marginal(fixed_eta) - analytic))
    conditional_native <- fitted(m)
    conditional <- if (is_nb) conditional_native * 1e5 / exposure else
      exp(conditional_native) * error_factor - 1
    cond_sd <- if (is_nb) sqrt(conditional_native + conditional_native^2 / dispersion) * 1e5 / exposure else
      (1 + conditional) * sqrt(expm1(dispersion^2))

    kt_levels <- levels(d$kt)
    rates <- sapply(kt_levels, function(k) {
      counterfactual <- d
      counterfactual$kt <- factor(rep(k, nrow(d)), kt_levels)
      eta <- as.vector(offset_model(counterfactual) %*% fixef(m)$cond)
      unname(tapply(marginal(eta), d$grp, mean))
    })
    reported <- all_effects[wave == w & model == nm]
    row <- match(reported$age_group, GR_COARSE)
    col <- as.integer(substr(reported$contrast, 2, 2))
    ref_rate <- rates[row, 1L]
    alt_rate <- rates[cbind(row, col)]
    rate_error <- max(abs(ref_rate - reported$reference_rate), abs(alt_rate - reported$contrast_rate))
    stopifnot(max(abs(alt_rate / ref_rate - reported$irr)) < 1e-7,
              max(abs(alt_rate - ref_rate - reported$rd)) < 1e-7)

    quantile_checks <- 0L
    if (is_nb) {
      # Check low, middle and high exposure in each age against adaptive integration.
      rows <- unlist(lapply(split(seq_len(nrow(d)), d$grp), function(i) i[order(exposure[i])][c(1, 200, 400)]))
      eta_nb <- fixed_eta + d$lpop
      bounds <- nb_interval(eta_nb[rows], re_sd[rows], dispersion[rows])
      cdf <- function(k, i) integrate(function(b) dnorm(b) *
        pnbinom(k, size = dispersion[i], mu = exp(eta_nb[i] + re_sd[i] * b)), -9, 9,
        rel.tol = 1e-9, subdivisions = 300L)$value
      for (k in seq_along(rows)) for (j in 1:2) {
        prob <- c(.025, .975)[j]
        bound <- bounds[k, j]
        stopifnot(cdf(bound - 1, rows[k]) < prob + 1e-7, cdf(bound, rows[k]) >= prob - 1e-7)
        quantile_checks <- quantile_checks + 1L
      }
    }
    if (max(eta_error, integration_error, rate_error) >= 1e-7) {
      stop(sprintf("%s %s prediction check errors: fixed link %.6g, quadrature %.6g, standardized rate %.6g",
                   w, nm, eta_error, integration_error, rate_error))
    }
    validation[[paste(w, nm)]] <- data.table(wave = w, model = nm, max_fixed_link_error = eta_error,
      max_quadrature_vs_analytic_rate_error = integration_error, max_saved_standardized_rate_error = rate_error,
      full_fit_nb_quantile_checks = quantile_checks, max_cv_backtransform_error = if (is_nb) NA_real_ else
        cv_checks[wave == w & model == nm, error],
      max_cv_nb_count_endpoint_rounding_error = if (is_nb) cv_count_error else NA_real_)

    if (!nm %in% models) next
    observed <- data.table(ags = as.character(d$ags), age_group = as.character(d$grp),
      kt = substr(d$kt, 1, 2), state = d$state,
      cases = d$cases, exposure, incidence = d$cuminc, conditional, marginal = analytic,
      residual = d$cuminc - conditional, pearson = (d$cuminc - conditional) / cond_sd)
    held_out <- pair[wave == w, .(ags, age_group, cv_error = get(paste0("error_", nm)))]
    observed[held_out, on = .(ags, age_group), cv_error := i.cv_error]
    for (i in which(top$wave == w)) {
      a <- top$age_group[i]
      comparison_type <- substr(top$contrast[i], 1, 2)
      groups <- observed[age_group == a & kt %in% c("T1", comparison_type)]
      supported <- groups[, .(both = uniqueN(kt) == 2L), by = state][both == TRUE, state]
      selected <- rbindlist(list(groups[, support := "All observed"],
        copy(groups[state %in% supported])[, support := "States with both types"]))
      contexts[[paste(i, nm)]] <- selected[, .(districts = .N, states = uniqueN(state),
        cases = sum(cases), total_exposure = sum(exposure), median_exposure = median(exposure),
        zero_case_districts = sum(cases == 0), observed_weighted_incidence = 1e5 * sum(cases) / sum(exposure),
        observed_mean_incidence = mean(incidence), fitted_conditional_mean = mean(conditional),
        fitted_marginal_mean = mean(marginal), mean_conditional_residual = mean(residual),
        mean_abs_conditional_residual = mean(abs(residual)), pearson_residual_sd = sd(pearson),
        pearson_outliers_abs_gt3 = sum(abs(pearson) > 3), cv_scored_districts = sum(!is.na(cv_error)),
        cv_bias = mean(cv_error, na.rm = TRUE), cv_mae = mean(abs(cv_error), na.rm = TRUE)), by = .(support, kt)][,
          `:=`(rank = i, wave = w, age_group = a, contrast = top$contrast[i], model = nm)]
    }
  }
}
fwrite(rbindlist(validation), file.path(final, "marginal_prediction_checks.csv"))
context <- rbindlist(contexts)
setcolorder(context, c("rank", "wave", "age_group", "contrast", "support", "kt", "model"))
fwrite(context, file.path(final, "largest_gap_context.csv"))

theme_set(theme_minimal(base_size = 11) + theme(panel.grid.minor = element_blank()))
effect_pair[, largest := seq_len(.N) %in% match(paste(top$wave, top$age_group, top$contrast),
  paste(wave, age_group, contrast))]
difference_plot <- ggplot(effect_pair, aes(mean_log_irr, log_irr_difference, colour = contrast)) +
  geom_hline(yintercept = 0, colour = "grey55") + geom_point(aes(shape = largest), size = 2.5) +
  facet_wrap(vars(wave), ncol = 4) + scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 17), guide = "none") +
  labs(x = "Mean log IRR", y = "Log IRR difference (A1 minus LMM4)", colour = NULL) +
  theme(legend.position = "bottom")
ggsave(file.path(final, "log_irr_difference.png"), difference_plot, width = 10, height = 5.5, dpi = 160)

heatmap <- function(d, fill, label) ggplot(d, aes(wave, factor(age_group, rev(GR_COARSE)), fill = .data[[fill]])) +
  geom_tile(colour = "white") +
  scale_fill_gradient2(low = "#2067a0", mid = "white", high = "#bd4b33", midpoint = 0, name = label) +
  labs(x = "Wave", y = "Age group") + theme(panel.grid = element_blank())

p <- heatmap(effect_pair, "log_irr_difference", "A1 minus LMM4") + facet_wrap(vars(contrast), nrow = 1)
ggsave(file.path(final, "log_irr_difference_by_age.png"), p, width = 10, height = 4, dpi = 160)
cv_plot <- cv_summary[scope == "Wave and age" & metric %in% c("MAE", "RMSE")]
p <- heatmap(cv_plot, "difference_A1_minus_LMM4", "A1 minus LMM4\nper 100,000") +
  geom_point(data = cv_plot[lower95_200km > 0 | upper95_200km < 0], size = 1.15) +
  facet_wrap(vars(metric), nrow = 1) +
  labs(caption = "Dots mark pointwise 95% intervals excluding zero (200 km spatial taper).")
ggsave(file.path(final, "paired_cv_by_wave_age.png"), p, width = 8, height = 4, dpi = 160)

fwrite(data.table(
  model = c("A1", "LMM4"),
  role = c("Main model", "Sensitivity analysis"),
  rationale = c("NB2 models age-specific case dispersion with the RKI population offset and has lower paired CV MAE.",
                "Rank-one Gaussian model on log1p incidence checks robustness to the likelihood and response scale.")
), file.path(final, "model_roles.csv"))
