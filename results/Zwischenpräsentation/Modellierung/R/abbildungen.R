# Abbildungen fuer die Modell-Folien der Zwischenpraesentation (Ordner Modellierung/abb/).
# Liest nur fertige Ergebnistabellen aus results/modellauswahl/tables/ – kein Modell wird neu gerechnet.
# Ausfuehren aus dem Wurzelordner des Repos (dort liegt die .Rproj-Datei):
#   Rscript "results/Zwischenpräsentation/Modellierung/R/abbildungen.R"
#
#   ergebnis_heatmap_T4.png   Folie 5 "Ergebnis": Haupttest je Welle (Holm-p) + IRR dünn besiedelt ÷ Großstadt

invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))   # sonst zeichnet ragg Umlaute und „–“ als Punkte
suppressPackageStartupMessages({library(data.table); library(ggplot2); library(scales)})
stopifnot("Bitte aus dem Wurzelordner des Repos ausfuehren" = dir.exists("results/modellauswahl/tables"))
TAB <- "results/modellauswahl/tables"
OUT <- "results/Zwischenpräsentation/Modellierung/abb"
dir.create(OUT, showWarnings = FALSE, recursive = TRUE)

INK <- "#13242e"; MUTED <- "#50626b"
# Farben wie Einführung (E10): orange = Großstadt höher, blau = ländlicher Kreis höher
ORANGE <- "#c4512e"; BLAU <- "#1d6f94"
GR  <- c("0-5", "6-17", "18-39", "40-59", "60-69", "70-79", "80+")
GRL <- c("0–5", "6–17", "18–39", "40–59", "60–69", "70–79", "80+")
dez <- function(x, d = 2) formatC(x, format = "f", digits = d, decimal.mark = ",")

theme_folie <- function(b = 22) theme_minimal(base_size = b) + theme(
  text = element_text(colour = INK),
  panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#e9eef0", linewidth = .4),
  axis.text = element_text(colour = INK), axis.title = element_text(colour = MUTED, size = b - 3),
  legend.position = "bottom", plot.background = element_rect(fill = "white", colour = NA),
  plot.margin = margin(8, 12, 6, 8))
# ragg schreibt nicht in Pfade mit Umlaut ("Zwischenpräsentation") -> erst in tempdir, dann kopieren
save <- function(p, f, w, h) {
  tmp <- file.path(tempdir(), f)
  ggsave(tmp, p, width = w, height = h, dpi = 200, bg = "white", device = ragg::agg_png)
  stopifnot(file.copy(tmp, file.path(OUT, f), overwrite = TRUE))
}

k <- fread(file.path("results/modellauswahl/archiv/tables", "a1faktor_kt_coef.csv"))                       # A1_Faktor (bis 30.11.2026 "A1"): Kreistyp-Koeffizienten
k[, `:=`(grp = factor(grp, GR, GRL), sig = lo > 1 | hi < 1)]
tt <- fread(file.path("results/modellauswahl/archiv/tables", "a1faktor_tests.csv"))[test == "alle Typen"]  # A1_Faktor (bis 30.11.2026 "A1"): Haupttest je Welle

# --- 1. Ergebnis: Haupttest (Holm-p) über der IRR-Heatmap für T4 --------------------------------
d <- k[term == "T4"][, `:=`(x = as.integer(sub("W", "", wave)), y = 8 - as.integer(grp),
                           lab = paste0(dez(irr), fifelse(sig, "*", "")))]
tt[, `:=`(x = as.integer(sub("W", "", wave)), sigH = p_holm < .05,
          lab = paste0(fifelse(p_holm < .001, "< 0,001", dez(p_holm, 3)), fifelse(wave == "W8", "*", "")))]
YP <- 8.32                                                           # Zeile des Haupttests
p1 <- ggplot() +
  geom_tile(data = d, aes(x, y, fill = irr), colour = "white", linewidth = 1.2) +
  geom_text(data = d, aes(x, y, label = lab, fontface = fifelse(sig, "bold", "plain")), size = 6.2, colour = INK) +
  geom_tile(data = tt, aes(x, YP), height = .82, width = .96,
            fill = fifelse(tt$sigH, INK, "#e6ecef"), colour = "white", linewidth = 1.2) +
  geom_text(data = tt, aes(x, YP, label = lab), size = 6.2, fontface = "bold",
            colour = fifelse(tt$sigH, "white", MUTED)) +
  scale_fill_gradient2(low = ORANGE, mid = "#f6f8f9", high = BLAU, midpoint = 0, trans = "log",
                       limits = c(.6, 1.35), oob = squish, breaks = c(.7, .85, 1, 1.15, 1.3), labels = dez,
                       name = "IRR dünn besiedelt ÷ Großstadt   (orange: Großstadt höher · blau: dünn besiedelt höher)",
                       guide = guide_colourbar(barwidth = 20, barheight = .7, title.position = "top")) +
  scale_x_continuous(breaks = 1:8, labels = paste0("W", 1:8), position = "top", expand = c(0, 0)) +
  scale_y_continuous(breaks = c(1:7, YP), labels = c(rev(GRL), "Haupttest\nHolm-p"), expand = c(0, 0)) +
  coord_cartesian(xlim = c(.5, 8.5), ylim = c(.5, YP + .42), clip = "off") +
  labs(x = NULL, y = NULL) + theme_folie(22) +
  theme(panel.grid.major = element_blank(), axis.text.y = element_text(face = "bold", lineheight = .9),
        legend.title = element_text(size = 17, colour = MUTED), legend.text = element_text(size = 16))
save(p1, "ergebnis_heatmap_T4.png", 12, 7.4)

cat("fertig:", paste(list.files(OUT), collapse = ", "), "\n")
