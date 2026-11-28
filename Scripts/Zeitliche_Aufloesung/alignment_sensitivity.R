# Shift the four-week grid within each wave. Keep both partial edges and measured exposure.
source("Scripts/Zeitliche_Aufloesung/temporal_inputs.R")
weekly_kt <- merge(weekly, cv[, .(ags, kt = substr(as.character(kt), 1L, 2L))], by = "ags")
reference <- weekly_kt[, .(wave_cases = sum(cases), wave_exposure = sum(pop_rki), wave_weeks = .N),
                       by = .(phase, ags, grp)]
data <- rbindlist(lapply(0:3, function(shift) {
  weekly_kt[, .(cases = sum(cases), exposure = sum(pop_rki), duration = .N,
                start = min(week), end = max(week)),
            by = .(phase, ags, grp, kt, bin = (week_index - shift) %/% 4L)][, alignment := shift]
}))
reconcile <- data[, .(bin_cases = sum(cases), bin_exposure = sum(exposure), bin_weeks = sum(duration)),
                  by = .(alignment, phase, ags, grp)]
reconcile <- merge(reconcile, reference, by = c("phase", "ags", "grp"), all = TRUE)
stopifnot(nrow(reconcile) == 4L * nrow(reference), !anyNA(reconcile),
          max(abs(reconcile$bin_cases - reconcile$wave_cases)) < 1e-8,
          max(abs(reconcile$bin_exposure - reconcile$wave_exposure)) < 1e-7,
          identical(reconcile$bin_weeks, reconcile$wave_weeks),
          all(data$duration == as.integer((data$end - data$start) / 7) + 1L))
reconciliation <- reconcile[, .(cases = sum(bin_cases), person_weeks = sum(bin_exposure),
  case_error = max(abs(bin_cases - wave_cases)), exposure_error = max(abs(bin_exposure - wave_exposure))),
  by = .(alignment, phase)]

define_metrics <- function(d) d[, .(cells = .N, person_weeks = sum(exposure),
  zero = mean(cases == 0), below_five = mean(cases < 5),
  week_weighted_below_five = weighted.mean(cases < 5, duration),
  full_bin_below_five = if (any(duration == 4L)) mean(cases[duration == 4L] < 5) else NA_real_)]
coverage <- data[, define_metrics(.SD), by = .(alignment, phase)]
overall <- data[, define_metrics(.SD), by = alignment]
eda <- fread(file.path(temporal_out, "coverage_counts_exposure.csv"))[scope == "overall" & resolution == "4-week"]
stopifnot(abs(overall[alignment == 0L, below_five] - eda$below5_share) < 1e-12)

# Use disjoint remainder ranks and aligned age-specific population rates.
data <- merge(data, reference, by = c("phase", "ags", "grp"))
data[, `:=`(rate = cases / exposure * 1e5,
            rest_rate = pmax(0, wave_cases - cases) / (wave_exposure - exposure) * 1e5)]
rank <- data[, .(rho = cor(rate, rest_rate, method = "spearman"), duration = duration[1L]),
             by = .(alignment, phase, grp, bin)]
rank_overall <- rank[, .(median_disjoint_rho = median(rho, na.rm = TRUE),
                         median_disjoint_full_bins = median(rho[duration == 4L], na.rm = TRUE)), by = alignment]
pool <- data[, .(rate = 1e5 * sum(cases) / sum(exposure), duration = duration[1L]),
             by = .(alignment, phase, grp, kt, bin, start, end)]
p_ref <- pool[kt == "T1", .(alignment, phase, grp, bin, ref = rate)]
rr <- merge(pool[kt != "T1"], p_ref, by = c("alignment", "phase", "grp", "bin"))
rr[, log_irr := log(rate) - log(ref)]
rr[is.nan(log_irr), log_irr := NA_real_]
direction <- rr[, .(reversal = any(log_irr < 0, na.rm = TRUE) && any(log_irr > 0, na.rm = TRUE)),
                by = .(alignment, phase, grp, kt)]
eda_irr <- fread(file.path(temporal_out, "log_irr_variation.csv"))[resolution == "4-week"]
stopifnot(sum(direction[alignment == 0L, reversal]) == sum(eda_irr$direction_reversal))

# Compare the sign assigned to each calendar week on the same set of weeks.
mapped <- rr[, .(week = seq(start[1L], end[1L], by = "7 days"), log_irr = log_irr[1L]),
             by = .(alignment, phase, grp, kt, bin)]
anchor <- mapped[alignment == 0L, .(phase, grp, kt, week, anchor_log_irr = log_irr)]
mapped <- merge(mapped, anchor, by = c("phase", "grp", "kt", "week"))
mapped[, absolute_log_irr_change := abs(log_irr - anchor_log_irr)]
sign_stats <- mapped[, .(sign_changes_vs_anchor = sum(sign(log_irr) * sign(anchor_log_irr) < 0, na.rm = TRUE),
  signs_comparable = sum(!is.na(log_irr) & !is.na(anchor_log_irr) & log_irr != 0 & anchor_log_irr != 0),
  median_absolute_log_irr_change = median(absolute_log_irr_change[is.finite(absolute_log_irr_change)])),
  by = .(alignment, phase, grp, kt)]
detail <- merge(direction, sign_stats, by = c("alignment", "phase", "grp", "kt"))
peak <- pool[, .(peak_rate = max(rate)), by = .(alignment, phase, grp, kt)]
weekly_peak <- fread(file.path(temporal_out, "peak_incidence_timing.csv"))[resolution == "Weekly" & kt != "All",
  .(phase, grp, kt, weekly_peak_rate)]
peak <- merge(peak, weekly_peak, by = c("phase", "grp", "kt"))
peak[, retention := peak_rate / weekly_peak_rate]
peak <- peak[, .(median_peak_retention = median(retention, na.rm = TRUE)), by = alignment]
overall <- Reduce(function(x, y) merge(x, y, by = "alignment"), list(overall, rank_overall, peak,
  detail[, .(reversal_series = sum(reversal), signs_opposite_to_anchor = sum(sign_changes_vs_anchor),
             signs_comparable = sum(signs_comparable)), by = alignment],
  mapped[, .(median_absolute_log_irr_change = median(absolute_log_irr_change[is.finite(absolute_log_irr_change)]),
             p95_absolute_log_irr_change = quantile(absolute_log_irr_change[is.finite(absolute_log_irr_change)], .95)),
         by = alignment]))
fwrite(overall, file.path(model_out, "alignment_summary.csv"))
fwrite(merge(coverage, reconciliation, by = c("alignment", "phase")),
       file.path(model_out, "alignment_coverage_by_wave.csv"))
fwrite(detail, file.path(model_out, "alignment_contrasts.csv"))
print(overall)
