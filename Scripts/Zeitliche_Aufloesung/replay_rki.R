# Replay the A1 preprocessing in temporary storage and keep integer known-age counts.
source("Scripts/modellauswahl/00_setup.R")
setDTthreads(2)
out <- "results/Zeitliche_Aufloesung"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
waves <- readRDS(file.path(DIR_CLEAN, "waves.rds"))
weeks <- waves$week_phase[phase %in% waves$phases[type == "Welle", id]]
stopifnot(nrow(weeks) == 132L, !anyDuplicated(weeks$week))

scratch <- tempfile("a1-rki-")
dir.create(scratch)
inputs <- c("key_rki_to_ags.rds", "pop_genesis_adj.rds")
stopifnot(all(file.copy(file.path(DIR_CLEAN, inputs), scratch)))
replay <- new.env(parent = globalenv())
replay$DIR_CLEAN <- scratch
for (name in c("02_clean_covid.R", "07_agegroups.R")) {
  code <- parse(file.path("Scripts/modellauswahl", name))
  stopifnot(identical(code[[1L]], quote(source("Scripts/modellauswahl/00_setup.R"))))
  for (expr in code[-1L]) eval(expr, envir = replay)
  rm(code)
  rm(list = setdiff(ls(replay), "DIR_CLEAN"), envir = replay)
  invisible(gc())
}

key <- c("ags", "grp", "week")
replayed <- readRDS(file.path(scratch, "covid_agegrp.rds"))[scheme == "coarse" & week %in% weeks$week]
saved <- readRDS(file.path(DIR_CLEAN, "covid_agegrp.rds"))[scheme == "coarse" & week %in% weeks$week]
setorderv(replayed, key)
setorderv(saved, key)
cols <- c(key, "cases", "pop_rki", "pop_gen", "inc", "inc_gen")
stopifnot(nrow(replayed) == 369600L, !anyDuplicated(replayed, by = key),
          identical(as.list(replayed[, ..cols]), as.list(saved[, ..cols])))

raw <- readRDS(file.path(scratch, "covid_long.rds"))[week %in% weeks$week]
raw[, grp := factor(age_group(age_num), levels = levels(replayed$grp))]
known <- raw[, .(cases_known = sum(cases_obs)), by = .(ags, grp, week)]
replayed[known, on = key, cases_known := i.cases_known]
unknown <- readRDS(file.path(scratch, "covid_age_unknown.rds"))
stopifnot(!anyNA(replayed$cases_known), all(replayed$cases >= replayed$cases_known),
          identical(as.list(unknown), as.list(readRDS(file.path(DIR_CLEAN, "covid_age_unknown.rds")))))
replayed <- merge(replayed, weeks, by = "week")
raw[weeks, on = "week", phase := i.phase]
audit <- replayed[, .(weeks = uniqueN(week), districts = uniqueN(ags), age_groups = uniqueN(grp),
                      weekly_cells = .N, reported_known_age = sum(cases_known),
                      allocated_unknown_age = sum(cases - cases_known), cases = sum(cases),
                      person_weeks = sum(pop_rki)), by = phase]
unknown[weeks, on = "week", phase := i.phase]
audit[unknown[!is.na(phase), .(reported_unknown_age = sum(cases)), by = phase],
      on = "phase", reported_unknown_age := i.reported_unknown_age]
audit[raw[pop_imputed == TRUE, .(imputed_single_age_year_cells = uniqueN(.SD)),
          by = phase, .SDcols = c("ags", "age", "year")],
      on = "phase", imputed_single_age_year_cells := i.imputed_single_age_year_cells]
audit[is.na(imputed_single_age_year_cells), imputed_single_age_year_cells := 0L]
audit[, unallocated_unknown_age := reported_unknown_age - allocated_unknown_age]
audit[abs(unallocated_unknown_age) < 1e-8, unallocated_unknown_age := 0]
audit[, exact_weekly_match := TRUE]
fwrite(audit, file.path(out, "rki_replay_audit.csv"))
saveRDS(replayed[, .(phase, week, ags, grp, cases, cases_known, pop_rki)],
        file.path(out, "weekly_a1_replay.rds"))
cat("Raw RKI replay matches all saved A1 weekly cells exactly.\n")
