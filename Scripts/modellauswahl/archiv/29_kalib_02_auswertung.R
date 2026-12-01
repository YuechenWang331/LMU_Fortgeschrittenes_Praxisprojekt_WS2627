# Kalibrierung des Haupttests von A1 (01.12.2026), Schritt 2: Auswertung, Tabellen, Abbildungen.
# Braucht: data_processed/modellauswahl/kalib/setup.rds und kalib/sim/sim_*.rds aus 29_kalib_01_sim.R
# Ausgabe (results/modellauswahl/tables/, Praefix a1kal_):
#   beobachtet    Wald-Test auf den echten Daten: A1 und Rang 2, modellbasiert und cluster-robust
#   konvergenz    Replikationen je Wahrheit und Welle
#   fehler1       Ablehnungsrate unter H0 (Fehler 1. Art) je Wahrheit, Test und Welle; gepoolt; Holm-FWER
#   se            empirische SD der Kreistyp-Koeffizienten von A1 gegen ihren mittleren modellbasierten SE
#   p_kalibriert  beobachtete p-Werte von A1: bisher, robust, simulationskalibriert (2 Verfahren); Holm
#   p_empfindlichkeit  skalierte Kalibrierung fuer beide Statistiken unter beiden Wahrheiten, je Welle und gepoolt
#   p_spannweite  Spannweite der Holm-p ueber die 9 kalibrierten Varianten je Welle
#   eigenwerte    Eigenwerte von V_modell^-1 S_sim der 18 Kontraste (Erklaerung der schwereren Raender)
#   residkor      Residualkorrelationen von A1 auf den echten Daten gegen die Referenz unter beiden Wahrheiten
# Abbildungen: fig39_a1_kalib_fehler1.png, fig40_a1_kalib_p_beobachtet.png
# Ausfuehren mit UTF-8-Locale: LANG=de_DE.UTF-8 Rscript Scripts/modellauswahl/29_kalib_02_auswertung.R

if (!isTRUE(l10n_info()[["UTF-8"]])) stop("Bitte mit UTF-8-Locale ausfuehren: LANG=de_DE.UTF-8 Rscript ...")
source("Scripts/modellauswahl/archiv/29_kalib_00_funs.R")
source("Scripts/modellauswahl/00_theme.R")
de2 <- function(x, d = 2) formatC(x, format = "f", digits = d, decimal.mark = ",")
rnd <- function(d) function(x) if (length(x)) round(x[1], d) else NA_real_      # fuer dcast (leere Zellen)
TRUTH_LAB <- c(A1H0 = "Wahrheit A1 (A1 richtig spezifiziert)", R2H0 = "Wahrheit Rang 2 (A1 fehlspezifiziert)")
TEST_LAB <- c(modell = "modellbasiert (bisher)", robust = "cluster-robust (Sandwich, Kreis)")

SETUP <- readRDS(file.path(KAL_DIR, "setup.rds"))
fs <- list.files(file.path(KAL_DIR, "sim"), "^sim_.*\\.rds$", full.names = TRUE)
sims <- unlist(lapply(fs, readRDS), recursive = FALSE)
nz <- function(x, v = NA) if (is.null(x)) v else x

# ---- 0. Beobachtete Daten ----------------------------------------------------------------------------------------
obs <- rbindlist(lapply(SETUP, function(s) data.table(
  wave = s$wave,
  chi2_A1 = s$a1$wald[["chi2"]], p_A1 = s$a1$wald[["p"]], chi2_A1_rob = s$a1$wald_rob[["chi2"]], p_A1_rob = s$a1$wald_rob[["p"]],
  chi2_R2 = s$r2$wald[["chi2"]], p_R2 = s$r2$wald[["p"]], chi2_R2_rob = s$r2$wald_rob[["chi2"]], p_R2_rob = s$r2$wald_rob[["p"]],
  se_ratio_rob_A1 = median(sqrt(diag(s$a1$V_rob) / diag(s$a1$V))),
  r2_start = s$r2$start, theta_fix_A1 = s$a1$theta_fix, theta_fix_R2 = s$r2$theta_fix,
  warn_rob = length(s$a1$warn_rob) + length(s$r2$warn_rob))))
obs[, `:=`(holm_A1 = p.adjust(p_A1, "holm"), holm_A1_rob = p.adjust(p_A1_rob, "holm"),
           holm_R2 = p.adjust(p_R2, "holm"), holm_R2_rob = p.adjust(p_R2_rob, "holm"))]
fwrite(obs, KAL_TAB("beobachtet.csv"))
cat("== Beobachtete Daten: Wald-Test Kreistyp x Alter (df 18) ==\n")
print(obs[, .(wave, p_A1 = signif(p_A1, 2), p_A1_rob = signif(p_A1_rob, 2), holm_A1 = signif(holm_A1, 2),
              holm_A1_rob = signif(holm_A1_rob, 2), p_R2 = signif(p_R2, 2), p_R2_rob = signif(p_R2_rob, 2),
              se_rob_A1 = round(se_ratio_rob_A1, 3))])

# ---- 1. Konvergenz -----------------------------------------------------------------------------------------------
kon <- rbindlist(lapply(sims, function(x) data.table(
  truth = x$truth, wave = x$wave, rep = x$rep, ok = isTRUE(x$ok), status = nz(x$status, ""),
  theta_fix = nz(x$theta_fix, NA_character_), rob_ok = !is.na(nz(x$p_rob)), warn = length(x$warn_rob) > 0,
  secs = nz(x$secs))))
konv <- kon[, .(B = .N, ok = sum(ok), fehlgeschlagen = sum(!ok), robust_ok = sum(rob_ok), robust_warnung = sum(warn),
                randregel = sum(nzchar(theta_fix), na.rm = TRUE), median_s = round(median(secs, na.rm = TRUE), 1)),
            by = .(truth, wave)][order(truth, wave)]
fwrite(konv, KAL_TAB("konvergenz.csv"))
cat("\n== Konvergenz ==\n"); print(konv)
if (any(!kon$ok)) print(kon[!(ok), .N, by = .(truth, wave, status)])

# ---- 2. Fehler 1. Art --------------------------------------------------------------------------------------------
ok_sims <- Filter(function(x) isTRUE(x$ok), sims)
rep_dt <- rbindlist(lapply(ok_sims, function(x) data.table(truth = x$truth, wave = x$wave, rep = x$rep,
                                                          chi2 = x$chi2, p = x$p, chi2_rob = nz(x$chi2_rob), p_rob = nz(x$p_rob))))
long <- rbind(rep_dt[, .(truth, wave, rep, test = "modell", chi2, p)],
              rep_dt[, .(truth, wave, rep, test = "robust", chi2 = chi2_rob, p = p_rob)])[!is.na(p)]
wilson <- function(k, n, z = 1.96) {
  p <- k / n; m <- (p + z^2 / (2 * n)) / (1 + z^2 / n); h <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / (1 + z^2 / n)
  list(m - h, m + h)
}
f1_fun <- function(p, chi2) {
  n <- length(p); k <- sum(p < .05); ci <- wilson(k, n)
  list(n = n, rej05 = k / n, lo05 = ci[[1]], hi05 = ci[[2]], rej01 = mean(p < .01), rej10 = mean(p < .10),
       mittel_chi2 = mean(chi2), faktor = mean(chi2) / 18, var_chi2 = var(chi2),
       ks_p = suppressWarnings(ks.test(p, "punif")$p.value))
}
f1 <- rbind(long[, f1_fun(p, chi2), by = .(truth, test, wave)],
            long[, f1_fun(p, chi2), by = .(truth, test)][, wave := "alle"], use.names = TRUE)
# Familienweiser Fehler mit Holm ueber 8 Wellen: Replikation r aller 8 Wellen als eine "Studie" (unabhaengige Datensaetze)
fwer <- long[, .(nw = uniqueN(wave), any_holm = any(p.adjust(p, "holm") < .05)), by = .(truth, test, rep)][
  nw == length(WAVES), .(n_studien = .N, fwer_holm = mean(any_holm)), by = .(truth, test)]
f1 <- merge(f1, fwer, by = c("truth", "test"), all.x = TRUE)
f1[wave != "alle", c("n_studien", "fwer_holm") := NA]
setorder(f1, truth, test, wave)
fwrite(f1, KAL_TAB("fehler1.csv"))
cat("\n== Fehler 1. Art unter H0 (Nominal 0,05) ==\n")
print(dcast(f1, wave ~ truth + test, value.var = "rej05", fun.aggregate = rnd(3)))
print(f1[wave == "alle", .(truth, test, n, rej05 = round(rej05, 3), lo05 = round(lo05, 3), hi05 = round(hi05, 3),
                           rej01 = round(rej01, 3), faktor = round(faktor, 2), ks_p = signif(ks_p, 2), fwer_holm)])

# ---- 3. Standardfehler -------------------------------------------------------------------------------------------
b_dt <- rbindlist(lapply(ok_sims, function(x) data.table(truth = x$truth, wave = x$wave, rep = x$rep,
                                                        coef = KT_NAMES, b = unname(x$b), se = unname(x$se))))
b_dt[, `:=`(grp = sub("^grp(.+):kt.*$", "\\1", coef), term = TERMS[sub("^grp.+:(kt.*)$", "\\1", coef)])]
true_b <- rbindlist(lapply(SETUP, function(s) rbindlist(lapply(names(s$truth), function(tn)
  data.table(truth = tn, wave = s$wave, term = TERMS, b_wahr = unname(s$truth[[tn]]$niveau))))))
b_dt <- merge(b_dt, true_b, by = c("truth", "wave", "term"))
se_tab <- b_dt[, .(sd_emp = sd(b), se_modell = sqrt(mean(se^2)), verzerrung = mean(b - b_wahr)), by = .(truth, wave, grp, term)]
se_tab[, ratio := sd_emp / se_modell]
# Kontraste (Altersgruppe a minus 0-5 je Typ): empirische SD gegen den SE aus der Kovarianz der beobachteten Anpassung
bw <- dcast(b_dt, truth + wave + rep ~ coef, value.var = "b")
ctr_dt <- bw[, {
  cb <- as.matrix(.SD[, KT_NAMES, with = FALSE]) %*% t(L_KT)
  V0 <- SETUP[[.BY$wave]]$a1$V
  .(kontrast = seq_len(18), sd_emp = apply(cb, 2, sd), se_beob = sqrt(diag(L_KT %*% V0 %*% t(L_KT))), mittel = colMeans(cb))
}, by = .(truth, wave), .SDcols = KT_NAMES]
ctr_dt[, ratio := sd_emp / se_beob]
se_sum <- rbind(se_tab[, .(ebene = "Koeffizient", ratio_median = median(ratio), ratio_min = min(ratio), ratio_max = max(ratio),
                           max_abs_verzerrung = max(abs(verzerrung))), by = .(truth, wave)],
                ctr_dt[, .(ebene = "Kontrast", ratio_median = median(ratio), ratio_min = min(ratio), ratio_max = max(ratio),
                           max_abs_verzerrung = max(abs(mittel))), by = .(truth, wave)])
setorder(se_sum, truth, ebene, wave)
fwrite(se_tab[order(truth, wave, term, match(grp, GR_COARSE))], KAL_TAB("se.csv"))
fwrite(se_sum, KAL_TAB("se_zusammenfassung.csv"))
cat("\n== Empirische SD / modellbasierter SE der Kreistyp-Koeffizienten (A1) ==\n")
print(dcast(se_sum, wave ~ truth + ebene, value.var = "ratio_median", fun.aggregate = rnd(3)))
cat("je Altersgruppe (Median ueber Typ und Welle):\n")
print(dcast(se_tab[, .(r = median(ratio)), by = .(truth, grp)], grp ~ truth, value.var = "r", fun.aggregate = rnd(3))[match(GR_COARSE, grp)])
# Warum schwerere Raender bei passendem Mittel? Eigenwerte von V^-1 S (V = modellbasierte Kovarianz der 18 Kontraste aus der
# beobachteten Anpassung, S = Simulationskovarianz). Summe = Erwartung der Statistik; Streuung der Eigenwerte erhoeht die
# Varianz: Faktor c = sum(l^2)/sum(l), df = sum(l)^2/sum(l^2). Reines Rauschen bei n Replikationen und q = 18:
# Eigenwerte etwa in [(1 - sqrt(q/n))^2, (1 + sqrt(q/n))^2] (Marchenko-Pastur), c etwa 1 + q/n.
eig <- ctr_dt[, .(truth, wave)][, unique(.SD)][, {
  bs <- as.matrix(bw[truth == .BY$truth & wave == .BY$wave, KT_NAMES, with = FALSE]) %*% t(L_KT)
  V <- L_KT %*% SETUP[[.BY$wave]]$a1$V %*% t(L_KT); lam <- Re(eigen(solve(V, cov(bs)), only.values = TRUE)$values)
  n <- nrow(bs)
  .(n = n, summe = sum(lam), lam_min = min(lam), lam_max = max(lam), mp_min = (1 - sqrt(18 / n))^2, mp_max = (1 + sqrt(18 / n))^2,
    c_eig = sum(lam^2) / sum(lam), c_rauschen = 1 + 18 / n, df_eig = sum(lam)^2 / sum(lam^2))
}, by = .(truth, wave)]
fwrite(eig, KAL_TAB("eigenwerte.csv"))
cat("\n== Eigenwerte von V_modell^-1 S_sim (18 Kontraste) ==\n"); print(eig[, lapply(.SD, function(x) if (is.numeric(x)) round(x, 2) else x)])

# ---- 4. Kalibrierte p-Werte fuer die beobachteten Daten (Wahrheit Rang 2) ---------------------------------------
cal <- rbindlist(lapply(WAVES, function(w) {
  s <- SETUP[[w]]; cs <- rep_dt[truth == "R2H0" & wave == w, chi2]
  if (length(cs) < as.integer(Sys.getenv("KAL_MIN_B", "40"))) return(NULL)                                             # zu wenige Replikationen (Zwischenstand)
  bsim <- do.call(rbind, lapply(Filter(function(x) x$truth == "R2H0" && x$wave == w, ok_sims), function(x) x$b[KT_NAMES]))
  chi_o <- s$a1$wald[["chi2"]]
  m_ <- mean(cs); v_ <- var(cs); c_ <- v_ / (2 * m_); nu <- 2 * m_^2 / v_          # c * chi2_nu mit gleichem Mittel und gleicher Varianz
  cb_o <- L_KT %*% s$a1$b; S <- cov(bsim %*% t(L_KT)); n <- nrow(bsim); q <- 18
  T2 <- as.numeric(crossprod(cb_o, solve(S, cb_o)))
  data.table(wave = w, B = length(cs), chi2 = chi_o, p_modell = s$a1$wald[["p"]], p_robust = s$a1$wald_rob[["p"]],
             p_empirisch = (1 + sum(cs >= chi_o)) / (length(cs) + 1),
             faktor = c_, df_skaliert = nu, p_skaliert = pchisq(chi_o / c_, nu, lower.tail = FALSE),
             T2_sim = T2, p_simkov = pf((n - q) / (q * (n - 1)) * T2, q, n - q, lower.tail = FALSE))
}))
# Empfindlichkeit: skalierte chi2-Kalibrierung (gleiches Mittel, gleiche Varianz) fuer beide Statistiken (modellbasiert,
# robust) unter beiden Wahrheiten, je Welle und ueber die Wellen gepoolt (stabilere Schaetzung von Faktor und df)
skal_p <- function(chi_o, cs) { m_ <- mean(cs); v_ <- var(cs); pchisq(chi_o / (v_ / (2 * m_)), 2 * m_^2 / v_, lower.tail = FALSE) }
sens <- rbindlist(lapply(c("R2H0", "A1H0"), function(tn) rbindlist(lapply(c("modell", "robust"), function(ts) {
  col <- if (ts == "modell") "chi2" else "chi2_rob"
  pool <- rep_dt[truth == tn, get(col)]
  rbindlist(lapply(WAVES, function(w) {
    s <- SETUP[[w]]; chi_o <- if (ts == "modell") s$a1$wald[["chi2"]] else s$a1$wald_rob[["chi2"]]
    cs <- rep_dt[truth == tn & wave == w, get(col)]
    data.table(truth = tn, test = ts, wave = w, B = length(cs), chi2 = chi_o,
               p_nominal = pchisq(chi_o, 18, lower.tail = FALSE), p_empirisch = (1 + sum(cs >= chi_o)) / (length(cs) + 1),
               p_skaliert = skal_p(chi_o, cs), p_skaliert_gepoolt = skal_p(chi_o, pool),
               faktor_gepoolt = var(pool) / (2 * mean(pool)), df_gepoolt = 2 * mean(pool)^2 / var(pool))
  }))
}))))
sens[, `:=`(holm_nominal = p.adjust(p_nominal, "holm"), holm_skaliert = p.adjust(p_skaliert, "holm"),
            holm_skaliert_gepoolt = p.adjust(p_skaliert_gepoolt, "holm")), by = .(truth, test)]
fwrite(sens, KAL_TAB("p_empfindlichkeit.csv"))
cat("\n== Empfindlichkeit: Holm-p nach skalierter chi2-Kalibrierung (je Welle | gepoolt), Statistik x Wahrheit ==\n")
print(dcast(sens, wave ~ test + truth, value.var = "holm_skaliert", fun.aggregate = function(x) signif(x[1], 2)))
print(dcast(sens, wave ~ test + truth, value.var = "holm_skaliert_gepoolt", fun.aggregate = function(x) signif(x[1], 2)))
print(unique(sens[, .(truth, test, faktor_gepoolt = round(faktor_gepoolt, 2), df_gepoolt = round(df_gepoolt, 1))]))
cat("Anzahl Wellen mit Holm-p < 0,05 (je Welle kalibriert | gepoolt):\n")
print(sens[, .(je_welle = paste(wave[holm_skaliert < .05], collapse = ","), gepoolt = paste(wave[holm_skaliert_gepoolt < .05], collapse = ",")),
           by = .(test, truth)])
for (v in c("p_modell", "p_robust", "p_empirisch", "p_skaliert", "p_simkov")) cal[, (sub("^p_", "holm_", v)) := p.adjust(get(v), "holm")]
fwrite(cal, KAL_TAB("p_kalibriert.csv"))
cat("\n== Beobachtete Daten (A1): p-Werte bisher und kalibriert (Wahrheit Rang 2) ==\n")
print(cal[, .(wave, p_modell = signif(p_modell, 2), p_robust = signif(p_robust, 2), p_emp = signif(p_empirisch, 2),
              p_skal = signif(p_skaliert, 2), p_simkov = signif(p_simkov, 2), faktor = round(faktor, 2), df = round(df_skaliert, 1))])
cat("Holm:\n")
print(cal[, .(wave, holm_modell = signif(holm_modell, 2), holm_robust = signif(holm_robust, 2),
              holm_skal = signif(holm_skaliert, 2), holm_simkov = signif(holm_simkov, 2))])

# ---- 5. Residualkorrelationen: beobachtet gegen Referenz unter beiden Wahrheiten ----------------------------------
rc_dt <- rbindlist(lapply(ok_sims, function(x) data.table(truth = x$truth, wave = x$wave, pair = names(x$rcor), r = unname(x$rcor))))
rc_ref <- rc_dt[, .(median = median(r), q025 = quantile(r, .025), q975 = quantile(r, .975)), by = .(truth, wave, pair)]
rc_obs <- rbindlist(lapply(SETUP, function(s) data.table(wave = s$wave, pair = names(s$a1$rcor), r_beob = unname(s$a1$rcor))))
rc <- merge(rc_ref, rc_obs, by = c("wave", "pair"))
rc[, ausserhalb := r_beob < q025 | r_beob > q975]
fwrite(rc[order(truth, wave, pair)], KAL_TAB("residkor.csv"))
cat("\n== Residualkorrelationen von A1 (beobachtet) ausserhalb des 95-%-Bereichs der Referenz (von 168) ==\n")
print(rc[, .(ausserhalb = sum(ausserhalb), darueber = sum(r_beob > q975), darunter = sum(r_beob < q025)), by = truth])
key <- c("0-5|6-17", "6-17|18-39", "60-69|70-79", "70-79|80+", "18-39|40-59")
print(dcast(rc[pair %in% key], pair + wave ~ truth, value.var = c("median", "r_beob"), fun.aggregate = rnd(2))[order(pair, wave)])

# ---- 6. Abbildungen ----------------------------------------------------------------------------------------------
# fig39: Ablehnungsrate unter H0 je Welle, zwei Tests, zwei Wahrheiten
TEST_COL <- c(modell = "#0072B2", robust = "#E69F00")   # aus der validierten Okabe-Ito-Auswahl (fig38)
TEST_SHP <- c(modell = 21, robust = 24)
d39 <- f1[, .(truth, test, wave, rej05, lo05, hi05)]
d39[, `:=`(x = match(wave, c(WAVES, "alle")) + ifelse(test == "modell", -.15, .15) + (wave == "alle") * .6,
           truth = factor(TRUTH_LAB[truth], TRUTH_LAB[c("A1H0", "R2H0")]))]
p39 <- ggplot(d39, aes(x, rej05)) +
  geom_hline(yintercept = .05, linetype = "dashed", colour = "grey40", linewidth = .4) +
  geom_linerange(aes(ymin = lo05, ymax = hi05, colour = test), linewidth = .6, alpha = .6) +
  geom_point(aes(fill = test, shape = test), colour = "white", size = 2.6, stroke = .4) +
  facet_wrap(~ truth, ncol = 2) +
  scale_x_continuous(breaks = c(seq_along(WAVES), length(WAVES) + 1.6), labels = c(WAVES, "alle"), minor_breaks = NULL) +
  scale_y_continuous(labels = function(x) paste0(de2(100 * x, 0), " %"), limits = c(0, NA), expand = expansion(mult = c(0, .05))) +
  scale_fill_manual(values = TEST_COL, labels = TEST_LAB, name = "Wald-Test") +
  scale_colour_manual(values = TEST_COL, labels = TEST_LAB, name = "Wald-Test") +
  scale_shape_manual(values = TEST_SHP, labels = TEST_LAB, name = "Wald-Test") +
  labs(x = NULL, y = "Anteil p < 0,05 unter H0",
       title = "Hält der Haupttest sein Niveau? Ablehnungsrate unter H0",
       subtitle = "Daten ohne Unterschied zwischen den Altersgruppen simuliert, A1 angepasst, Wald-Test Kreistyp × Alter (df 18); gestrichelt: nominal 5 %",
       caption = sprintf("Linien: 95-%%-Intervall (Wilson). Replikationen je Welle: Wahrheit A1 %s, Wahrheit Rang 2 %s. Rang 2 = A1 mit zwei Kreis-Faktoren, an die echten Daten angepasst.",
                         paste(unique(f1[truth == "A1H0" & wave != "alle", n]), collapse = "/"),
                         paste(unique(f1[truth == "R2H0" & wave != "alle", n]), collapse = "/"))) +
  theme_proj(10)
save_fig(p39, "fig39_a1_kalib_fehler1.png", 11, 5.2)

# fig40: beobachtete Holm-p je Welle: bisher (nominal) gegen die Spannweite der 9 kalibrierten Varianten
# (2 Statistiken x 2 Wahrheiten x je Welle/gepoolt skaliert, dazu Hotelling mit der Simulationskovarianz unter Rang 2)
SUP <- c("0" = "⁰", "1" = "¹", "2" = "²", "3" = "³", "4" = "⁴", "5" = "⁵", "6" = "⁶", "7" = "⁷", "8" = "⁸", "9" = "⁹")
p_lab <- function(x) vapply(x, function(v) {
  if (is.na(v)) return("")
  if (v >= .001) return(sub(",?0+$", "", formatC(v, format = "f", digits = 3, decimal.mark = ",")))
  paste0("10⁻", paste(SUP[strsplit(as.character(round(-log10(v))), "")[[1]]], collapse = ""))
}, "")
var40 <- rbind(melt(sens[, .(wave, truth, test, holm_skaliert, holm_skaliert_gepoolt)], id.vars = c("wave", "truth", "test"),
                    variable.name = "art", value.name = "p")[, .(wave, variante = paste(test, truth, art), p)],
               cal[, .(wave, variante = "Hotelling R2H0", p = holm_simkov)])
var40[, p := pmax(p, 1e-16)]
rng40 <- var40[, .(lo = min(p), hi = max(p), n_sig = sum(p < .05), n = .N), by = wave]
fwrite(rng40, KAL_TAB("p_spannweite.csv"))
cat("\n== Spannweite der kalibrierten Holm-p (9 Varianten) ==\n"); print(rng40[, .(wave, lo = signif(lo, 2), hi = signif(hi, 2), n_sig, n)])
bis40 <- cal[, .(wave, p = pmax(holm_modell, 1e-16))]
COL40 <- c(bisher = "#0072B2", kalibriert = "#009E73")   # validiert (fig38)
LAB40 <- c(bisher = "bisher: Wald-Test, χ² mit df 18", kalibriert = "simulationskalibriert: 9 Varianten (Balken = Spannweite)")
p40 <- ggplot(mapping = aes(x = match(wave, WAVES))) +
  geom_hline(yintercept = .05, linetype = "dashed", colour = "grey40", linewidth = .4) +
  geom_linerange(data = rng40, aes(ymin = lo, ymax = hi, colour = "kalibriert"), linewidth = 3.2, alpha = .3) +
  geom_point(data = var40, aes(y = p, fill = "kalibriert"), shape = 21, colour = "white", size = 1.9, stroke = .3,
             position = position_nudge(x = .12)) +
  geom_point(data = bis40, aes(y = p, fill = "bisher"), shape = 21, colour = "white", size = 3, stroke = .4,
             position = position_nudge(x = -.18)) +
  scale_x_continuous(breaks = seq_along(WAVES), labels = WAVES, minor_breaks = NULL) +
  scale_y_log10(breaks = 10^-c(0, 1, 2, 3, 4, 6, 8, 10, 12, 14, 16), labels = p_lab) +
  scale_fill_manual(values = COL40, labels = LAB40, name = NULL) +
  scale_colour_manual(values = COL40, labels = LAB40, name = NULL, guide = "none") +
  labs(x = NULL, y = "Holm-p über 8 Wellen (log)",
       title = "Haupttest auf den echten Daten: bisher und nach Kalibrierung",
       subtitle = "A1, Wald-Test Kreistyp × Alter je Welle; gestrichelt: 0,05",
       caption = paste("Varianten: modellbasierte und cluster-robuste Statistik, kalibriert unter Wahrheit A1 oder Rang 2, Faktor und df je Welle",
                       "oder über die Wellen gepoolt;\ndazu Hotelling-Test mit der Simulationskovarianz unter Rang 2. p < 10⁻¹⁶ auf 10⁻¹⁶ gesetzt.")) +
  theme_proj(10)
save_fig(p40, "fig40_a1_kalib_p_beobachtet.png", 10, 5.4)
cat("\nAbbildungen fig39, fig40 gespeichert.\n")
