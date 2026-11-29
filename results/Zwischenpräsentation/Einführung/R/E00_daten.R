# Einführung (Zwischenpräsentation): alle Zahlen für die Folien.
# Grundlage: bereinigte Daten der Modellauswahl-Pipeline (400 Kreise, Berlin zusammengefasst,
#            Wellen W1–W8, RKI-Bevölkerung, Fälle ohne Alter verteilt).
# Voraussetzung: Scripts/modellauswahl/run_all.R (mindestens 01–09) wurde ausgeführt.
#
# Aufruf aus der Projektwurzel:
#   Rscript "results/Zwischenpräsentation/Einführung/R/E00_daten.R"
#
# Eingabe : data_processed/modellauswahl/covid_wave_kreis.rds   (Kreis x Phase x Altersgruppe, aus 09_urban_rural.R)
#           data_processed/modellauswahl/waves.rds              (Welleneinteilung, aus 08_waves.R)
#           data_processed/modellauswahl/struct_kreis_const.rds (Kreistyp BBSR 2020, aus 04_clean_structural.R)
# Ausgabe : results/Zwischenpräsentation/Einführung/tabellen/
#             E_inzidenz_alter.csv                 -> Folie 2  (Abb. E02)
#             E_kreistyp_gesamt.csv                -> Folien 3, 6, 7 (Abb. E03, E07, E08)
#             E_kreistyp_alter.csv                 -> Folien 4, 8 (Abb. E04a, E09)
#             E_kreistyp_welle_alter.csv           -> Folie 9  (Abb. E10)
#             einfuehrung_zahlen.csv               -> alle Zahlen im Folientext (Einfuehrung.qmd liest diese Datei)
#
# Definitionen
#   Inzidenz je Welle   = Fälle der Welle / mittlere Bevölkerung der Welle * 100.000 (wie in 08_waves.R / 09_urban_rural.R)
#   Inzidenz W1–W8      = mittlere wöchentliche Inzidenz in W1–W8: Summe der Inzidenzen der acht Wellen / Anzahl Wellenwochen (132)
#                         -> Einheit wie im Bericht: gemeldete Fälle je 100.000 und Woche
#   gepoolt             = Fälle und Bevölkerung aller Kreise eines Typs zusammengezählt (bevölkerungsgewichtet,
#                         wie agg_ratio() in 09_urban_rural.R)
#   altersstandardisiert = Summe über Altersgruppen: Inzidenz der Gruppe x Standardgewicht;
#                          Standardgewicht = Anteil der Gruppe an der Bevölkerung aller 400 Kreise (Mittel über W1–W8)

source("Scripts/modellauswahl/00_setup.R")

DIR_E   <- file.path("results", "Zwischenpräsentation", "Einführung")
DIR_ETAB <- file.path(DIR_E, "tabellen")
dir.create(DIR_ETAB, showWarnings = FALSE, recursive = TRUE)

kw    <- readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))
wv    <- readRDS(file.path(DIR_CLEAN, "waves.rds"))
const <- readRDS(file.path(DIR_CLEAN, "struct_kreis_const.rds"))
WAVES <- wv$phases[type == "Welle", id]
NW    <- sum(wv$phases[type == "Welle", weeks])          # 132 Wellenwochen

d <- merge(kw[phase %in% WAVES], const[, .(ags, kt = kreistyp_code)], by = "ags")
d[, grp := factor(as.character(grp), levels = GR_COARSE)]
stopifnot(uniqueN(d$ags) == 400, !anyNA(d$kt), setequal(unique(d$phase), WAVES))

# ---- 1. Kreistyp x Welle x Altersgruppe (gepoolt) ---------------------------------------------------
tw <- d[, .(cases = sum(cases), pop = sum(pop_rki)), by = .(kt, phase, grp)]
tw[, inz := cases / pop * 1e5]

# ---- 2. Kreistyp x Altersgruppe: Wochenmittel über W1–W8; Altersanteile je Kreistyp ------------------------
ta <- tw[, .(inz = sum(inz) / NW, pop = mean(pop)), by = .(kt, grp)]
ta[, anteil := pop / sum(pop), by = kt]

# ---- 3. National je Altersgruppe (Folie 2) -----------------------------------------------------------
na <- d[, .(cases = sum(cases), pop = sum(pop_rki)), by = .(phase, grp)][
  , .(inz = sum(cases / pop * 1e5) / NW), by = grp][order(grp)]

# ---- 4. Kreistyp gesamt: tatsächlich und altersstandardisiert ----------------------------------------
tt <- d[, .(cases = sum(cases), pop = sum(pop_rki)), by = .(kt, phase)][, .(tatsaechlich = sum(cases / pop * 1e5) / NW), by = kt]
sw <- ta[, .(pop = sum(pop)), by = grp][, w := pop / sum(pop)]           # Standardgewichte (alle 400 Kreise)
st <- merge(ta, sw[, .(grp, w)], by = "grp")[, .(standardisiert = sum(inz * w)), by = kt]
kg <- merge(tt, st, by = "kt")[order(kt)]
kg[, n_kreise := const[, .N, by = .(kt = kreistyp_code)][match(kg$kt, kt), N]]

# ---- 5. Zahlen für den Folientext --------------------------------------------------------------------
v  <- function(tab, k, col) tab[kt == k][[col]]
ag <- dcast(ta, grp ~ kt, value.var = "inz")
setnames(ag, as.character(1:4), paste0("t", 1:4))
ag[, ratio := t1 / t4]
an <- dcast(ta, grp ~ kt, value.var = "anteil")
setnames(an, as.character(1:4), paste0("t", 1:4))
r1839 <- ag[grp == "18-39", ratio]; r7079 <- ag[grp == "70-79", ratio]

Z <- rbindlist(list(
  data.table("n_kreise", 400, "Kreise (Berlin zusammengefasst)"),
  data.table("n_wochen_wellen", NW, "Wochen in W1–W8"),
  data.table("inz_max_alter", max(na$inz), "höchste Inzidenz je 100.000 und Woche (W1–W8) einer Altersgruppe (national)"),
  data.table("inz_7079", na[grp == "70-79", inz], "Inzidenz je 100.000 und Woche (W1–W8), 70–79 Jahre (national)"),
  data.table("faktor_alter", max(na$inz) / na[grp == "70-79", inz], "höchste Altersgruppe / 70–79"),
  data.table("tats_t1", v(kg, 1, "tatsaechlich"), "tatsächliche Inzidenz je 100.000 und Woche (W1–W8), Großstadt"),
  data.table("tats_t4", v(kg, 4, "tatsaechlich"), "tatsächliche Inzidenz je 100.000 und Woche (W1–W8), dünn besiedelt"),
  data.table("std_t1", v(kg, 1, "standardisiert"), "altersstandardisiert, Großstadt"),
  data.table("std_t4", v(kg, 4, "standardisiert"), "altersstandardisiert, dünn besiedelt"),
  data.table("ratio_tats", v(kg, 1, "tatsaechlich") / v(kg, 4, "tatsaechlich"), "Großstadt ÷ dünn, tatsächlich"),
  data.table("ratio_std", v(kg, 1, "standardisiert") / v(kg, 4, "standardisiert"), "Großstadt ÷ dünn, standardisiert"),
  data.table("diff_tats", v(kg, 1, "tatsaechlich") - v(kg, 4, "tatsaechlich"), "Großstadt − dünn, tatsächlich"),
  data.table("diff_std", v(kg, 1, "standardisiert") - v(kg, 4, "standardisiert"), "Großstadt − dünn, standardisiert (= ①)"),
  data.table("diff_alter", (v(kg, 1, "tatsaechlich") - v(kg, 4, "tatsaechlich")) -
                           (v(kg, 1, "standardisiert") - v(kg, 4, "standardisiert")), "Beitrag der Altersstruktur (= ②)"),
  data.table("anteil_1839_t1", 100 * an[grp == "18-39", t1], "Anteil 18–39 in %, Großstadt"),
  data.table("anteil_1839_t4", 100 * an[grp == "18-39", t4], "Anteil 18–39 in %, dünn besiedelt"),
  data.table("inz_1839_t1", ag[grp == "18-39", t1], "Inzidenz je 100.000 und Woche (W1–W8), 18–39, Großstadt"),
  data.table("inz_1839_t4", ag[grp == "18-39", t4], "Inzidenz je 100.000 und Woche (W1–W8), 18–39, dünn besiedelt"),
  data.table("inz_7079_t1", ag[grp == "70-79", t1], "Inzidenz je 100.000 und Woche (W1–W8), 70–79, Großstadt"),
  data.table("inz_7079_t4", ag[grp == "70-79", t4], "Inzidenz je 100.000 und Woche (W1–W8), 70–79, dünn besiedelt"),
  data.table("ratio_1839", r1839, "Großstadt ÷ dünn, 18–39"),
  data.table("ratio_7079", r7079, "Großstadt ÷ dünn, 70–79"),
  data.table("ratio_ratio", r1839 / r7079, "Verhältnis der Verhältnisse 18–39 / 70–79"),
  data.table("ost_t4", const[kreistyp_code == 4 & state %in% c("11", "12", "13", "14", "15", "16"), .N],
             "dünn besiedelte Kreise im Osten (inkl. Berlin-Länder 11–16)")
), use.names = FALSE)
setnames(Z, c("name", "wert", "beschreibung"))

# ---- 6. Speichern ----------------------------------------------------------------------------------------
fwrite(na, file.path(DIR_ETAB, "E_inzidenz_alter.csv"))
fwrite(kg, file.path(DIR_ETAB, "E_kreistyp_gesamt.csv"))
fwrite(ta[order(kt, grp), .(kt, grp, inz, anteil)], file.path(DIR_ETAB, "E_kreistyp_alter.csv"))
fwrite(tw[order(kt, phase, grp), .(kt, phase, grp, cases, pop, inz)], file.path(DIR_ETAB, "E_kreistyp_welle_alter.csv"))
fwrite(Z, file.path(DIR_ETAB, "einfuehrung_zahlen.csv"))
print(kg)
print(Z[, .(name, wert = round(wert, 3))], nrows = 100)
cat("gespeichert:", DIR_ETAB, "\n")
