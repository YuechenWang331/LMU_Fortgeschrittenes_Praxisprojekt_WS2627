# Reuse A1's exact covariate assembly, contrasts and model formula.
source("Scripts/Modellvergleich/comparison_setup.R")
temporal_out <- "results/Zeitliche_Aufloesung"
model_out <- file.path(temporal_out, "temporal_models")
dir.create(model_out, showWarnings = FALSE)
weekly <- readRDS(file.path(temporal_out, "weekly_a1_replay.rds"))
wave_info <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases[type == "Welle"]
weekly[, week_index := as.integer(week - wave_info$start[match(phase, wave_info$id)]) %/% 7L]
weekly[, grp := factor(grp, GR_COARSE)]
stopifnot(nrow(weekly) == 369600L, uniqueN(weekly$week) == 132L, !anyNA(weekly))
temporal_formula <- update(F_MAIN, . ~ . + grp:time_bin)
fixed_temporal <- reformulas::nobars(temporal_formula)

temporal_panel <- function(w, width, alignment = 0L) {
  weekly[phase == w, .(cases = sum(cases), cases_known = sum(cases_known),
         exposure = sum(pop_rki), duration = .N, start = min(week), end = max(week)),
         by = .(ags, grp, grid_bin = (week_index - alignment) %/% width)]
}
temporal_sample <- function(w, model) {
  d <- temporal_panel(w, if (model == "B1") 1L else 4L)
  a1 <- wave_sample(w)
  cols <- c("ags", "grp", "state", "kt", "z_sgb2", "z_p65", "z_ltour")
  a1_key <- as.data.table(a1)[, ..cols]
  a1_key[, ags := as.character(ags)]
  d <- merge(d, a1_key, by = c("ags", "grp"), all = TRUE)
  roll <- d[, .(cases = sum(cases), exposure = sum(exposure), weeks = sum(duration)), by = .(ags, grp)]
  key <- match(paste(a1$ags, a1$grp), paste(roll$ags, roll$grp))
  stopifnot(!anyNA(d), length(key) == nrow(roll), !anyNA(key),
            max(abs(roll$cases[key] - a1$cases)) < 1e-8,
            max(abs(roll$exposure[key] - a1$pop_rki * a1$n_weeks)) < 1e-7,
            all(roll$weeks[key] == a1$n_weeks),
            all(d[, .N, by = grid_bin]$N == 2800L), all(d$exposure > 0))
  d[, `:=`(time_bin = factor(grid_bin + 1L), ags = factor(ags, levels(a1$ags)),
            lpop = log(exposure))]
  d <- as.data.frame(d)
  rownames(d) <- paste(w, d$ags, d$grp, d$time_bin, sep = "/")
  d
}
