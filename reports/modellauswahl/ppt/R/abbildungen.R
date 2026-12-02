# Abbildungen und Kennzahlen fuer die Folien reports/modellauswahl/ppt/A1_Zwischenpraesentation.qmd
# Aus dem Wurzelordner des Repos ausfuehren:  LANG=de_DE.UTF-8 Rscript reports/modellauswahl/ppt/R/abbildungen.R
#
# Einfuehrung (angelehnt an die Einfuehrung eines Gruppenmitglieds), aber mit denselben 400 Kreisen wie das Modell
# und durchgehend als Verhaeltnis Land / Grossstadt (wie im Modell):
#   gepoolte Inzidenz = Summe der Faelle / Summe der Personenwochen x 100.000 (je Woche), Wochen 2020-2023.
# Modellteil: Kreistyp-Effekte und Tests von A1 aus results/modellauswahl/tables/main_*.csv (Skript 22),
#   beschreibende Vergleiche je Welle aus covid_wave_kreis.rds.
# Ausgabe: abb/*.png, tabellen/kennzahlen.csv

suppressPackageStartupMessages({library(sf); library(ggplot2); library(data.table)})
source("Scripts/modellauswahl/00_setup.R")
PPT <- "reports/modellauswahl/ppt"
ABB <- file.path(PPT, "abb")
dir.create(ABB, showWarnings = FALSE); dir.create(file.path(PPT, "tabellen"), showWarnings = FALSE)

# ---- Stil -------------------------------------------------------------------------------------------------------
INK <- "#13242e"; MUTED <- "#50626b"; LINE <- "#d3dde1"; BG <- "#FAFCFC"
KT_COL <- c(T1 = "#c4512e", T2 = "#e6a23c", T3 = "#9cc77c", T4 = "#2e7d4f")
KT_LAB <- c(T1 = "Großstadt", T2 = "städtisch", T3 = "ländl. verdichtet", T4 = "ländl. dünn")
LAND_HOCH <- "#1d5f8a"; STADT_HOCH <- "#c4512e"
AGE_LAB <- setNames(sub("-", "–", GR_COARSE), GR_COARSE)
komma <- function(x, d = 1) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
th <- function(base = 22) theme_minimal(base_size = base) + theme(
  text = element_text(colour = INK), axis.text = element_text(colour = MUTED), panel.grid.minor = element_blank(),
  panel.grid.major = element_line(colour = "#e6ecee", linewidth = .4), plot.background = element_rect(fill = BG, colour = NA),
  panel.background = element_rect(fill = BG, colour = NA), legend.position = "none", plot.margin = margin(10, 14, 10, 10))
save <- function(p, name, w, h) ggsave(file.path(ABB, name), p, width = w, height = h, dpi = 200, bg = BG, device = ragg::agg_png)

# ---- Daten -------------------------------------------------------------------------------------------------------
cv <- model_covariates()[, .(ags, T = sub("_.*$", "", as.character(kt)))]
wk <- readRDS(file.path(DIR_CLEAN, "covid_agegrp.rds"))[scheme == "coarse" & year %in% 2020:2023]
wk <- merge(wk[, .(ags, week, grp = as.character(grp), cases, pop = pop_rki)], cv, by = "ags")
stopifnot(uniqueN(wk$ags) == 400)
inz <- function(d, by) d[, .(inz = sum(cases) / sum(pop) * 1e5), by = by]
K <- list()                                      # Kennzahlen fuer die Folien

# E2: Faelle je Welle (Anteil W1-W8)
WAVES <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases
wp <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$week_phase
K$anteil_w1_w8 <- wk[, .(cases = sum(cases)), by = week][merge(wp, WAVES[, .(phase = id, type)], by = "phase"), on = "week", nomatch = 0][
  , sum(cases[type == "Welle"]) / sum(cases)]

# E3: Altersgruppen
alt <- inz(wk, "grp")[match(GR_COARSE, grp)]
K$alt <- alt
p <- ggplot(alt, aes(inz, factor(grp, rev(GR_COARSE)))) +
  geom_col(aes(fill = inz >= sort(inz, TRUE)[2]), width = .66) +
  geom_text(aes(label = komma(inz, 0)), hjust = -.15, size = 8, fontface = "bold", colour = INK) +
  scale_fill_manual(values = c(`TRUE` = "#1f4e6b", `FALSE` = "#9fb7c6")) +
  scale_y_discrete(labels = AGE_LAB) + scale_x_continuous(expand = expansion(c(0, .14))) +
  labs(x = "gemeldete Fälle je 100.000 und Woche (2020–2023)", y = NULL) +
  th(26) + theme(panel.grid.major.y = element_blank(), axis.text.y = element_text(size = 26, colour = INK))
save(p, "e3_altersgruppen.png", 9.5, 6.2)

# E4: Kreistyp (alle Altersgruppen) + Karte
ktz <- inz(wk, "T")[order(T)]
K$kt <- ktz
p <- ggplot(ktz, aes(T, inz, fill = T)) + geom_col(width = .66) +
  geom_text(aes(label = komma(inz, 1)), vjust = -.5, size = 8, fontface = "bold", colour = INK) +
  scale_fill_manual(values = KT_COL) + scale_x_discrete(labels = c(T1 = "Groß-\nstadt", T2 = "städ-\ntisch", T3 = "ländl.\nverdichtet", T4 = "ländl.\ndünn")) +
  scale_y_continuous(expand = expansion(c(0, .12))) + labs(x = NULL, y = "Fälle je 100.000 und Woche") +
  th(24) + theme(panel.grid.major.x = element_blank(), axis.text.x = element_text(size = 19, colour = INK, lineheight = .9))
save(p, "e4_kreistyp_inzidenz.png", 6.4, 6.2)
geo <- merge(readRDS(file.path(DIR_CLEAN, "kreis_geo.rds")), cv, by = "ags")
p <- ggplot(geo) + geom_sf(aes(fill = T), colour = "white", linewidth = .08) + scale_fill_manual(values = KT_COL, labels = KT_LAB, name = NULL) +
  theme_void(base_size = 22) + theme(legend.position = "bottom", legend.text = element_text(size = 20, colour = INK),
                                     plot.background = element_rect(fill = BG, colour = NA)) +
  guides(fill = guide_legend(nrow = 2, override.aes = list(colour = NA)))
save(p, "e1_karte_kreistyp.png", 6.4, 8.2)

# E5: Altersstruktur je Kreistyp
pop_k <- wk[, .(pop = mean(pop)), by = .(ags, T, grp)]              # mittlere Bevoelkerung je Kreis und Altersgruppe
anteil <- pop_k[, .(a1839 = sum(pop[grp == "18-39"]) / sum(pop), a60 = sum(pop[grp %in% c("60-69", "70-79", "80+")]) / sum(pop)), by = T][order(T)]
K$anteil <- anteil
al <- melt(anteil, id.vars = "T", variable.name = "gruppe", value.name = "anteil")
al[, gruppe := factor(gruppe, c("a1839", "a60"), c("Anteil 18–39 Jahre", "Anteil 60+ Jahre"))]
p <- ggplot(al, aes(anteil * 100, factor(T, rev(names(KT_LAB))), fill = T)) + geom_col(width = .66) +
  geom_text(aes(label = komma(anteil * 100, 1)), hjust = -.15, size = 7.5, fontface = "bold", colour = INK) +
  facet_wrap(~gruppe) + scale_fill_manual(values = KT_COL) + scale_y_discrete(labels = KT_LAB) +
  scale_x_continuous(expand = expansion(c(0, .2))) + labs(x = "% der Bevölkerung (Mittel 2020–2023)", y = NULL) +
  th(24) + theme(panel.grid.major.y = element_blank(), strip.text = element_text(size = 24, face = "bold", colour = INK, hjust = 0),
                 axis.text.y = element_text(size = 22, colour = INK))
save(p, "e5_altersstruktur.png", 10, 5.6)

# E6: Gleichaltrige (T1 gegen T4) und Standardisierung
ga <- dcast(inz(wk[T %in% c("T1", "T4")], c("T", "grp")), grp ~ T, value.var = "inz")[match(GR_COARSE, grp)]
ga[, ratio := T4 / T1]
K$gleichaltrig <- ga
w_nat <- wk[, .(pop = sum(pop)), by = grp][, w := pop / sum(pop)]
st <- merge(inz(wk, c("T", "grp")), w_nat[, .(grp, w)], by = "grp")[, .(std = sum(inz * w)), by = T]
K$roh_T4_T1 <- ktz[T == "T4", inz] / ktz[T == "T1", inz]
K$std_T4_T1 <- st[T == "T4", std] / st[T == "T1", std]
gl <- melt(ga[, .(grp, T1, T4)], id.vars = "grp", variable.name = "T", value.name = "inz")
yl <- factor(ga$grp, rev(GR_COARSE))
p <- ggplot() +
  geom_segment(data = ga, aes(x = T1, xend = T4, y = factor(grp, rev(GR_COARSE)), yend = factor(grp, rev(GR_COARSE))), colour = "#b8c6cc", linewidth = 2.2) +
  geom_point(data = gl, aes(inz, factor(grp, rev(GR_COARSE)), colour = T), size = 7) +
  geom_text(data = ga, aes(x = max(c(T1, T4)) * 1.13, y = factor(grp, rev(GR_COARSE)), label = komma(ratio, 2)), size = 8, fontface = "bold",
            colour = ifelse(ga$ratio >= 1, LAND_HOCH, STADT_HOCH)) +
  annotate("text", x = max(ga[, c(T1, T4)]) * 1.13, y = 7.65, label = "Land ÷ Großstadt", size = 6.5, colour = MUTED) +
  scale_colour_manual(values = KT_COL[c("T1", "T4")]) + scale_y_discrete(labels = AGE_LAB) +
  scale_x_continuous(limits = c(min(gl$inz) * .9, max(gl$inz) * 1.2)) + coord_cartesian(clip = "off") +
  labs(x = "gemeldete Fälle je 100.000 und Woche (2020–2023)", y = NULL) +
  th(24) + theme(panel.grid.major.y = element_blank(), axis.text.y = element_text(size = 24, colour = INK), plot.margin = margin(30, 14, 10, 10))
save(p, "e6_gleichaltrige.png", 9.6, 6.2)

# ---- Modellteil --------------------------------------------------------------------------------------------------
kw <- merge(readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase %in% paste0("W", 1:8)], cv, by = "ags")
roh <- dcast(kw[T %in% c("T1", "T4"), .(inz = sum(cases) / sum(pop_rki)), by = .(phase, grp = as.character(grp), T)], phase + grp ~ T, value.var = "inz")
roh[, ratio := T4 / T1]
mc <- fread(file.path(DIR_TAB, "main_kt_coef.csv"))[term == "T4", .(phase = wave, grp, irr, lo, hi)]
mt <- fread(file.path(DIR_TAB, "main_tests.csv"))[test == "alle Typen", .(phase = wave, p_holm_LR)]
hm <- rbind(roh[, .(phase, grp, wert = ratio, sig = FALSE, panel = "beschreibend (nicht adjustiert)")],
            mc[, .(phase, grp, wert = irr, sig = lo > 1 | hi < 1, panel = "A1 (adjustiert)")])
hm[, panel := factor(panel, c("beschreibend (nicht adjustiert)", "A1 (adjustiert)"))]
K$w5 <- merge(roh[phase == "W5", .(grp, roh = ratio)], mc[phase == "W5", .(grp, a1 = irr, lo, hi)], by = "grp")[match(GR_COARSE, grp)]
K$holm <- mt

# M-Adjustierung W5
a5 <- K$w5
p <- ggplot(a5, aes(y = factor(grp, rev(GR_COARSE)))) +
  geom_vline(xintercept = 1, colour = MUTED, linewidth = .6) +
  geom_segment(aes(x = roh, xend = a1, yend = factor(grp, rev(GR_COARSE))), colour = "#9aa9b0", linewidth = 1.2,
               arrow = arrow(length = unit(.18, "in"), type = "closed")) +
  geom_point(aes(x = roh), shape = 21, size = 7, fill = BG, colour = "#7f9099", stroke = 1.6) +
  geom_point(aes(x = a1, fill = a1 >= 1), shape = 21, size = 7.5, colour = "white", stroke = .8) +
  geom_text(aes(x = a1, label = komma(a1, 2), colour = a1 >= 1), vjust = -1.25, size = 7, fontface = "bold") +
  scale_fill_manual(values = c(`TRUE` = LAND_HOCH, `FALSE` = STADT_HOCH)) +
  scale_colour_manual(values = c(`TRUE` = LAND_HOCH, `FALSE` = STADT_HOCH)) +
  scale_y_discrete(labels = AGE_LAB) + scale_x_continuous(labels = function(x) komma(x, 1)) +
  labs(x = "dünn besiedelt ÷ Großstadt, W5", y = NULL) +
  th(24) + theme(panel.grid.major.y = element_blank(), axis.text.y = element_text(size = 24, colour = INK))
save(p, "m_adjustierung_w5.png", 9.4, 6.4)

# M-Ergebnis: Heatmap beschreibend gegen A1 (T4 / Grossstadt)
fp <- function(p) ifelse(p < .001, "<0,001", ifelse(p < .01, formatC(p, format = "f", digits = 3, decimal.mark = ","), formatC(p, format = "fg", digits = 2, decimal.mark = ",")))
hm[, `:=`(phase = factor(phase, paste0("W", 1:8)), grp = factor(grp, rev(GR_COARSE)))]
lim <- max(abs(log(hm$wert)))
holm <- data.table(phase = factor(mt$phase, paste0("W", 1:8)), lab = fp(mt$p_holm_LR), sig = mt$p_holm_LR < .05,
                   panel = factor("A1 (adjustiert)", levels(hm$panel)))
p <- ggplot(hm, aes(phase, grp)) +
  geom_tile(aes(fill = log(wert)), colour = BG, linewidth = 1.6) +
  geom_text(aes(label = komma(wert, 2), fontface = ifelse(sig, "bold", "plain"), colour = abs(log(wert)) > .22), size = 6.4) +
  annotate("text", x = .45, y = 7.95, label = "Holm-p", hjust = 1, size = 5.6, colour = MUTED) +
  geom_label(data = holm, aes(phase, 7.95, label = lab, fill = NULL), inherit.aes = FALSE, size = 5, linewidth = 0,
             fill = ifelse(holm$sig, INK, "#e3eaed"), colour = ifelse(holm$sig, "white", MUTED), label.padding = unit(.18, "lines")) +
  facet_wrap(~panel) +
  scale_fill_gradient2(low = STADT_HOCH, mid = "#f4f6f7", high = LAND_HOCH, midpoint = 0, limits = c(-lim, lim)) +
  scale_colour_manual(values = c(`TRUE` = "white", `FALSE` = INK)) +
  scale_y_discrete(labels = AGE_LAB, expand = expansion(add = c(.5, 1.1))) + scale_x_discrete(position = "bottom") +
  labs(x = NULL, y = NULL) + coord_cartesian(clip = "off") +
  th(22) + theme(panel.grid = element_blank(), strip.text = element_text(size = 24, face = "bold", colour = INK, hjust = 0),
                 axis.text = element_text(size = 21, colour = INK), panel.spacing = unit(2.2, "lines"))
save(p, "m_heatmap.png", 13.2, 6.6)

# ---- Kennzahlen schreiben ------------------------------------------------------------------------------------------
out <- rbindlist(list(
  data.table(kennzahl = "Anteil der Fälle 2020–2023 in W1–W8", wert = K$anteil_w1_w8),
  alt[, .(kennzahl = paste("Inzidenz je Woche,", grp), wert = inz)],
  ktz[, .(kennzahl = paste("Inzidenz je Woche,", KT_LAB[T]), wert = inz)],
  anteil[, .(kennzahl = paste("Anteil 18–39,", KT_LAB[T]), wert = a1839)],
  anteil[, .(kennzahl = paste("Anteil 60+,", KT_LAB[T]), wert = a60)],
  ga[, .(kennzahl = paste("Land ÷ Großstadt,", grp), wert = ratio)],
  data.table(kennzahl = c("Land ÷ Großstadt roh", "Land ÷ Großstadt altersstandardisiert"), wert = c(K$roh_T4_T1, K$std_T4_T1)),
  K$w5[, .(kennzahl = paste("W5 Land ÷ Großstadt roh,", grp), wert = roh)],
  K$w5[, .(kennzahl = paste("W5 A1 IRR T4,", grp), wert = a1)],
  mt[, .(kennzahl = paste("Holm-p LR,", phase), wert = p_holm_LR)]))
fwrite(out, file.path(PPT, "tabellen", "kennzahlen.csv"))
print(out, nrows = 200)
