# Run replay_rki.R first. Use A1 cases for rates and integer known-age cases for counting intervals.
source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages(library(ggplot2))
setDTthreads(2)
out <- "results/Zeitliche_Aufloesung"
write_table <- function(x, name) fwrite(x, file.path(out, paste0(name, ".csv")))
waves <- readRDS(file.path(DIR_CLEAN, "waves.rds"))
phases <- waves$phases[type == "Welle"]
weekly <- readRDS(file.path(out, "weekly_a1_replay.rds"))
weekly[, grp := factor(grp, GR_COARSE)]
cv <- model_covariates()
weekly[cv, on = "ags", kt := substr(as.character(i.kt), 1L, 2L)]
weekly[, week_in_wave := as.integer((week - phases$start[match(phase, phases$id)]) / 7) + 1L]
stopifnot(nrow(weekly) == 369600L, uniqueN(weekly$week) == 132L,
          uniqueN(weekly$ags) == 400L, uniqueN(weekly$grp) == 7L,
          !anyDuplicated(weekly, by = c("ags", "grp", "week")), !anyNA(weekly),
          all(is.finite(weekly$pop_rki) & weekly$pop_rki > 0),
          all(is.finite(weekly$cases) & weekly$cases >= weekly$cases_known),
          all(weekly$cases_known >= 0 & weekly$cases_known == floor(weekly$cases_known)),
          all(weekly[, .N, by = week]$N == 2800L))
setorder(weekly, week, ags, grp)

# Use the original A1 sums and means before changing the denominator to person-weeks.
a1 <- readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase %in% phases$id]
direct <- weekly[, .(replayed_cases = sum(cases), replayed_mean_population = mean(pop_rki),
                     replayed_person_weeks = sum(pop_rki), replayed_weeks = .N), by = .(ags, phase, grp)]
check <- merge(a1, direct, by = c("ags", "phase", "grp"), all = TRUE)
check[, replayed_cumulative_incidence := replayed_cases / replayed_mean_population * 1e5]
stopifnot(nrow(check) == 22400L, !anyNA(check),
          identical(check$cases, check$replayed_cases),
          identical(check$pop_rki, check$replayed_mean_population),
          identical(check$n_weeks, check$replayed_weeks),
          identical(check$cuminc, check$replayed_cumulative_incidence))

# Anchor bins to wave starts and retain shorter trailing bins with their actual exposure.
resolutions <- c(Weekly = 1L, `2-week` = 2L, `4-week` = 4L, Wave = Inf)
bins <- rbindlist(lapply(names(resolutions), function(label) {
  width <- resolutions[[label]]
  w <- copy(weekly)
  w[, bin := if (is.infinite(width)) 1L else (week_in_wave - 1L) %/% width + 1L]
  w[, .(cases = sum(cases), cases_known = sum(cases_known), exposure = sum(pop_rki),
        observed_weeks = .N, start = min(week), end = max(week)),
    by = .(phase, grp, ags, kt, bin)][, resolution := label]
}))
bins[, duration := as.integer((end - start) / 7) + 1L]
bins[, resolution := factor(resolution, names(resolutions))]
stopifnot(all(bins$observed_weeks == bins$duration),
          all(bins[, uniqueN(ags), by = .(phase, grp, resolution, bin)]$V1 == 400L))
bin_totals <- bins[, .(bin_cases = sum(cases), bin_person_weeks = sum(exposure), bin_weeks = sum(duration)),
                   by = .(phase, grp, ags, resolution)]
bin_check <- merge(bin_totals, direct, by = c("phase", "grp", "ags"), all = TRUE)
stopifnot(nrow(bin_check) == 4L * nrow(check), !anyNA(bin_check),
          all(bin_check$bin_weeks == bin_check$replayed_weeks),
          max(abs(bin_check$bin_cases - bin_check$replayed_cases)) < 1e-8,
          max(abs(bin_check$bin_person_weeks - bin_check$replayed_person_weeks)) < 1e-7)
write_table(bin_check[, .(district_age_cells = .N, cases = sum(bin_cases), person_weeks = sum(bin_person_weeks),
                          max_abs_case_difference = max(abs(bin_cases - replayed_cases)),
                          max_abs_person_week_difference = max(abs(bin_person_weeks - replayed_person_weeks)),
                          exact_direct_a1_match = TRUE), by = .(resolution, phase)], "a1_reconciliation")

bins[, rate := 1e5 * cases / exposure]
# Equal-tail Poisson intervals describe counting noise in integer known-age cases only.
bins[, `:=`(rate_known = 1e5 * cases_known / exposure,
            lower_known = 1e5 * qchisq(.025, 2 * cases_known) / (2 * exposure),
            upper_known = 1e5 * qchisq(.975, 2 * (cases_known + 1)) / (2 * exposure),
            relative_count_se_known = fifelse(cases_known > 0, 1 / sqrt(cases_known), NA_real_))]
describe <- function(x, weeks) {
  weeks <- rep_len(weeks, nrow(x))
  x[, .(cells = .N, covered_district_age_weeks = sum(observed_weeks),
  coverage = sum(observed_weeks) / sum(weeks), min_bin_weeks = min(weeks), max_bin_weeks = max(weeks),
  zero = sum(cases == 0), zero_share = mean(cases == 0), positive_below5 = sum(cases > 0 & cases < 5),
  below5 = sum(cases < 5), below5_share = mean(cases < 5),
  zero_share_week_weighted = weighted.mean(cases == 0, weeks),
  below5_share_week_weighted = weighted.mean(cases < 5, weeks),
  count_p05 = quantile(cases, .05), count_median = median(cases),
  count_p95 = quantile(cases, .95), count_max = max(cases),
  exposures_total = sum(exposure), exposure_p05 = quantile(exposure, .05),
  exposure_median = median(exposure), exposure_p95 = quantile(exposure, .95),
  median_relative_count_se_known_positive = median(relative_count_se_known, na.rm = TRUE),
  median_rate_ci_width_known = median(upper_known - lower_known),
  median_zero_rate_upper_known = median(upper_known[cases_known == 0]))]
}
scopes <- list(overall = "resolution", wave = c("resolution", "phase"), age = c("resolution", "grp"),
               wave_age = c("resolution", "phase", "grp"), duration = c("resolution", "duration"))
coverage <- rbindlist(lapply(names(scopes), function(scope)
  bins[, describe(.SD, duration), by = eval(scopes[[scope]])][, scope := scope]), fill = TRUE)
write_table(coverage, "coverage_counts_exposure")
write_table(unique(bins[, .(resolution, phase, bin, start, end, duration)]), "bin_calendar")

# Compare cross-district count spread with Poisson noise at a common rate within each stratum.
spread <- bins[, {
  expected <- sum(cases_known) * exposure / sum(exposure)
  .(districts = .N, mean_count_known = mean(cases_known), variance_count_known = var(cases_known),
    raw_fano = if (sum(cases_known) > 0) var(cases_known) / mean(cases_known) else NA_real_,
    exposure_adjusted_pearson_ratio = if (sum(cases_known) > 0)
      sum((cases_known - expected)^2 / expected) / (.N - 1L) else NA_real_)
}, by = .(resolution, phase, grp, kt, bin, start, end, duration)]
write_table(spread, "count_mean_variance")
write_table(spread[, .(strata = .N, zero_count_strata = sum(mean_count_known == 0),
                       median_fano = median(raw_fano, na.rm = TRUE),
                       median_exposure_adjusted_ratio = median(exposure_adjusted_pearson_ratio, na.rm = TRUE)),
                   by = resolution], "count_mean_variance_summary")

pooled <- bins[, .(cases = sum(cases), cases_known = sum(cases_known), exposure = sum(exposure)),
               by = .(resolution, phase, grp, kt, bin, start, end, duration)]
pooled[, rate := 1e5 * cases / exposure]
pooled[, `:=`(known_rate = 1e5 * cases_known / exposure,
              known_lower95 = 1e5 * qchisq(.025, 2 * cases_known) / (2 * exposure),
              known_upper95 = 1e5 * qchisq(.975, 2 * (cases_known + 1)) / (2 * exposure))]
write_table(pooled, "incidence_by_kreistyp")

# Log ratios retain one-sided zero rates and mark two zero rates as undefined.
log_ratio <- function(cases, ref, exposure, ref_exp) {
  answer <- log(cases / exposure) - log(ref / ref_exp)
  answer[is.nan(answer)] <- NA_real_
  answer
}
ratio_interval <- function(cases, ref, exposure, ref_exp, alpha) {
  both <- cases + ref > 0
  lower <- upper <- rep(NA_real_, length(cases))
  lower[both & cases == 0] <- 0
  upper[both & ref == 0] <- 1
  i <- both & cases > 0
  lower[i] <- qbeta(rep_len(alpha, length(cases))[i] / 2, cases[i], ref[i] + 1)
  i <- both & ref > 0
  upper[i] <- qbeta(1 - rep_len(alpha, length(cases))[i] / 2, cases[i] + 1, ref[i])
  list(log(lower / (1 - lower) * ref_exp / exposure), log(upper / (1 - upper) * ref_exp / exposure))
}
by_bin <- c("resolution", "phase", "grp", "bin", "start", "end", "duration")
reference <- pooled[kt == "T1", c(by_bin, "cases", "cases_known", "exposure"), with = FALSE]
setnames(reference, c("cases", "cases_known", "exposure"), c("ref_cases", "ref_known", "ref_exposure"))
irr <- merge(pooled[kt != "T1"], reference, by = by_bin)
irr[, `:=`(log_irr = log_ratio(cases, ref_cases, exposure, ref_exposure),
           log_irr_known = log_ratio(cases_known, ref_known, exposure, ref_exposure))]
irr[, c("known_lower95", "known_upper95") :=
      ratio_interval(cases_known, ref_known, exposure, ref_exposure, .05)]
irr[, c("known_simultaneous_lower", "known_simultaneous_upper") :=
      ratio_interval(cases_known, ref_known, exposure, ref_exposure, .05 / .N),
    by = .(resolution, phase, grp, kt)]
irr[resolution != "Wave", complement_log_irr := log_ratio(
  pmax(0, sum(cases) - cases), pmax(0, sum(ref_cases) - ref_cases),
  sum(exposure) - exposure, sum(ref_exposure) - ref_exposure), by = .(resolution, phase, grp, kt)]

# Resample districts within type, keeping each district's entire trajectory together.
set.seed(20261128)
boot_n <- 1999L
type_districts <- split(as.character(cv$ags), substr(as.character(cv$kt), 1L, 2L))
type_districts <- lapply(type_districts, sort)
weights <- lapply(type_districts, function(ags) rmultinom(boot_n, length(ags), rep(1, length(ags))))
district_intervals <- function(d) {
  ids <- sort(unique(d$bin))
  draws <- lapply(names(type_districts), function(type) {
    x <- d[kt == type][order(bin, ags)]
    n <- length(type_districts[[type]])
    stopifnot(identical(x$ags, rep(type_districts[[type]], length(ids))))
    log(t(matrix(x$cases, nrow = n)) %*% weights[[type]]) -
      log(t(matrix(x$exposure, nrow = n)) %*% weights[[type]])
  })
  alpha <- .05 / length(ids)
  rbindlist(lapply(2:4, function(j) {
    delta <- draws[[j]] - draws[[1L]]
    bounds <- t(apply(delta, 1L, function(x) {
      if (sum(!is.na(x)) < .95 * boot_n) return(rep(NA_real_, 2L))
      quantile(x, c(alpha / 2, 1 - alpha / 2), na.rm = TRUE, type = 1, names = FALSE)
    }))
    data.table(bin = ids, kt = names(type_districts)[j], bootstrap_defined = rowSums(!is.na(delta)),
               district_simultaneous_lower = bounds[, 1L], district_simultaneous_upper = bounds[, 2L])
  }))
}
district_ci <- bins[, district_intervals(.SD), by = .(resolution, phase, grp)]
irr <- merge(irr, district_ci, by = c("resolution", "phase", "grp", "bin", "kt"))
setorder(irr, resolution, phase, grp, kt, bin)
write_table(irr[, .(resolution, phase, grp, kt, bin, start, end, duration, cases, ref_cases, exposure,
                    ref_exposure, cases_known, ref_known, log_irr, log_irr_known, known_lower95,
                    known_upper95, known_simultaneous_lower, known_simultaneous_upper,
                    bootstrap_defined, district_simultaneous_lower, district_simultaneous_upper,
                    complement_log_irr)], "log_irr_by_bin")
irr_summary <- irr[, {
  stable <- cases_known >= 5 & ref_known >= 5
  sign_pair <- sign(log_irr) * shift(sign(log_irr))
  complement_pair <- sign(log_irr) * sign(complement_log_irr)
  observed_var <- if (sum(stable) >= 2L) var(log_irr_known[stable]) else NA_real_
  counting_var <- if (sum(stable) >= 2L) mean(1 / cases_known[stable] + 1 / ref_known[stable]) else NA_real_
  .(bins = .N, undefined = sum(is.na(log_irr)), one_sided_zero = sum(is.infinite(log_irr)),
    below_one = sum(log_irr < 0, na.rm = TRUE), above_one = sum(log_irr > 0, na.rm = TRUE),
    direction_reversal = any(log_irr < 0, na.rm = TRUE) && any(log_irr > 0, na.rm = TRUE),
    adjacent_reversals = sum(sign_pair < 0, na.rm = TRUE),
    comparable_complements = sum(!is.na(complement_pair) & complement_pair != 0, na.rm = TRUE),
    opposite_to_complement = sum(complement_pair < 0, na.rm = TRUE),
    count_supported_reversal = any(known_simultaneous_lower > 0, na.rm = TRUE) &&
      any(known_simultaneous_upper < 0, na.rm = TRUE),
    district_supported_reversal = any(district_simultaneous_lower > 0, na.rm = TRUE) &&
      any(district_simultaneous_upper < 0, na.rm = TRUE),
    well_counted_bins = sum(stable), known_log_irr_variance = observed_var,
    mean_poisson_log_irr_variance = counting_var, excess_variance = observed_var - counting_var)
}, by = .(resolution, phase, grp, kt)]
write_table(irr_summary, "log_irr_variation")

# Compare ranks both with the overlapping wave and its disjoint complement.
wave_district <- bins[resolution == "Wave", .(phase, grp, ags, wave_cases = cases, wave_exposure = exposure)]
ranks <- merge(bins[resolution != "Wave"], wave_district, by = c("phase", "grp", "ags"))
ranks[, `:=`(wave_rate = wave_cases / wave_exposure * 1e5,
             complement_rate = pmax(0, wave_cases - cases) / (wave_exposure - exposure) * 1e5)]
setorder(ranks, resolution, phase, grp, ags, bin)
ranks[, previous_rate := shift(rate), by = .(resolution, phase, grp, ags)]
spearman <- function(x, y) {
  ok <- is.finite(x) & is.finite(y)
  if (uniqueN(x[ok]) < 2L || uniqueN(y[ok]) < 2L) return(NA_real_)
  cor(x[ok], y[ok], method = "spearman")
}
rank_stats <- ranks[, .(districts = .N, zero_share = mean(cases == 0),
  tied_districts = sum(duplicated(rate) | duplicated(rate, fromLast = TRUE)),
  exposure_fraction_of_wave = sum(exposure) / sum(wave_exposure),
  rho_whole_wave = spearman(rate, wave_rate), rho_disjoint_complement = spearman(rate, complement_rate),
  rho_previous_disjoint_bin = spearman(rate, previous_rate)),
  by = .(resolution, phase, grp, bin, start, end, duration)]
write_table(rank_stats, "kreis_rank_stability")
write_table(rank_stats[, .(comparisons = .N, defined_complement = sum(is.finite(rho_disjoint_complement)),
  median_whole_wave = median(rho_whole_wave, na.rm = TRUE),
  median_disjoint_complement = median(rho_disjoint_complement, na.rm = TRUE),
  median_previous_disjoint_bin = median(rho_previous_disjoint_bin, na.rm = TRUE),
  median_disjoint_full_bins = median(rho_disjoint_complement[duration == resolutions[[as.character(resolution[1L])]]],
                                   na.rm = TRUE)), by = resolution], "kreis_rank_summary")

# Quantify peak attenuation and distinguish interval timing from a precise peak week.
national <- pooled[, .(cases = sum(cases), exposure = sum(exposure)), by = by_bin]
national[, `:=`(kt = "All", rate = 1e5 * cases / exposure)]
peak_series <- rbindlist(list(pooled[, .(resolution, phase, grp, kt, bin, start, end, duration, rate)], national),
                         fill = TRUE)
setorder(peak_series, resolution, phase, grp, kt, bin)
weekly_peaks <- peak_series[resolution == "Weekly" & rate > 0,
  .(weekly_peak_rate = max(rate), weekly_peaks = list(start[rate == max(rate)])),
  by = .(phase, grp, kt)]
peak <- peak_series[, {
  i <- which.max(rate)
  .(peak_rate = rate[i], tied_peak_bins = if (rate[i] > 0) sum(rate == rate[i]) else 0L,
    peak_start = if (rate[i] > 0) start[i] else as.Date(NA), peak_end = if (rate[i] > 0) end[i] else as.Date(NA),
    peak_duration = if (rate[i] > 0) duration[i] else NA_integer_)
}, by = .(resolution, phase, grp, kt)]
peak <- merge(peak, weekly_peaks, by = c("phase", "grp", "kt"), all.x = TRUE)
peak[, retention := peak_rate / weekly_peak_rate]
peak[, midpoint_error_weeks := NA_real_]
peak[, contains_weekly_peak := NA]
for (i in which(peak$resolution != "Wave" & !is.na(peak$peak_start))) {
  dates <- peak$weekly_peaks[[i]]
  midpoint <- peak$peak_start[i] + as.numeric(peak$peak_end[i] - peak$peak_start[i]) / 2
  peak$midpoint_error_weeks[i] <- min(abs(as.numeric(midpoint - dates))) / 7
  peak$contains_weekly_peak[i] <- any(dates >= peak$peak_start[i] & dates <= peak$peak_end[i])
}
stopifnot(all(peak$retention <= 1 + 1e-12, na.rm = TRUE))
peak[, weekly_peak_ties := lengths(weekly_peaks)]
peak[, weekly_peaks := vapply(weekly_peaks, function(x) paste(format(x), collapse = "|"), "")]
write_table(peak, "peak_incidence_timing")

theme_set(theme_minimal(base_size = 11) + theme(panel.grid.minor = element_blank()))
incidence_plot <- ggplot(pooled[resolution == "Weekly"],
  aes(start, rate, colour = kt, group = interaction(phase, kt))) +
  geom_line(linewidth = .45) + facet_wrap(vars(grp), ncol = 2) +
  scale_y_continuous(trans = scales::pseudo_log_trans(sigma = 5)) +
  labs(x = "Week starting", y = "Cases per 100,000 person-weeks (pseudo-log scale)", colour = "Kreistyp") +
  theme(legend.position = "bottom")
ggsave(file.path(out, "weekly_incidence.png"), incidence_plot, width = 10, height = 9, dpi = 150)

noise_plot <- ggplot(spread[mean_count_known > 0 & variance_count_known > 0],
  aes(mean_count_known, variance_count_known, colour = resolution)) +
  geom_abline(slope = 1, intercept = 0, colour = "grey50") +
  geom_point(alpha = .28, size = .65) + scale_x_log10() + scale_y_log10() +
  facet_wrap(vars(resolution), ncol = 2) +
  labs(x = "Mean known-age count across districts", y = "Variance across districts", colour = NULL) +
  theme(legend.position = "none")
ggsave(file.path(out, "count_mean_variance.png"), noise_plot, width = 8, height = 6, dpi = 150)

rank_plot <- rbindlist(list(
  rank_stats[, .(resolution, phase, grp, rho = rho_whole_wave, reference = "Whole wave (overlaps)")],
  rank_stats[, .(resolution, phase, grp, rho = rho_disjoint_complement, reference = "Remaining weeks (disjoint)")]
))
p <- ggplot(rank_plot[is.finite(rho)], aes(resolution, rho, fill = reference)) +
  geom_boxplot(outlier.size = .5) + facet_wrap(vars(phase), ncol = 4) +
  labs(x = "Resolution", y = "Spearman correlation across districts", fill = NULL) +
  theme(legend.position = "bottom")
ggsave(file.path(out, "kreis_rank_stability.png"), p, width = 10, height = 5.5, dpi = 150)
cat("A1 wave cells reconciled exactly from weekly data and to rounding across all partitions.\n")
