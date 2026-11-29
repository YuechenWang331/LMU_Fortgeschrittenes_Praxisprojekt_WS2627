# Compare existing ACFs on exact common lags and audit the new design without optimization.
source("Scripts/Temporal_Autokorrelation/ar1_setup.R")
by_lag <- c("wave", "grp", "lag_days", "lag_weeks")
b1_native <- baseline_acf[model == "B1" & basis == "native"]
c1_native <- baseline_acf[model == "C1" & basis == "native"]
matched <- function(x, sample) {
  cols <- c(by_lag, "rho", "lower95_district", "upper95_district", "paired_periods", "district_pairs")
  merge(x[, ..cols], c1_native[, ..cols], by = by_lag, suffixes = c("_B1", "_C1"))[,
    comparison := sample]
}
same_windows <- matched(baseline_acf[model == "B1" & basis == "rolled to 4 weeks"], "Same C1 calendar windows")
stopifnot(nrow(same_windows) == nrow(c1_native),
          all(same_windows$paired_periods_B1 == same_windows$paired_periods_C1),
          all(same_windows$district_pairs_B1 == same_windows$district_pairs_C1))
acf <- rbindlist(list(same_windows, matched(b1_native, "Native windows at exact common lags")))
fwrite(acf, file.path(ar_out, "baseline_acf_matched.csv"))
acf_summary <- acf[, .(age_lag_cells = .N, median_B1 = median(rho_B1), median_C1 = median(rho_C1),
  median_difference_B1_minus_C1 = median(rho_B1 - rho_C1)), by = .(comparison, wave)]
fwrite(acf_summary, file.path(ar_out, "baseline_acf_by_wave.csv"))
fwrite(data.table(model = "A1", acf_status = "One observation per Kreis and age within a wave"),
       file.path(ar_out, "acf_availability.csv"))

sparse <- fread(file.path(temporal_out, "coverage_counts_exposure.csv"))[
  scope == "wave" & resolution == "Weekly", .(wave = phase, weekly_below5 = below5_share)]
dependence <- b1_native[lag_days == 7, .(b1_median_lag7 = median(rho)), by = wave]
p <- fread(file.path(comparison, "joint_age_tests.csv"))[
  model == "A1" & effect_scale == "log IRR", .(wave, a1_holm_all8 = p_holm)]
selection <- Reduce(function(x, y) merge(x, y, by = "wave"), list(sparse, dependence, p))
selection[, reason := fcase(wave == "W1", "Highest share of weekly cells below five cases",
  wave == "W5", "Highest median B1 residual correlation at seven days",
  wave == "W8", "Archived A1 eight-wave Holm p-value close to 0.05")]
selection[, selected := wave %in% selected]
stopifnot(selection[which.max(weekly_below5), wave] == "W1",
          selection[which.max(b1_median_lag7), wave] == "W5",
          selection[which.min(abs(a1_holm_all8 - .05)), wave] == "W8")
fwrite(selection, file.path(ar_out, "wave_selection.csv"))

audit <- rbindlist(lapply(selected, function(w) {
  b1 <- read_b1(w)
  d <- ar_sample(w, b1)
  spec <- ar_spec(d, ar_control, do_fit = FALSE)
  parms <- verify_design(spec, b1, d)
  data.table(wave = w, observations = nrow(d), weeks = nlevels(d$ar_week),
    district_age_series = nlevels(d$kreis_age), fixed_columns = length(fixef(b1)$cond),
    rank1_parameters = length(parms$ags), ar_parameters = length(parms$kreis_age),
    person_weeks = sum(d$exposure), prepared_only = TRUE)
}))
fwrite(audit, file.path(ar_out, "design_check.csv"))
cat("Saved ACF comparisons and verified all three AR(1) designs without fitting.\n")
