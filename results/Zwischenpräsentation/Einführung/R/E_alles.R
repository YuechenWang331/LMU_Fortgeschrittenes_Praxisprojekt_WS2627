# Einführung: ALLES mit einem Befehl (aus der Projektwurzel, z. B. in der RStudio-Konsole):
#
#   source("results/Zwischenpräsentation/Einführung/R/E_alles.R")
#
# Was passiert:
#   1. Fehlen bereinigte Daten, laufen NUR die dafür nötigen Pipeline-Skripte des Modellteils
#      (01, 02, 04, 06, 07, 08, 09 – je in einem eigenen R-Prozess, wie in run_all.R).
#      Die langen Modellskripte (12–25, z. B. 13_gam_age mit Bootstrap) werden NICHT gebraucht.
#   2. E00_daten.R       -> tabellen/     (alle Zahlen)
#   3. E01_abbildungen.R -> abbildungen/  (alle Bilder)
#   4. Quarto rendert Einfuehrung.html und Einfuehrung_nur_Bilder.html (falls Quarto installiert ist).
# Dauer: ohne vorhandene Daten einige Minuten, sonst unter einer Minute.

if (!file.exists("Scripts/modellauswahl/00_setup.R"))
  stop("Bitte zuerst das Projekt öffnen (LMU_Fortgeschrittenes_Praxisprojekt_WS2627.Rproj): ",
       "getwd() muss die Projektwurzel sein, ist aber ", getwd())

E_ORDNER <- file.path("results", "Zwischenpräsentation", "Einführung")
rscript  <- file.path(R.home("bin"), "Rscript")
if (.Platform$OS.type != "windows" && !l10n_info()$`UTF-8`) Sys.setenv(LC_ALL = "en_US.UTF-8")   # Umlaute
lauf <- function(datei) {
  cat("\n==========", datei, "==========\n")
  rc <- system2(rscript, shQuote(datei))
  if (rc != 0) stop(datei, " ist abgebrochen (Fehler siehe oben).")
}

# ---- 1. bereinigte Daten (nur wenn sie fehlen) ----------------------------------------------------------
clean <- file.path("data_processed", "modellauswahl")
noetig <- c("covid_wave_kreis.rds", "waves.rds", "struct_kreis_const.rds")
if (!all(file.exists(file.path(clean, noetig)))) {
  cat("Bereinigte Daten fehlen -> Pipeline-Schritte 01, 02, 04, 06, 07, 08, 09 laufen (einige Minuten).\n")
  for (s in c("01_kreis_key", "02_clean_covid", "04_clean_structural", "06_pop_sensitivity",
              "07_agegroups", "08_waves", "09_urban_rural"))
    lauf(file.path("Scripts", "modellauswahl", paste0(s, ".R")))
} else cat("Bereinigte Daten vorhanden -> Pipeline wird übersprungen.\n")

# ---- 2./3. Zahlen und Abbildungen ------------------------------------------------------------------------
lauf(file.path(E_ORDNER, "R", "E00_daten.R"))
lauf(file.path(E_ORDNER, "R", "E01_abbildungen.R"))

# ---- 4. Präsentationen rendern --------------------------------------------------------------------------
quarto <- Sys.which("quarto")
if (!nzchar(quarto) && nzchar(Sys.getenv("RSTUDIO_PANDOC")))       # RStudio bringt Quarto mit
  quarto <- file.path(dirname(Sys.getenv("RSTUDIO_PANDOC")), "quarto", "bin", "quarto")
if (nzchar(quarto) && file.exists(quarto)) {
  for (q in c("Einfuehrung.qmd", "Einfuehrung_nur_Bilder.qmd")) {
    cat("\n========== quarto render", q, "==========\n")
    rc <- system2(quarto, c("render", shQuote(file.path(E_ORDNER, q))))
    if (rc != 0) stop("Rendern von ", q, " fehlgeschlagen (Fehler siehe oben).")
  }
  cat("\nFertig. Öffnen:\n  ", file.path(E_ORDNER, "Einfuehrung.html"), "\n  ",
      file.path(E_ORDNER, "Einfuehrung_nur_Bilder.html"), "\n")
} else {
  cat("\nZahlen und Abbildungen sind fertig. Quarto nicht gefunden: bitte Einfuehrung.qmd in RStudio öffnen und auf Render klicken.\n")
}
