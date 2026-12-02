# Task 01, Schritt 5: Zusammenfassung des Bootstraps, Tabellen und Abbildungen fig30-fig34.
#
# Bootstrap-Kennzahlen je Welle x Altersgruppe (nur erfolgreiche Anpassungen; Sensitivitaet mit allen Anpassungen):
#   beobachteter Wert, Median, 2,5-/97,5-%-Quantil der Replikationen, empirische Tail-p-Werte
#   p_unten = (1 + #{T* <= T_beob}) / (B_ok + 1), p_oben = (1 + #{T* >= T_beob}) / (B_ok + 1),
#   p_zweiseitig = min(1, 2 * min(p_unten, p_oben)); Monte-Carlo-SE sqrt(p (1 - p) / B_ok);
#   95 %-Monte-Carlo-Intervall der Quantile ueber Ordnungsstatistiken (Binomialverteilung).
#   Holm ueber alle 56 Zellen (explorativ; die 56 Tests sind nicht unabhaengig).
# Braucht: 26_a1_diag_01 ... 04
# Ausgabe: results/modellauswahl/tables/a1diag_boot_dispersion.csv, a1diag_boot_kennzahlen.csv, a1diag_boot_fits.csv,
#          a1diag_boot_modellebene.csv, a1diag_boot_residkorrelation.csv, a1diag_boot_pilot_vergleich.csv,
#          a1diag_simres_ausreisser.csv;
#          results/modellauswahl/figures/fig30_a1_bootstrap_dispersion_40_59.png, fig31_a1_bootstrap_dispersion_alle.png,
#          fig32_a1_simres_qq.png, fig33_a1_simres_vorhersage_alter.png, fig34_a1_kreisfaktor_einfluss.png

source("Scripts/modellauswahl/archiv/26_a1_diag_00_funs.R")
source("Scripts/modellauswahl/00_theme.R")
if (.Platform$OS.type != "windows" && !l10n_info()$`UTF-8`) Sys.setlocale("LC_ALL", "en_US.UTF-8")
de <- function(x, d = 2) formatC(x, format = "f", digits = d, decimal.mark = ",")
de_p <- function(p) ifelse(p < 0.001, "< 0,001", formatC(p, format = "f", digits = 3, decimal.mark = ","))
GRP_LAB <- setNames(lab_grp(GR_COARSE), GR_COARSE)

FITS <- readRDS(file.path(A1D_DIR, "a1_fits.rds"))
OBS <- lapply(setNames(WAVES, WAVES), function(w) pearson_disp_stats(FITS[[w]]))       # beobachtete Kennzahlen (wie in 01)
obs <- rbindlist(lapply(WAVES, function(w) OBS[[w]]$grp[, wave := w]))[, grp := factor(grp, GR_COARSE)]
obs_all <- rbindlist(lapply(WAVES, function(w) OBS[[w]]$all[, wave := w]))
obs_rc <- rbindlist(lapply(WAVES, function(w) OBS[[w]]$rcor[, wave := w]))

# ---- Bootstrap einlesen ----------------------------------------------------------------------
BOOT_DIR <- file.path(A1D_DIR, "boot")
bl <- unlist(lapply(WAVES, function(w) { f <- file.path(BOOT_DIR, paste0("boot_", w, ".rds")); if (file.exists(f)) readRDS(f) }),
             recursive = FALSE)
fits <- rbindlist(lapply(bl, function(z) data.table(
  wave = z$wave, rep = z$rep, ok = isTRUE(z$ok), status = z$status, has_stats = !is.null(z$grp),
  theta_fix = if (is.null(z$theta_fix)) NA_character_ else z$theta_fix,
  free_conv = if (is.null(z$free_conv)) NA_integer_ else z$free_conv,
  free_pdHess = if (is.null(z$free_pdHess)) NA else z$free_pdHess,
  max_grad = if (is.null(z$max_grad)) NA_real_ else z$max_grad, secs = if (is.null(z$secs)) NA_real_ else z$secs)))
bg <- rbindlist(lapply(Filter(function(z) !is.null(z$grp), bl), function(z) z$grp[, `:=`(wave = z$wave, rep = z$rep, ok = isTRUE(z$ok))]))
ba <- rbindlist(lapply(Filter(function(z) !is.null(z$all), bl), function(z) z$all[, `:=`(wave = z$wave, rep = z$rep, ok = isTRUE(z$ok))]))
bg[, grp := factor(grp, GR_COARSE)]
fwrite(fits, A1D_TAB("boot_fits.csv"))
cat("Bootstrap-Replikationen je Welle:\n")
print(fits[, .(gesamt = .N, erfolgreich = sum(ok), fehlgeschlagen = sum(!ok), mit_kennzahlen = sum(has_stats),
               theta_fix_4059 = sum(grepl("40-59", theta_fix)), theta_fix_andere = sum(grepl("[^,]", gsub("40-59", "", theta_fix)) & !is.na(theta_fix)),
               sek_median = round(median(secs, na.rm = TRUE))), by = wave])

# ---- Zusammenfassung je Kennzahl ---------------------------------------------------------------
q_ci <- function(v, q) {             # 95 %-MC-Intervall des q-Quantils ueber Ordnungsstatistiken
  v <- sort(v); n <- length(v); k <- qbinom(c(.025, .975), n, q); c(v[max(1, k[1])], v[min(n, k[2] + 1)])
}
summ_stat <- function(var, obs_dt, only_ok = TRUE) {
  b <- if (only_ok) bg[ok == TRUE] else bg
  o <- obs_dt[, .(wave, grp, beob = get(var))]
  s <- b[, {
    v <- get(var); n <- length(v); ob <- o[wave == .BY$wave & grp == .BY$grp, beob]
    pu <- (1 + sum(v <= ob)) / (n + 1); po <- (1 + sum(v >= ob)) / (n + 1)
    ci_lo <- q_ci(v, .025); ci_hi <- q_ci(v, .975)
    list(beob = ob, B = n, median = median(v), q025 = unname(quantile(v, .025)), q25 = unname(quantile(v, .25)),
         q75 = unname(quantile(v, .75)), q975 = unname(quantile(v, .975)),
         q025_mc_lo = ci_lo[1], q025_mc_hi = ci_lo[2], q975_mc_lo = ci_hi[1], q975_mc_hi = ci_hi[2],
         p_unten = pu, p_oben = po, p_zweiseitig = min(1, 2 * min(pu, po)),
         mc_se_p_unten = sqrt(pu * (1 - pu) / n), mc_se_p_oben = sqrt(po * (1 - po) / n),
         rang_anteil = mean(v < ob))
  }, by = .(wave, grp)]
  s[, `:=`(kennzahl = var, nur_erfolgreiche = only_ok)]
  s[, p_holm_56 := p.adjust(p_zweiseitig, "holm")]
  s[, lage := fifelse(beob < q025, "unterhalb", fifelse(beob > q975, "oberhalb", "innerhalb"))]
  s[]
}
VARS <- c("disp_c", "disp_c_df", "disp_c_trim", "med_r2", "top4_share", "disp_m", "disp_lgo", "info_share", "h_mean",
          "cor_u_rc", "theta", "lam")
summ <- rbindlist(lapply(VARS, summ_stat, obs_dt = obs))
summ_all <- summ_stat("disp_c", obs, only_ok = FALSE)
setorder(summ, kennzahl, grp, wave)
fwrite(summ[kennzahl == "disp_c"], A1D_TAB("boot_dispersion.csv"))
fwrite(rbind(summ, summ_all), A1D_TAB("boot_kennzahlen.csv"))
d4 <- summ[kennzahl == "disp_c" & grp == "40-59"]
cat("\n== Pearson-Dispersion 40-59: beobachtet vs. Bootstrap ==\n")
print(d4[, .(wave, B, beob = round(beob, 3), median = round(median, 3), q025 = round(q025, 3), q975 = round(q975, 3),
             p_unten = signif(p_unten, 2), p_oben = signif(p_oben, 2), lage)])
cat("\n== Lage aller 56 Zellen (disp_c) ==\n"); print(summ[kennzahl == "disp_c", .N, by = lage])
print(dcast(summ[kennzahl == "disp_c"], grp ~ wave, value.var = "p_zweiseitig", fun.aggregate = function(v) signif(v, 2)))
cat("\nmit allen Anpassungen (inkl. fehlgeschlagener, soweit Kennzahlen vorhanden): max |Delta Median| =",
    signif(max(abs(summ_all$median - summ[kennzahl == "disp_c"][match(paste(summ_all$wave, summ_all$grp), paste(wave, grp)), median])), 2), "\n")
cat("\nZellen ausserhalb des 95-%-Referenzbereichs je Kennzahl (von 56):\n")
print(dcast(summ[, .N, by = .(kennzahl, lage)], kennzahl ~ lage, value.var = "N", fill = 0))

# Modellebene (alle 2800 Zeilen einer Welle)
summ_mod <- rbindlist(lapply(c("disp_c_all", "disp_m_all", "disp_lgo_all"), function(v) {
  ba[ok == TRUE, {
    x <- get(v); ob <- obs_all[wave == .BY$wave, get(v)]; n <- length(x)
    pu <- (1 + sum(x <= ob)) / (n + 1); po <- (1 + sum(x >= ob)) / (n + 1)
    list(kennzahl = v, beob = ob, B = n, median = median(x), q025 = unname(quantile(x, .025)), q975 = unname(quantile(x, .975)),
         p_unten = pu, p_oben = po, p_zweiseitig = min(1, 2 * min(pu, po)))
  }, by = wave]
}))
fwrite(summ_mod, A1D_TAB("boot_modellebene.csv"))
cat("\n== Modellebene ==\n"); print(summ_mod[, lapply(.SD, function(v) if (is.numeric(v)) signif(v, 3) else v)])

# Residualkorrelationen zwischen Altersgruppen desselben Kreises (bedingte Pearson-Residuen): beobachtet vs. Bootstrap
br <- rbindlist(lapply(Filter(function(z) isTRUE(z$ok) && !is.null(z$rcor), bl), function(z) z$rcor[, `:=`(wave = z$wave, rep = z$rep)]))
summ_rc <- merge(obs_rc[, .(wave, g1, g2, beob = cor)],
                 br[, .(B = .N, median = median(cor), q025 = quantile(cor, .025), q975 = quantile(cor, .975)), by = .(wave, g1, g2)],
                 by = c("wave", "g1", "g2"))
summ_rc[, lage := fifelse(beob < q025, "unterhalb", fifelse(beob > q975, "oberhalb", "innerhalb"))]
fwrite(summ_rc, A1D_TAB("boot_residkorrelation.csv"))
cat("\n== Residualkorrelationen: Lage (von", nrow(summ_rc), ") ==\n"); print(summ_rc[, .N, by = lage])
print(summ_rc[(g1 == "0-5" & g2 == "6-17") | (g1 == "70-79" & g2 == "80+") | g1 == "40-59" | g2 == "40-59"][
  , .(wave, g1, g2, beob = round(beob, 2), median = round(median, 2), q025 = round(q025, 2), q975 = round(q975, 2), lage)][order(g1, g2, wave)])

# Reproduzierbarkeit: Pilotlauf (archiviert) gegen die gleichen Replikationen des Hauptlaufs
pil_dir <- file.path(A1D_DIR, "boot_pilot")
if (dir.exists(pil_dir)) {
  pl <- unlist(lapply(list.files(pil_dir, full.names = TRUE), readRDS), recursive = FALSE)
  pg <- rbindlist(lapply(Filter(function(z) !is.null(z$grp), pl), function(z) z$grp[, .(grp, disp_c_pilot = disp_c, wave = z$wave, rep = z$rep)]))
  cmp <- merge(pg, bg[, .(grp, disp_c, wave, rep)], by = c("wave", "rep", "grp"))
  cat(sprintf("\nPilot vs. Hauptlauf (gleiche Seeds): %d Vergleiche, max |Delta disp_c| = %.2e\n", nrow(cmp),
              if (nrow(cmp)) max(abs(cmp$disp_c - cmp$disp_c_pilot)) else NA))
  fwrite(data.table(vergleiche = nrow(cmp), max_abs_diff = if (nrow(cmp)) max(abs(cmp$disp_c - cmp$disp_c_pilot)) else NA_real_),
         A1D_TAB("boot_pilot_vergleich.csv"))
}

# ---- Abbildung 1 (fig30): Bootstrap-Referenz 40-59 -----------------------------------------
B_txt <- if (min(d4$B) == max(d4$B)) d4$B[1] else paste(range(d4$B), collapse = "–")
fix_w <- names(Filter(function(x) grepl("40-59", x$theta_fix), FITS))   # Wellen mit theta(40-59) = 1e4 (Randregel)
d4[, wave_lab := factor(fifelse(wave %in% fix_w, paste0(wave, "*"), wave), fifelse(WAVES %in% fix_w, paste0(WAVES, "*"), WAVES))]
p30 <- ggplot(d4, aes(x = wave_lab)) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "#C0782F", linewidth = .6) +
  geom_linerange(aes(ymin = q025, ymax = q975), colour = "#5B7DB1", linewidth = .7) +
  geom_crossbar(aes(y = median, ymin = q25, ymax = q75), fill = "#DCE6F3", colour = "#5B7DB1", width = .45, linewidth = .45) +
  geom_point(aes(y = beob), colour = "#C8453A", size = 3.6) +
  geom_text(aes(y = pmin(q025, beob) - .05, label = paste0("p↓ = ", de(p_unten, 2))), size = 3.1, colour = "grey30", vjust = 1) +
  scale_y_continuous(limits = c(0, 1.25), breaks = seq(0, 1.25, .25), labels = function(x) de(x, 2), expand = expansion(c(0, .02))) +
  labs(title = "Pearson-Dispersion 40–59 Jahre: beobachtet vs. simuliert unter A1",
       subtitle = paste0("Parametrischer Bootstrap mit Neuanpassung von A1 (", B_txt, " erfolgreiche Replikationen je Welle)\n",
                         "Box: 25–75 % und Median, Linie: 2,5–97,5 % der simulierten Werte; roter Punkt: beobachtet"),
       x = NULL, y = "Pearson-Dispersion (bedingt auf u_k)",
       caption = paste0("Pearson-Dispersion wie in 22_main_model_tmb.R: Mittel der quadrierten bedingten Pearson-Residuen der 400 Kreise (ohne Abzug von Freiheitsgraden).\n",
                        "p↓: empirischer unterer Tail-p-Wert (1 + #{simuliert ≤ beobachtet}) / (B + 1), explorativ, nicht für multiples Testen korrigiert. ",
                        "Gestrichelt: Referenzwert 1.\n",
                        "* θ(40–59) im angepassten A1 auf 10⁴ festgehalten (Randregel); in den Replikationen gilt dieselbe Regel.")) +
  theme_proj(11)
save_fig(p30, "fig30_a1_bootstrap_dispersion_40_59.png", 9.5, 6)

# ---- Abbildung 2 (fig31): alle Altersgruppen --------------------------------------------------
dd <- summ[kennzahl == "disp_c"][, grp_lab := factor(GRP_LAB[as.character(grp)], GRP_LAB)]
dd[, lage_lab := factor(fifelse(lage == "innerhalb", "innerhalb des 95-%-Referenzintervalls", "außerhalb des 95-%-Referenzintervalls"),
                        c("innerhalb des 95-%-Referenzintervalls", "außerhalb des 95-%-Referenzintervalls"))]
p31 <- ggplot(dd, aes(x = wave)) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "#C0782F", linewidth = .5) +
  geom_linerange(aes(ymin = q025, ymax = q975), colour = "#5B7DB1", linewidth = .6) +
  geom_crossbar(aes(y = median, ymin = q25, ymax = q75), fill = "#DCE6F3", colour = "#5B7DB1", width = .5, linewidth = .35) +
  geom_point(aes(y = beob, colour = lage_lab, shape = lage_lab), size = 2.4) +
  scale_colour_manual(values = c("#1F1F1F", "#C8453A"), drop = FALSE, name = "Beobachtet") +
  scale_shape_manual(values = c(16, 17), drop = FALSE, name = "Beobachtet") +
  facet_wrap(~ grp_lab, nrow = 2) +
  scale_y_continuous(labels = function(x) de(x, 1)) +
  labs(title = "Pearson-Dispersion je Altersgruppe und Welle: beobachtet vs. Bootstrap-Referenz unter A1",
       subtitle = "Box: 25–75 % und Median, Linie: 2,5–97,5 % der simulierten Pearson-Dispersion nach Neuanpassung von A1",
       x = NULL, y = "Pearson-Dispersion (bedingt auf u_k)",
       caption = "56 explorative Vergleiche, nicht für multiples Testen korrigiert (Holm über 56 Zellen in a1diag_boot_dispersion.csv).") +
  theme_proj(10) + theme(axis.text.x = element_text(size = 7.5))
save_fig(p31, "fig31_a1_bootstrap_dispersion_alle.png", 13, 7.5)

# ---- Abbildung 3 (fig32, fig33): simulationsbasierte Residuen ---------------------------------
SEL <- c("W1", "W4", "W5", "W6", "W8")
res <- readRDS(file.path(A1D_DIR, "simres_residuals.rds"))[wave %in% SEL]
res[, `:=`(variante = factor(variante, c("unbedingt", "bedingt"),
                             c("unbedingt (u_k neu simuliert)", "bedingt (u_k fest)")),
           grp_lab = factor(GRP_LAB[as.character(grp)], GRP_LAB), wave = factor(wave, SEL))]
GRP_COL <- setNames(c("#9DB4CF", "#7FA7D9", "#4E79A7", "#C8453A", "#A0CBE8", "#59A14F", "#8CD17D"), GRP_LAB)
qq <- res[order(res)][, .(theo = (seq_len(.N) - .5) / .N, emp = res), by = .(wave, variante, grp_lab)]
p32 <- ggplot(qq, aes(theo, emp, colour = grp_lab)) +
  geom_abline(slope = 1, intercept = 0, colour = "grey55", linewidth = .4) +
  geom_line(linewidth = .55) +
  facet_grid(variante ~ wave) +
  scale_colour_manual(values = GRP_COL, name = "Altersgruppe") +
  scale_x_continuous(breaks = c(0, .5, 1), labels = function(x) de(x, 1)) +
  scale_y_continuous(breaks = c(0, .5, 1), labels = function(x) de(x, 1)) +
  coord_equal() +
  labs(title = "Simulationsbasierte Residuen von A1: Q-Q-Plot gegen die Gleichverteilung",
       subtitle = "DHARMa-Algorithmus (randomisierter PIT), 1.000 Simulationen je Welle aus dem angepassten A1 ohne Neuanpassung; je Altersgruppe 400 Kreise",
       x = "erwartetes Quantil U(0, 1)", y = "skaliertes Residuum",
       caption = paste0("Unbedingt: Kreis-Faktor u_k je Simulation neu gezogen (prüft das ganze Modell). Bedingt: u_k auf dem geschätzten Modus fest\n",
                        "(prüft nur die NB2-Streuung; Residuen von Gruppen mit großem Einfluss auf u_k sind dabei systematisch zu klein).\n",
                        "Flacher Verlauf in der Mitte = Residuen zu nahe bei 0,5 = Unterdispersion.")) +
  theme_proj(10) + guides(colour = guide_legend(nrow = 1))
save_fig(p32, "fig32_a1_simres_qq.png", 14, 7.6)

bins <- res[, .(x = (frank(if (variante[1] == "bedingt (u_k fest)") pred_c else pred_f) - .5) / .N, res, grp_lab),
            by = .(wave, variante)]
bins[, bin := pmin(9, floor(x * 10))]
bq <- bins[, .(x = mean(x), q25 = quantile(res, .25), q50 = median(res), q75 = quantile(res, .75)), by = .(wave, variante, bin)]
bq <- melt(bq, id.vars = c("wave", "variante", "bin", "x"), variable.name = "q")
p33a <- ggplot(bins, aes(x, res)) +
  geom_point(size = .25, alpha = .25, colour = "grey45") +
  geom_hline(yintercept = c(.25, .5, .75), colour = "#C0782F", linetype = "dashed", linewidth = .35) +
  geom_line(data = bq, aes(x, value, group = q), colour = "#C8453A", linewidth = .7) +
  facet_grid(wave ~ variante) +
  scale_x_continuous(breaks = c(0, .5, 1), labels = function(x) de(x, 1)) +
  scale_y_continuous(breaks = c(0, .5, 1), labels = function(x) de(x, 1)) +
  labs(x = "Rang der Vorhersage (0 = kleinster, 1 = größter erwarteter Wert)", y = "skaliertes Residuum",
       title = "a) Residuen gegen Vorhersage") + theme_proj(9)
p33b <- ggplot(res, aes(grp_lab, res, fill = grp_lab == lab_grp("40-59"))) +
  geom_hline(yintercept = c(.25, .5, .75), colour = "#C0782F", linetype = "dashed", linewidth = .35) +
  geom_boxplot(outlier.size = .3, width = .65, linewidth = .3) +
  facet_grid(wave ~ variante) +
  scale_fill_manual(values = c("#DCE6F3", "#F2C4BF"), guide = "none") +
  scale_y_continuous(breaks = c(0, .5, 1), labels = function(x) de(x, 1)) +
  labs(x = NULL, y = "skaliertes Residuum", title = "b) Residuen je Altersgruppe") +
  theme_proj(9) + theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 7))
if (requireNamespace("patchwork", quietly = TRUE)) {
  p33 <- patchwork::wrap_plots(p33a, p33b, nrow = 1) +
    patchwork::plot_annotation(
      title = "Simulationsbasierte Residuen von A1: gegen die Vorhersage und je Altersgruppe",
      subtitle = "1.000 Simulationen je Welle; rote Linien: 25-, 50-, 75-%-Quantil der Residuen in Zehntelklassen der Vorhersage; Sollwerte gestrichelt",
      caption = "Vorhersage: unbedingt = feste Effekte + Offset (u_k = 0), bedingt = mit geschätztem u_k. Bei richtigem Modell liegen die Residuen gleichverteilt zwischen 0 und 1.",
      theme = theme_proj(10))
  save_fig(p33, "fig33_a1_simres_vorhersage_alter.png", 15, 12)
}
# auffaellige Beobachtungen (skaliertes Residuum 0 oder 1 = ausserhalb aller Simulationen), alle Wellen
ra <- readRDS(file.path(A1D_DIR, "simres_residuals.rds"))[res == 0 | res == 1]
kk <- readRDS(file.path(DIR_CLEAN, "kreis_key.rds"))
nm <- intersect(c("name_rki", "name", "kreis_name"), names(kk))[1]
if (!is.na(nm)) ra <- merge(ra, kk[, c("ags", nm), with = FALSE], by = "ags", all.x = TRUE)
fwrite(ra[order(wave, variante, ags)], A1D_TAB("simres_ausreisser.csv"))
cat("\n== Auffaellige Beobachtungen (skaliertes Residuum 0 oder 1): Zeilen und verschiedene Kreise ==\n")
print(dcast(ra[, .(zeilen = .N, kreise = uniqueN(ags)), by = .(wave, variante)], wave ~ variante, value.var = c("zeilen", "kreise")))

# ---- Abbildung 4 (fig34): Einfluss der Altersgruppen auf den Kreis-Faktor --------------------
loao <- fread(A1D_TAB("kreisfaktor_loao.csv"))[, drop := factor(drop, GR_COARSE)]
ish <- merge(obs[, .(wave, grp, info_share, beob = disp_c, exp_disp_c)],
             summ[kennzahl == "disp_c", .(wave, grp, median, q025, q975)], by = c("wave", "grp"))
ish[, grp_lab := factor(GRP_LAB[as.character(grp)], GRP_LAB)]
fa <- fread(A1D_TAB("info_verteilung.csv"))[grp %in% c("40-59", "18-39")][, grp_lab := factor(GRP_LAB[grp], GRP_LAB)]
p34a <- ggplot(ish, aes(wave, info_share, colour = grp_lab, group = grp_lab)) +
  geom_line(data = fa, aes(wave, fall_anteil), linetype = "dashed", linewidth = .5) +
  geom_text(data = fa[wave == "W8"], aes(wave, fall_anteil, label = paste("Fallanteil", grp_lab)),
            hjust = 1, vjust = -0.6, size = 2.6, show.legend = FALSE) +
  geom_line(linewidth = .7) + geom_point(size = 1.8) +
  scale_colour_manual(values = GRP_COL, breaks = GRP_LAB, name = "Altersgruppe") +
  guides(colour = guide_legend(nrow = 1)) +
  scale_y_continuous(labels = function(x) paste0(de(100 * x, 0), " %"), limits = c(0, NA)) +
  labs(title = "a) Informationsanteil am Kreis-Faktor u_k", x = NULL,
       y = "Informationsanteil (Mittel über Kreise)") + theme_proj(9)
p34b <- ggplot(ish, aes(median, beob, colour = grp_lab)) +
  geom_abline(slope = 1, intercept = 0, colour = "grey55", linewidth = .4) +
  geom_linerange(aes(xmin = q025, xmax = q975), linewidth = .35, alpha = .6) +
  geom_point(size = 1.8) +
  scale_colour_manual(values = GRP_COL, guide = "none") +
  scale_x_continuous(labels = function(x) de(x, 1)) + scale_y_continuous(labels = function(x) de(x, 1)) +
  labs(title = "b) Beobachtet vs. Bootstrap-Median", x = "Bootstrap-Median der Pearson-Dispersion (Linie: 2,5–97,5 %)",
       y = "beobachtete Pearson-Dispersion") + theme_proj(9)
loao[, grp_lab := factor(GRP_LAB[as.character(drop)], GRP_LAB)]
p34c <- ggplot(loao, aes(wave, rmsd_u, colour = grp_lab, group = grp_lab)) +
  geom_line(linewidth = .7) + geom_point(size = 1.8) +
  scale_colour_manual(values = GRP_COL, guide = "none") +
  scale_y_continuous(labels = function(x) de(x, 2), limits = c(0, NA)) +
  labs(title = "c) Änderung von u_k ohne die Gruppe", x = NULL,
       y = "mittlere Änderung von u_k (RMSD, in SD von u)") + theme_proj(9)
if (requireNamespace("patchwork", quietly = TRUE)) {
  p34 <- patchwork::wrap_plots(p34a, p34b, p34c, nrow = 1, guides = "collect") +
    patchwork::plot_annotation(
      title = "Einfluss der Altersgruppen auf den gemeinsamen Kreis-Faktor von A1",
      subtitle = paste0("a) Laplace-Näherung: λ²·w der Altersgruppe relativ zur Summe über alle Gruppen (Mittel über Kreise); gestrichelt: Anteil an allen Fällen der Welle;\n",
                        "b) beobachtete Pearson-Dispersion gegen den Bootstrap-Median, alle 56 Zellen Welle × Altersgruppe;\n",
                        "c) A1 ohne jeweils eine Altersgruppe neu angepasst (leave-one-age-group-out), Änderung des geschätzten Kreis-Faktors"),
      caption = "Explorativ. w = μθ/(θ+μ) (Fisher-Information je Zeile, NB2 mit Log-Link) bei den angepassten Werten. Ohne eine Gruppe ändern sich auch Ladungen und θ der übrigen Gruppen.",
      theme = theme_proj(10)) & theme(legend.position = "bottom")
  save_fig(p34, "fig34_a1_kreisfaktor_einfluss.png", 15, 6)
}
cat("Abbildungen fig30-fig34 gespeichert\n")
