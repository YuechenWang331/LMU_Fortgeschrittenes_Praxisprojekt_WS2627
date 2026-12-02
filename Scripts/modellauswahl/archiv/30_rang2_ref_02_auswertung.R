# Rang 2 mit eigener Simulationsreferenz (01.12.2026), Schritt 2: Auswertung.
# Braucht: data_processed/modellauswahl/rang2ref/setup.rds, rang2ref/sim/sim_*.rds (30_rang2_ref_01_sim.R);
#          a1diag_boot_residkorrelation.csv, a1diag_boot_dispersion.csv (Task 01, A1-Referenz zum Vergleich)
# Ausgabe (results/modellauswahl/tables/, Praefix r2ref_): konvergenz, residkor, residkor_zusammenfassung, dispersion,
#   wald_kalibrierung; Abbildung fig41_rang2_residkor_referenz.png
# Ausfuehren mit UTF-8-Locale: LANG=de_DE.UTF-8 Rscript Scripts/modellauswahl/30_rang2_ref_02_auswertung.R

if (!isTRUE(l10n_info()[["UTF-8"]])) stop("Bitte mit UTF-8-Locale ausfuehren: LANG=de_DE.UTF-8 Rscript ...")
source("Scripts/modellauswahl/archiv/29_kalib_00_funs.R")
source("Scripts/modellauswahl/00_theme.R")
de2 <- function(x, d = 2) formatC(x, format = "f", digits = d, decimal.mark = ",")
rnd <- function(d) function(x) if (length(x)) round(x[1], d) else NA_real_
R2R_DIR <- file.path(DIR_CLEAN, "rang2ref")
TAB <- function(f) file.path(DIR_TAB, paste0("r2ref_", f))
SETUP <- readRDS(file.path(R2R_DIR, "setup.rds"))
sims <- unlist(lapply(list.files(file.path(R2R_DIR, "sim"), "^sim_.*\\.rds$", full.names = TRUE), readRDS), recursive = FALSE)
nz <- function(x, v = NA) if (is.null(x)) v else x

# ---- 1. Konvergenz und Startwerte -----------------------------------------------------------------------------------
kon <- rbindlist(lapply(sims, function(x) data.table(wave = x$wave, rep = x$rep, ok = isTRUE(x$ok), gewaehlt = nz(x$gewaehlt, NA_character_),
  ok_beob = nz(x$ok_beob, FALSE), ok_standard = nz(x$ok_standard, FALSE), d_ll = abs(nz(x$ll_beob) - nz(x$ll_standard)),
  theta_fix = nz(x$theta_fix, NA_character_), secs = nz(x$secs))))
konv <- kon[, .(B = .N, ok = sum(ok), beide_ok = sum(ok_beob & ok_standard), starts_uneinig = sum(d_ll > .1, na.rm = TRUE),
                gewaehlt_standard = sum(gewaehlt == "standard", na.rm = TRUE), randregel = sum(nzchar(theta_fix), na.rm = TRUE),
                median_s = round(median(secs, na.rm = TRUE), 1)), by = wave][order(wave)]
fwrite(konv, TAB("konvergenz.csv"))
cat("== Konvergenz ==\n"); print(konv)
ok_sims <- Filter(function(x) isTRUE(x$ok), sims)

# ---- 2. Residualkorrelationen: Rang 2 gegen eigene Referenz, A1 gegen eigene Referenz (Task 01) ---------------------
rc_sim <- rbindlist(lapply(ok_sims, function(x) data.table(wave = x$wave, pair = names(x$rcor), r = unname(x$rcor))))
rc_r2 <- merge(rc_sim[, .(B = .N, median = median(r), q025 = quantile(r, .025), q975 = quantile(r, .975)), by = .(wave, pair)],
               rbindlist(lapply(SETUP, function(s) data.table(wave = s$wave, pair = names(s$rcor), beob = unname(s$rcor)))),
               by = c("wave", "pair"))[, modell := "Rang 2"]
rc_a1 <- fread(file.path(DIR_TAB, "a1diag_boot_residkorrelation.csv"))[, .(wave, pair = paste(g1, g2, sep = "|"), B, median, q025, q975, beob)][, modell := "A1"]
rc <- rbind(rc_a1, rc_r2, use.names = TRUE)
rc[, lage := fifelse(beob > q975, "oberhalb", fifelse(beob < q025, "unterhalb", "innerhalb"))]
fwrite(rc[order(modell, wave, pair)], TAB("residkor.csv"))
rc_sum <- rc[, .(ausserhalb = sum(lage != "innerhalb"), oberhalb = sum(lage == "oberhalb"), unterhalb = sum(lage == "unterhalb"),
                 von = .N), by = modell]
# benachbarte Paare (Altersgruppen direkt nebeneinander)
adj <- paste(GR_COARSE[-length(GR_COARSE)], GR_COARSE[-1], sep = "|")
rc_sum <- merge(rc_sum, rc[pair %in% adj, .(benachbart_ausserhalb = sum(lage != "innerhalb"), benachbart_von = .N), by = modell], by = "modell")
fwrite(rc_sum, TAB("residkor_zusammenfassung.csv"))
cat("\n== Residualkorrelationen ausserhalb des 95-%-Bereichs der eigenen Referenz ==\n"); print(rc_sum)
key <- c("0-5|6-17", "60-69|70-79", "70-79|80+", "18-39|40-59")
print(dcast(rc[pair %in% key], pair + wave ~ modell, value.var = c("beob", "q025", "q975"), fun.aggregate = rnd(2))[order(pair, wave)])

# ---- 3. Pearson-Dispersion je Altersgruppe -----------------------------------------------------------------------------
pd_sim <- rbindlist(lapply(ok_sims, function(x) data.table(wave = x$wave, grp = names(x$pdisp), v = unname(x$pdisp))))
pd_r2 <- merge(pd_sim[, .(median = median(v), q025 = quantile(v, .025), q975 = quantile(v, .975)), by = .(wave, grp)],
               rbindlist(lapply(SETUP, function(s) data.table(wave = s$wave, grp = names(s$pdisp), beob = unname(s$pdisp)))),
               by = c("wave", "grp"))[, modell := "Rang 2"]
pd_a1 <- fread(file.path(DIR_TAB, "a1diag_boot_dispersion.csv"))[kennzahl == "disp_c", .(wave, grp, median, q025, q975, beob)][, modell := "A1"]
pd <- rbind(pd_a1, pd_r2, use.names = TRUE)
pd[, lage := fifelse(beob > q975, "oberhalb", fifelse(beob < q025, "unterhalb", "innerhalb"))]
fwrite(pd[order(modell, wave, match(grp, GR_COARSE))], TAB("dispersion.csv"))
cat("\n== Pearson-Dispersion ausserhalb des 95-%-Bereichs der eigenen Referenz (von 56) ==\n")
print(pd[, .(ausserhalb = sum(lage != "innerhalb"), oberhalb = sum(lage == "oberhalb"), unterhalb = sum(lage == "unterhalb")), by = modell])
print(dcast(pd, grp ~ modell, value.var = "lage", fun.aggregate = function(x) sum(x != "innerhalb"))[match(GR_COARSE, grp)])

# ---- 4. Kalibrierung des Rang-2-Wald-Tests (Kontraste gegen ihre wahren Werte) --------------------------------------
wz <- rbindlist(lapply(ok_sims, function(x) data.table(wave = x$wave, chi2 = x$wald_zentriert[["chi2"]], p = x$wald_zentriert[["p"]])))
wk <- rbind(wz[, .(n = .N, rej05 = mean(p < .05), rej01 = mean(p < .01), faktor = mean(chi2) / 18), by = wave],
            wz[, .(wave = "alle", n = .N, rej05 = mean(p < .05), rej01 = mean(p < .01), faktor = mean(chi2) / 18)])
fwrite(wk, TAB("wald_kalibrierung.csv"))
cat("\n== Rang 2: Wald-Test der Kreistyp-Kontraste gegen ihre wahren Werte (nominal 0,05) ==\n"); print(wk)

# ---- 5. Abbildung: beobachtete Residualkorrelation gegen die eigene Referenz, A1 und Rang 2 ---------------------------
MOD_COL <- c(A1 = "#0072B2", `Rang 2` = "#E69F00")
d41 <- rc[pair %in% key]
d41[, `:=`(pair_lab = factor(sub("|", " mit ", gsub("-", "–", pair), fixed = TRUE), sub("|", " mit ", gsub("-", "–", key), fixed = TRUE)),
           x = match(wave, WAVES) + ifelse(modell == "A1", -.17, .17))]
p41 <- ggplot(d41, aes(x)) +
  geom_hline(yintercept = 0, colour = "grey60", linewidth = .35) +
  geom_linerange(aes(ymin = q025, ymax = q975, colour = modell), linewidth = 2.4, alpha = .35) +
  geom_point(aes(y = beob, fill = modell, shape = lage == "innerhalb"), colour = "white", size = 2.5, stroke = .4) +
  facet_wrap(~ pair_lab, ncol = 2) +
  scale_x_continuous(breaks = seq_along(WAVES), labels = WAVES, minor_breaks = NULL) +
  scale_y_continuous(labels = function(x) de2(x, 1)) +
  scale_colour_manual(values = MOD_COL, name = NULL, labels = c(A1 = "A1 (ein Kreis-Faktor)", `Rang 2` = "Rang 2 (zwei Kreis-Faktoren)")) +
  scale_fill_manual(values = MOD_COL, name = NULL, labels = c(A1 = "A1 (ein Kreis-Faktor)", `Rang 2` = "Rang 2 (zwei Kreis-Faktoren)")) +
  scale_shape_manual(values = c(`TRUE` = 21, `FALSE` = 24), labels = c(`TRUE` = "im Referenzbereich", `FALSE` = "außerhalb"), name = NULL) +
  guides(colour = guide_legend(order = 1, override.aes = list(linewidth = 2.4, alpha = .35)),
         fill = guide_legend(order = 1, override.aes = list(shape = 21, colour = "white", size = 2.5)),
         shape = guide_legend(order = 2, override.aes = list(fill = "grey45", colour = "white", size = 2.5))) +
  labs(x = NULL, y = "Korrelation der Pearson-Residuen im selben Kreis",
       title = "Residualkorrelation zwischen Altersgruppen: beobachtet gegen eigene Simulationsreferenz",
       subtitle = "Balken: 95-%-Bereich aus Simulation und Neuanpassung des jeweiligen Modells; Punkt: beobachtet (Dreieck = außerhalb)",
       caption = sprintf("A1: 500 Replikationen je Welle (Task 01). Rang 2: %s Replikationen je Welle, zwei Startwerte je Neuanpassung.",
                         paste(unique(konv$ok), collapse = "/"))) +
  theme_proj(10)
save_fig(p41, "fig41_rang2_residkor_referenz.png", 11, 7)
cat("\nAbbildung fig41 gespeichert.\n")
