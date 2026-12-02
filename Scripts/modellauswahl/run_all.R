# Gesamte Pipeline in der richtigen Reihenfolge ausfuehren (aus dem Wurzelordner des Gruppen-Repos):
#   Rscript Scripts/modellauswahl/run_all.R                      # alles (ca. 15 min)
#   Rscript Scripts/modellauswahl/run_all.R 08                   # ab Skript 08 (z.B. nach geaenderten Wellengrenzen)
#   Rscript Scripts/modellauswahl/run_all.R 22                   # A1, danach alle Abbildungen
#   Rscript Scripts/modellauswahl/run_all.R 11                   # nur die Abbildungen
#   Rscript Scripts/modellauswahl/run_all.R --release            # Abgabelauf: alles ab Schritt 01 (im Gruppen-Repo ohne Quarto-Rendering)
#
# Seit 01./02.12.2026 nicht mehr in der Pipeline (Archiv, ueber dem Kursniveau): 18 (Dichte x Alter als Flaeche), 19 (PCA und
#   Kreuzvalidierung der Kovariatensaetze), 20 (Ankunftszeit, Kaplan-Meier/Cox), 21 (Clusteranalyse), 23 (Modell ueber alle
#   Wellen), 24 (INLA), 25 (zwei Kreis-Faktoren) und die Einzelskripte 26, 28-31; 13 (GAM) laeuft ohne Kreis-Bootstrap;
#   siehe Scripts/modellauswahl/archiv/README.md. 27_poisson_nb2_m1.R (Poisson gegen NB2) laeuft weiter einzeln.
# Jedes Skript laeuft in einem eigenen R-Prozess (wie beim Einzelaufruf); Abbruch beim ersten Fehler.
# Protokoll des Laufs (Modus, Schritte, Git-Stand, Paketversionen):
#   results/modellauswahl/session_info.txt

STEPS <- c("01_kreis_key", "02_clean_covid", "03_audit_structural", "04_clean_structural",
           "05_check_population", "06_pop_sensitivity", "07_agegroups", "08_waves", "09_urban_rural",
           "10_plot_rki_phases", "12_models_wave_age", "13_gam_age", "14_sens_age_unknown",
           "15_compare_schemes", "16_spatial", "17_joint_age_models",
           "22_main_model_tmb",   # Hauptmodell A1 (Random Intercept, theta je Altersgruppe, glmmTMB), braucht Daten aus 16 und Tabellen aus 17
           "11_figures")   # Abbildungen immer zuletzt (braucht Tabellen aus 09, 12-17 und 22)
QMD <- character()   # Quarto-Dokumente (report/) liegen nur im Arbeitsordner, nicht im Gruppen-Repo -> hier nichts zu rendern

if (!file.exists("Scripts/modellauswahl/00_setup.R")) stop("Bitte aus dem Wurzelordner des Gruppen-Repos ausfuehren.")
args <- commandArgs(trailingOnly = TRUE)
release <- "--release" %in% args
args <- args[!startsWith(args, "--")]
from <- if (length(args)) which(startsWith(STEPS, args[1]))[1] else 1L
if (is.na(from)) stop("Unbekannter Startschritt '", args[1], "'. Moeglich: ", paste(substr(STEPS, 1, 2), collapse = ", "))
run <- STEPS[from:length(STEPS)]

if (release) {
  if (from != 1L) stop("--release laeuft immer ab Schritt 01 (ohne Startschritt aufrufen).")
  if (length(QMD) && !nzchar(Sys.which("quarto"))) stop("--release braucht Quarto (https://quarto.org) zum Rendern von report/.")
}
# Umlaute in Abbildungen brauchen eine UTF-8-Locale (Rscript startet auf macOS sonst teils mit "C")
if (.Platform$OS.type != "windows" && !l10n_info()$`UTF-8`) Sys.setenv(LC_ALL = "en_US.UTF-8")
rscript <- file.path(R.home("bin"), "Rscript")
git <- function(...) tryCatch(suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE)), error = function(e) character())
git_start <- c(head = paste(git("rev-parse", "--short", "HEAD"), collapse = ""),
               dirty = length(git("status", "--porcelain", "--untracked-files=no")))

t_all <- Sys.time(); done <- character(); skipped <- character()
for (s in run) {
  cat(sprintf("\n========== %s ==========\n", s))
  t0 <- Sys.time()
  rc <- system2(rscript, file.path("Scripts/modellauswahl", paste0(s, ".R")))
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  if (rc != 0) stop(sprintf("%s abgebrochen (Exit-Code %d) nach %.0f s", s, rc, secs))
  cat(sprintf("---------- %s fertig (%.0f s)\n", s, secs))
  done <- c(done, s)
}
if (release) for (q in QMD) {
  cat(sprintf("\n========== quarto render %s ==========\n", q))
  if (system2("quarto", c("render", q)) != 0) stop("quarto render ", q, " fehlgeschlagen")
  done <- c(done, paste("render", basename(q)))
}
cat(sprintf("\nPipeline fertig: %d Schritte in %.1f Minuten\n", length(done),
            as.numeric(difftime(Sys.time(), t_all, units = "mins"))))

# ---- Protokoll: was ist in diesem Lauf wirklich passiert? (Reproduzierbarkeit in der Gruppe; kein renv) ----------
pk <- c("data.table", "ggplot2", "scales", "ragg", "MASS", "sandwich", "mgcv", "sf", "glmmTMB", "TMB")
writeLines(c(paste("Lauf:", format(Sys.time(), "%Y-%m-%d %H:%M"), "| Modus:", if (release) "Abgabe (--release)" else "Entwicklung"),
             paste("Git-Stand bei Start:", git_start[["head"]],
                   if (git_start[["dirty"]] != "0") sprintf("(+ %s geaenderte versionierte Dateien, nicht committet)", git_start[["dirty"]]) else "(sauber)"),
             paste("Gelaufen:", paste(substr(done, 1, 2), collapse = " ")),
             paste("Uebersprungen:", if (length(skipped)) paste(skipped, collapse = ", ") else "-"),
             R.version.string, paste("Plattform:", R.version$platform),
             paste("Quarto:", if (nzchar(Sys.which("quarto"))) paste(system2("quarto", "--version", stdout = TRUE), collapse = "") else "fehlt"),
             sprintf("%-11s %s", pk, vapply(pk, function(p) tryCatch(as.character(packageVersion(p)), error = function(e) "fehlt"), ""))),
           "results/modellauswahl/session_info.txt")
