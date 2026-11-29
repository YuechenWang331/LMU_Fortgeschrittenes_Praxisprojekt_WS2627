# Einführung (Zwischenpräsentation): Abbildungen E01–E10 im Stil der Einführungsfolien (helle Fläche, Farben wie v4).
# Einheit überall: gemeldete Fälle je 100.000 und Woche, Mittel der 132 Wellenwochen W1–W8.
# Titel stehen auf der Folie, nicht im Bild.
# Voraussetzung: E00_daten.R wurde ausgeführt (liest dessen Tabellen); für die Karte zusätzlich
#                das Paket sf und data_geo/landkreise_simplify200.geojson (im Repo).
#
# Aufruf aus der Projektwurzel:
#   Rscript "results/Zwischenpräsentation/Einführung/R/E01_abbildungen.R"
#
# Abbildung                         Folie  Inhalt
# (fig08_rki_phasen.png)              1    Wellen W1–W8 – wird NICHT hier erzeugt, sondern in Scripts/modellauswahl/11_figures.R
# E02_inzidenz_alter.png              2    Inzidenz W1–W8 je Altersgruppe (national)
# E01_karte_kreistyp.png           0,3,4  Karte: BBSR-Kreistyp je Kreis (Farben der Einführung)
# E03_inzidenz_kreistyp.png           3    tatsächliche Inzidenz W1–W8 je Kreistyp
# E04a_anteil_1839_kreistyp.png       4    Anteil 18–39 Jahre je Kreistyp
# E04b_karte_anteil_1839.png          4    Karte: Anteil 18–39 Jahre je Kreis
# E05_dag_einfach.png                 5    DAG: Alter -> Kreistyp, Alter -> Inzidenz
# E06_dag_vollstaendig.png           10    DAG mit Bundesland, Strukturmerkmalen, Testverhalten
# E07_standardisierung.png            6    tatsächlich vs. altersstandardisiert je Kreistyp
# E08_zerlegung.png                   7    Abstand = Gleichaltrige (①) + Altersstruktur (②)
# E09_gleichaltrige.png               8    Großstadt vs. dünn besiedelt je Altersgruppe
# E10_heatmap_welle_alter.png         9    Großstadt ÷ dünn besiedelt je Welle x Altersgruppe

source("Scripts/modellauswahl/00_setup.R")
source("Scripts/modellauswahl/00_theme.R")     # lab_de(); Farben/Theme der Einführung werden unten eigens gesetzt

DIR_E    <- file.path("results", "Zwischenpräsentation", "Einführung")
DIR_ETAB <- file.path(DIR_E, "tabellen")
DIR_EFIG <- file.path(DIR_E, "abbildungen")
dir.create(DIR_EFIG, showWarnings = FALSE, recursive = TRUE)

# wie save_fig() aus 00_theme.R, aber in den Ordner der Einführung
save_e <- function(p, name, w, h) {
  dev <- if (requireNamespace("ragg", quietly = TRUE)) ragg::agg_png else function(...) grDevices::png(..., type = "cairo")
  ggsave(file.path(DIR_EFIG, name), p, width = w, height = h, dpi = 200, bg = E_PAPER, device = dev)
}
de  <- function(x, d = 0) formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ",")
KT_KURZ <- c("Großstadt", "Städtischer Kreis", "Ländl. Kreis mit\nVerdichtungsansätzen", "Dünn besiedelter\nländl. Kreis")

# ---- Stil der Einführung (wie die HTML-Version v4) ----
E_PAPER <- "#FAFCFC"; E_INK <- "#13242E"; E_SOFT <- "#50626B"; E_LINE <- "#D3DDE1"
E_BLAU  <- "#1D4FB8"; E_GOLD <- "#D89A3C"; E_HELL <- "#FBF0EA"
E_KT    <- c("#C4512E", "#E5A43A", "#9CC77E", "#2E7D4F")     # Großstadt, städtisch, verdichtet, dünn besiedelt
E_FONT  <- if (requireNamespace("systemfonts", quietly = TRUE) &&
               "Noto Sans" %in% systemfonts::system_fonts()$family) "Noto Sans" else "sans"
COL_STADT <- E_KT[1]; COL_LAND <- E_KT[4]
theme_e <- function(base = 13) {
  theme_minimal(base_size = base, base_family = E_FONT) +
    theme(text = element_text(colour = E_INK), axis.text = element_text(colour = E_SOFT),
          axis.title = element_text(colour = E_SOFT, size = base * .85),
          panel.grid.major = element_line(colour = E_LINE, linewidth = .35), panel.grid.minor = element_blank(),
          plot.background = element_rect(fill = E_PAPER, colour = NA), panel.background = element_rect(fill = E_PAPER, colour = NA),
          plot.caption = element_text(colour = E_SOFT, size = base * .65, hjust = 0), plot.caption.position = "plot",
          legend.position = "bottom", plot.margin = margin(10, 14, 8, 10))
}
EINH <- "Fälle je 100.000 und Woche (Mittel W1–W8)"
GR_LAB <- gsub("-", "–", GR_COARSE)

na <- fread(file.path(DIR_ETAB, "E_inzidenz_alter.csv"))
kg <- fread(file.path(DIR_ETAB, "E_kreistyp_gesamt.csv"))
ta <- fread(file.path(DIR_ETAB, "E_kreistyp_alter.csv"))
tw <- fread(file.path(DIR_ETAB, "E_kreistyp_welle_alter.csv"))
na[, grp := factor(grp, GR_COARSE, GR_LAB)]
ta[, grp := factor(grp, GR_COARSE, GR_LAB)]
tw[, grp := factor(grp, GR_COARSE, GR_LAB)]
cap_daten <- "RKI SurvStat · 400 Kreise · W1–W8 (132 Wochen) · BBSR-Kreistyp 2020"

# ---- E02: Inzidenz je Altersgruppe (Folie 2) --------------------------------------------------------------
na[, hoch := rank(-inz) <= 2]
p <- ggplot(na, aes(inz, grp, fill = hoch)) +
  geom_col(width = .7) +
  geom_text(aes(label = de(inz)), hjust = -.15, size = 3.6) +
  scale_fill_manual(values = c(`TRUE` = "#1D4E6B", `FALSE` = "#9DB9C8"), guide = "none") +
  scale_y_discrete(limits = rev(GR_LAB)) +
  scale_x_continuous(labels = lab_de, expand = expansion(mult = c(0, .14))) +
  labs(x = EINH, y = NULL, caption = cap_daten) +
  theme_e() + theme(panel.grid.major.y = element_blank())
save_e(p, "E02_inzidenz_alter.png", 7.5, 5)

# ---- E03: tatsächliche Inzidenz je Kreistyp (Folie 3) -----------------------------------------------------
kg[, ktf := factor(kt, 1:4, KT_KURZ)]
p <- ggplot(kg, aes(ktf, tatsaechlich, fill = ktf)) +
  geom_col(width = .65) +
  geom_text(aes(label = de(tatsaechlich)), vjust = -.5, size = 3.8, fontface = "bold") +
  scale_fill_manual(values = setNames(E_KT, KT_KURZ), guide = "none") +
  scale_y_continuous(labels = lab_de, expand = expansion(mult = c(0, .1))) +
  labs(x = NULL, y = EINH, caption = cap_daten) +
  theme_e() + theme(panel.grid.major.x = element_blank())
save_e(p, "E03_inzidenz_kreistyp.png", 6.5, 5)

# ---- E04a: Anteil 18–39 je Kreistyp (Folie 4) ---------------------------------------------------------------
a18 <- ta[grp == "18–39"][, ktf := factor(kt, 1:4, KT_KURZ)]
p <- ggplot(a18, aes(100 * anteil, ktf, fill = ktf)) +
  geom_col(width = .65) +
  geom_text(aes(label = paste0(de(100 * anteil, 1), " %")), hjust = -.15, size = 3.8, fontface = "bold") +
  scale_fill_manual(values = setNames(E_KT, KT_KURZ), guide = "none") +
  scale_y_discrete(limits = rev(KT_KURZ)) +
  scale_x_continuous(expand = expansion(mult = c(0, .2))) +
  labs(x = "Anteil der 18- bis 39-Jährigen an der Bevölkerung (%)", y = NULL) +
  theme_e() + theme(panel.grid.major.y = element_blank())
save_e(p, "E04a_anteil_1839_kreistyp.png", 6.5, 3.6)

# ---- E04b: Karte Anteil 18–39 je Kreis (Folie 4) --------------------------------------------------------------
# Kreisgrenzen: kreis_geo.rds aus 16_spatial.R, falls vorhanden; sonst direkt aus data_geo/ (gleicher Code wie 16_spatial.R,
# damit die Einführung NICHT die Modellskripte 12–15 braucht)
f_geo   <- file.path(DIR_CLEAN, "kreis_geo.rds")
f_json  <- file.path("data_geo", "landkreise_simplify200.geojson")
hat_geo <- requireNamespace("sf", quietly = TRUE) && (file.exists(f_geo) || file.exists(f_json))
if (hat_geo) {
  suppressPackageStartupMessages(library(sf))
  if (file.exists(f_geo)) g <- readRDS(f_geo) else {
    g <- st_read(f_json, quiet = TRUE)
    g <- g[as.character(g$GF) == "4", ]
    g$ags <- sprintf("%05d", as.integer(g$AGS))
    g$ags[g$ags == "16056"] <- "16063"
    g <- aggregate(g["ags"], by = list(ags = g$ags), FUN = function(x) x[1])[, "ags"]
    g <- st_transform(g[order(g$ags), ], 25832)
    g$state <- substr(g$ags, 1, 2)
  }
  const <- readRDS(file.path(DIR_CLEAN, "struct_kreis_const.rds"))
  st <- st_buffer(aggregate(st_buffer(g["state"], 150), by = list(land = g$state), FUN = function(x) x[1]), -150)
  gm <- merge(g, const[, .(ags, anteil_18_39 = anteil_18_39_mean)], by = "ags")
  karte <- theme_e() + theme(axis.text = element_blank(), panel.grid.major = element_blank(), axis.title = element_blank(),
                             legend.key.width = unit(1.4, "cm"))
  quelle_geo <- "Kreisgrenzen: © GeoBasis-DE / BKG (Daten verändert), vereinfacht"
  # E01: Kreistyp je Kreis (Folien 0, 3, 4)
  kt_lang <- gsub("\n", " ", KT_KURZ)
  gk <- merge(g, const[, .(ags, kt = factor(kreistyp_code, 1:4, kt_lang))], by = "ags")
  p <- ggplot(gk) + geom_sf(aes(fill = kt), colour = E_PAPER, linewidth = .08) +
    geom_sf(data = st, fill = NA, colour = E_INK, linewidth = .3) +
    scale_fill_manual(values = setNames(E_KT, kt_lang), name = NULL) +
    guides(fill = guide_legend(ncol = 2)) + labs(caption = quelle_geo) + karte
  save_e(p, "E01_karte_kreistyp.png", 6, 7.5)
  # E04b: Anteil 18–39 je Kreis (Folie 4)
  p <- ggplot(gm) + geom_sf(aes(fill = anteil_18_39), colour = E_PAPER, linewidth = .08) +
    geom_sf(data = st, fill = NA, colour = E_INK, linewidth = .3) +
    scale_fill_gradient(low = "#EEF3F6", high = "#1D4E6B", name = "Anteil 18–39 (%)", labels = function(x) de(x, 0)) +
    labs(caption = quelle_geo) + karte
  save_e(p, "E04b_karte_anteil_1839.png", 6, 7.5)
} else message("E01/E04b übersprungen: Paket sf oder data_geo/landkreise_simplify200.geojson fehlt")

# ---- E05/E06: DAGs (Folien 5 und 10) --------------------------------------------------------------------------
dag_plot <- function(nodes, edges) {   # Titel steht auf der Folie
  ggplot() +
    geom_segment(data = edges, aes(x = x, y = y, xend = xend, yend = yend, linetype = typ, colour = typ),
                 arrow = arrow(length = unit(.25, "cm"), type = "closed"), linewidth = .7) +
    geom_label(data = nodes, aes(x, y, label = label, fill = art, colour = art), size = 4.2, fontface = "bold",
               label.padding = unit(.45, "lines"), linewidth = .4) +
    geom_text(data = nodes[!is.na(hinweis)], aes(x, y - .13, label = hinweis), size = 3, colour = E_SOFT) +
    scale_fill_manual(values = c(confounder = E_INK, ziel = "#DDECF1", unbeob = E_PAPER), guide = "none") +
    scale_colour_manual(values = c(confounder = "white", ziel = E_INK, unbeob = E_SOFT,
                                   kausal = E_INK, frage = E_BLAU, gestrichelt = "#9AA9B0"), guide = "none") +
    scale_linetype_manual(values = c(kausal = "solid", frage = "dashed", gestrichelt = "dotted"), guide = "none") +
    coord_cartesian(xlim = c(-.1, 1.1), ylim = c(-.25, 1.1)) +
    theme_void(base_size = 11, base_family = E_FONT) +
    theme(plot.margin = margin(14, 16, 10, 14), plot.background = element_rect(fill = E_PAPER, colour = NA))
}

n5 <- data.table(x = c(.5, .05, .95), y = c(.95, .1, .1), label = c("Alter", "Kreistyp", "Inzidenz"),
                 art = c("confounder", "ziel", "ziel"), hinweis = c(NA, NA, NA))
e5 <- data.table(x = c(.45, .55, .17), y = c(.85, .85, .1), xend = c(.1, .9, .82), yend = c(.2, .2, .1),
                 typ = c("kausal", "kausal", "frage"))
p <- dag_plot(n5, e5) +
  annotate("text", x = .12, y = .6, label = "Städte haben mehr\njunge Erwachsene", size = 3.6, colour = E_SOFT, hjust = .5) +
  annotate("text", x = .88, y = .6, label = "Junge melden\nmehr Fälle", size = 3.6, colour = E_SOFT, hjust = .5) +
  annotate("text", x = .5, y = .17, label = "Was wir wissen wollen", size = 3.6, colour = E_BLAU, fontface = "bold")
save_e(p, "E05_dag_einfach.png", 7.5, 4.6)

n6 <- data.table(x = c(.08, .5, .92, .05, .95, .5), y = c(.95, .95, .95, .1, .1, -.12),
                 label = c("Alter", "Bundesland", "Strukturmerkmale", "Kreistyp", "Inzidenz", "Test-/Meldeverhalten"),
                 art = c("confounder", "confounder", "confounder", "ziel", "ziel", "unbeob"),
                 hinweis = c("Modell: je Altersgruppe", "Modell: feste Effekte", "Modell: Kovariaten (vorl.)", NA, NA, NA))
e6 <- data.table(x = c(.08, .1, .47, .53, .89, .92, .17, .62), y = c(.75, .75, .75, .75, .75, .75, .1, -.1),
                 xend = c(.06, .85, .1, .9, .12, .94, .82, .88), yend = c(.2, .2, .2, .2, .2, .2, .1, .04),
                 typ = c(rep("kausal", 6), "frage", "gestrichelt"))
p <- dag_plot(n6, e6)
save_e(p, "E06_dag_vollstaendig.png", 8.5, 5.2)

# ---- E07: tatsächlich vs. standardisiert (Folie 6) ----------------------------------------------------------------
p <- ggplot(kg, aes(y = ktf)) +
  geom_segment(aes(x = tatsaechlich, xend = standardisiert, yend = ktf), colour = E_SOFT,
               arrow = arrow(length = unit(.18, "cm"), type = "closed"), linewidth = .6) +
  geom_point(aes(x = tatsaechlich), shape = 21, size = 3.6, fill = E_PAPER, colour = E_SOFT, stroke = 1) +
  geom_point(aes(x = standardisiert, fill = ktf), shape = 21, size = 4.4, colour = E_PAPER, stroke = .8) +
  geom_text(aes(x = standardisiert, label = de(standardisiert)), vjust = -1.2, size = 3.4, fontface = "bold", colour = E_INK) +
  scale_fill_manual(values = setNames(E_KT, KT_KURZ), guide = "none") +
  scale_y_discrete(limits = rev(KT_KURZ)) +
  scale_x_continuous(labels = lab_de, expand = expansion(mult = .08)) +
  labs(x = paste0(EINH, " · hohl = tatsächlich, voll = altersstandardisiert"), y = NULL, caption = cap_daten) +
  theme_e()
save_e(p, "E07_standardisierung.png", 8, 4.6)

# ---- E08: Zerlegung (Folie 7) --------------------------------------------------------------------------------------
z <- data.table(teil = factor(c("① unter Gleichaltrigen", "② Altersstruktur", "tatsächlicher Abstand"),
                              levels = c("① unter Gleichaltrigen", "② Altersstruktur", "tatsächlicher Abstand")),
                von = c(0, kg[kt == 1, standardisiert] - kg[kt == 4, standardisiert], 0),
                bis = c(kg[kt == 1, standardisiert] - kg[kt == 4, standardisiert],
                        kg[kt == 1, tatsaechlich] - kg[kt == 4, tatsaechlich], kg[kt == 1, tatsaechlich] - kg[kt == 4, tatsaechlich]))
z[, wert := bis - von]
p <- ggplot(z) +
  geom_rect(aes(xmin = as.integer(teil) - .32, xmax = as.integer(teil) + .32, ymin = von, ymax = bis, fill = teil)) +
  geom_text(aes(x = as.integer(teil), y = pmin(von, bis), label = paste0(ifelse(wert > 0, "+", ""), de(wert))),
            vjust = 1.5, size = 4.4, fontface = "bold") +
  geom_hline(yintercept = 0, colour = E_INK) +
  scale_x_continuous(breaks = 1:3, labels = levels(z$teil)) +
  scale_y_continuous(labels = lab_de, expand = expansion(mult = c(.18, .05))) +
  scale_fill_manual(values = c(E_BLAU, E_GOLD, COL_STADT), guide = "none") +
  labs(x = NULL, y = "Großstadt − dünn besiedelt\n(Fälle je 100.000 und Woche)", caption = cap_daten) +
  theme_e() + theme(panel.grid.major.x = element_blank())
save_e(p, "E08_zerlegung.png", 7.5, 4.8)

# ---- E09: Gleichaltrige, Großstadt vs. dünn besiedelt (Folie 8) ------------------------------------------------------
gd <- dcast(ta[kt %in% c(1, 4)], grp ~ kt, value.var = "inz")
setnames(gd, c("1", "4"), c("stadt", "land"))
gd[, `:=`(ratio = stadt / land, hl = grp %in% c("18–39", "70–79"))]
xr <- max(gd$land) * 1.02
p <- ggplot(gd, aes(y = grp)) +
  geom_tile(data = gd[hl == TRUE], aes(x = xr * .62, width = xr * 1.3, height = .85), fill = E_HELL) +
  geom_segment(aes(x = stadt, xend = land, yend = grp), colour = E_LINE, linewidth = 2) +
  geom_point(aes(x = stadt), colour = COL_STADT, size = 3.6) +
  geom_point(aes(x = land), colour = COL_LAND, size = 3.6) +
  geom_text(aes(x = xr * 1.12, label = de(ratio, 3), fontface = ifelse(hl, "bold", "plain")), size = 3.8) +
  annotate("text", x = xr * 1.12, y = 7.6, label = "Stadt ÷ Land", size = 3.4, colour = E_SOFT, fontface = "bold") +
  scale_y_discrete(limits = rev(GR_LAB)) +
  scale_x_continuous(labels = lab_de, expand = expansion(mult = c(0, .02))) +
  coord_cartesian(xlim = c(0, xr * 1.2), clip = "off") +
  labs(x = paste0(EINH, " · rot = Großstadt, grün = dünn besiedelt"), y = NULL, caption = cap_daten) +
  theme_e() + theme(panel.grid.major.y = element_blank())
save_e(p, "E09_gleichaltrige.png", 8.5, 5)

# ---- E10: Heatmap Großstadt ÷ dünn besiedelt je Welle x Altersgruppe (Folie 9) -----------------------------------------
hw <- dcast(tw[kt %in% c(1, 4)], phase + grp ~ kt, value.var = "inz")
setnames(hw, c("1", "4"), c("stadt", "land"))
hw[, `:=`(ratio = stadt / land, phase = factor(phase, paste0("W", 1:8)))]
p <- ggplot(hw, aes(phase, grp, fill = ratio)) +
  geom_tile(colour = "white", linewidth = .8) +
  geom_text(aes(label = de(ratio, 2), colour = abs(ratio - 1) > .25), size = 3.3, fontface = "bold", show.legend = FALSE) +
  scale_colour_manual(values = c(`TRUE` = "white", `FALSE` = E_INK)) +
  scale_fill_gradient2(low = E_BLAU, mid = "#EEF1F1", high = COL_STADT, midpoint = 1, limits = c(.6, 1.5),
                       oob = scales::squish, name = "Großstadt ÷ dünn besiedelt") +
  scale_y_discrete(limits = rev(GR_LAB)) +
  labs(x = NULL, y = NULL, caption = paste0(cap_daten, " · < 1 blau: Großstadt niedriger, > 1 rot: höher; nicht adjustiert")) +
  theme_e() + theme(panel.grid.major = element_blank(), legend.key.width = unit(1.4, "cm"))
save_e(p, "E10_heatmap_welle_alter.png", 8.5, 5.2)

cat("gespeichert:", DIR_EFIG, "\n")
