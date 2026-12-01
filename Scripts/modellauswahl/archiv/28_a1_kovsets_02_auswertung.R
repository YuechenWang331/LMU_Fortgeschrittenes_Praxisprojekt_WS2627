# Task 02 (30.11.2026): A1 mit verschiedenen Kovariatensaetzen – Auswertung, Tabellen und Abbildungen.
# Braucht: data_processed/modellauswahl/kovsets/fit_*.rds aus 28_a1_kovsets_01_fit.R
#          results/modellauswahl/tables/a1faktor_kt_coef.csv, a1faktor_tests.csv (22) fuer die Reproduktion
#          results/modellauswahl/tables/cv_kt_sensitivity.csv (19) fuer den Vergleich mit m1
# Ausgabe (results/modellauswahl/tables/, Praefix a1kov_): konvergenz, kt_coef, vergleich, vergleich_welle, tests,
#   tests_holm, m1_vergleich, kreisfaktor, kov_coef, aic; Abbildungen fig36-fig38 (results/modellauswahl/figures/).
# Alle Tests sind explorativ. Holm-Korrektur je Kovariatensatz ueber die 8 Wellen (wie in 22).
# Ausfuehren mit UTF-8-Locale (sonst werden Umlaute und Sonderzeichen in den Abbildungen zerstoert):
#   LANG=de_DE.UTF-8 Rscript Scripts/modellauswahl/28_a1_kovsets_02_auswertung.R

if (!isTRUE(l10n_info()[["UTF-8"]])) stop("Bitte mit UTF-8-Locale ausfuehren: LANG=de_DE.UTF-8 Rscript ...")
source("Scripts/modellauswahl/00_setup.R")
source("Scripts/modellauswahl/00_theme.R")

IN_DIR <- file.path(DIR_CLEAN, "kovsets")
TAB <- function(f) file.path(DIR_TAB, paste0("a1kov_", f))
kv <- readRDS(file.path(IN_DIR, "kovariaten.rds"))
SET_ORDER <- names(kv$sets)
SET_LAB <- c(K0 = "K0 ohne Strukturmerkmale", K1 = "K1 bisher (SGB-II, 65+, Tourismus)",
             K1t = "K1t wie K1, Tourismus 2020 ergänzt", K2 = "K2 SGB-II + 65+",
             K3 = "K3 PC1 + PC2 (soziale Lage, Altersstruktur)", K4 = "K4 6 Hauptkomponenten",
             K5 = "K5 alle 26 Merkmale")
WAVES <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases[type == "Welle", id]

fits <- lapply(list.files(IN_DIR, "^fit_.*\\.rds$", full.names = TRUE), readRDS)
err <- Filter(function(r) !is.null(r$error), fits)
if (length(err)) stop("Fehlgeschlagene Anpassungen: ", paste(sapply(err, function(r) paste(r$set, r$wave, r$error)), collapse = "; "))
fits <- fits[order(match(sapply(fits, `[[`, "set"), SET_ORDER), match(sapply(fits, `[[`, "wave"), WAVES))]
stopifnot(length(fits) == length(SET_ORDER) * length(WAVES))

# ---- 1. Konvergenz -----------------------------------------------------------------------------
konv <- rbindlist(lapply(fits, function(r) data.table(
  set = r$set, wave = r$wave, n_cov = length(r$covs), npar = r$npar, conv = r$conv, pdHess = r$pdHess,
  max_grad = r$max_grad, theta_fix = r$theta_fix, conv_frei = r$free$conv, pdHess_frei = r$free$pdHess,
  logLik = r$logLik, aic = r$aic, sekunden = round(r$secs, 1))))
fwrite(konv, TAB("konvergenz.csv"))
cat("== Konvergenz ==\n")
print(konv[, .(alle_konv = all(conv == 0), alle_pdHess = all(pdHess), max_grad = signif(max(max_grad), 2),
               theta_fix = paste(unique(theta_fix[nzchar(theta_fix)]), collapse = "; "),
               wellen_mit_fix = sum(nzchar(theta_fix)), median_s = median(sekunden)), by = set])
stopifnot(all(konv$conv == 0), all(konv$pdHess))

# ---- 2. Kreistyp-Koeffizienten ----------------------------------------------------------------
kt <- rbindlist(lapply(fits, function(r) r$kt[, `:=`(set = r$set, wave = r$wave)]))
kt[, `:=`(irr = exp(est), lo = exp(est - 1.96 * se), hi = exp(est + 1.96 * se))]
kt[, sig := lo > 1 | hi < 1]
setcolorder(kt, c("set", "wave", "grp", "term"))
fwrite(kt, TAB("kt_coef.csv"))

# Reproduktion: K1 = A1 aus 22
mc <- fread(file.path(DIR_TAB, "a1faktor_kt_coef.csv"))
rp <- merge(kt[set == "K1"], mc[, .(wave, grp, term, est0 = est, se0 = se)], by = c("wave", "grp", "term"))
mt <- fread(file.path(DIR_TAB, "a1faktor_tests.csv"))
cat(sprintf("\nReproduktion K1 = A1 (22): %d Koeffizienten, max |d est| = %.1e, max |d se| = %.1e\n",
            nrow(rp), max(abs(rp$est - rp$est0)), max(abs(rp$se - rp$se0))))
stopifnot(nrow(rp) == 168, max(abs(rp$est - rp$est0)) < 1e-6, max(abs(rp$se - rp$se0)) < 1e-6)

# ---- 3. Vergleich mit K1 ----------------------------------------------------------------------
ref <- kt[set == "K1", .(wave, grp, term, est1 = est, se1 = se, sig1 = sig)]
cmp <- merge(kt[set != "K1"], ref, by = c("wave", "grp", "term"))
cmp[, d := est - est1]
summ <- function(x) x[, .(n = .N, r = cor(est, est1), mittel_abs_d = mean(abs(d)), median_abs_d = median(abs(d)),
                          max_abs_d = max(abs(d)), q90_abs_d = quantile(abs(d), .9),
                          gleiche_richtung = sum(sign(est) == sign(est1)),
                          sig = sum(sig), sig_K1 = sum(sig1), sig_verloren = sum(sig1 & !sig), sig_neu = sum(sig & !sig1),
                          se_verh_median = median(se / se1))]
vgl <- cmp[, summ(.SD), by = set][order(match(set, SET_ORDER))]
vgl_w <- cmp[, summ(.SD), by = .(set, wave)][order(match(set, SET_ORDER), wave)]
vgl_t <- cmp[, summ(.SD), by = .(set, term)][order(match(set, SET_ORDER), term)]
fwrite(vgl, TAB("vergleich.csv")); fwrite(vgl_w, TAB("vergleich_welle.csv")); fwrite(vgl_t, TAB("vergleich_typ.csv"))
cat("\n== Kreistyp-log-IRR im Vergleich zu K1 (168 Koeffizienten; sig = 95 %-KI ohne 1, unkorrigiert) ==\n")
print(vgl[, lapply(.SD, function(v) if (is.numeric(v)) round(v, 3) else v)])
cat("\n== r je Welle ==\n")
print(dcast(vgl_w, set ~ wave, value.var = "r", fun.aggregate = function(x) round(x, 2))[order(match(set, SET_ORDER))])
cat("\n== mittlere |d| je Kreistyp ==\n")
print(dcast(vgl_t, set ~ term, value.var = "mittel_abs_d", fun.aggregate = function(x) round(x, 3))[order(match(set, SET_ORDER))])

# ---- 3b. Niveau vs. Altersmuster -------------------------------------------------------------
# Zerlegung je Satz, Welle und Kreistyp: Aenderung d = (Mittel ueber die 7 Altersgruppen) + (Abweichung je Altersgruppe).
# Das Niveau beantwortet "Stadt oder Land?", das Altersmuster die Kernfrage (Kreistyp x Alter).
cmp[, `:=`(d_niveau = mean(d), est_z = est - mean(est), est1_z = est1 - mean(est1)), by = .(set, wave, term)]
cmp[, d_muster := d - d_niveau]
zer <- cmp[, .(anteil_niveau = sum(d_niveau^2) / sum(d^2), mittel_abs_niveau = mean(abs(d_niveau)),
               mittel_abs_muster = mean(abs(d_muster)), r_muster = cor(est_z, est1_z), r_niveau = cor(est - est_z, est1 - est1_z)),
           by = set][order(match(set, SET_ORDER))]
fwrite(zer, TAB("zerlegung.csv"))
cat("\n== Zerlegung der Aenderung gegenueber K1: Niveau (Mittel ueber Altersgruppen) vs. Altersmuster ==\n")
print(zer[, lapply(.SD, function(v) if (is.numeric(v)) round(v, 3) else v)])

# ---- 4. Haupttest Kreistyp x Alter (df 18) ----------------------------------------------------
# Neu berechnet aus dem Kreistyp-Block (Schaetzer + Kovarianz), denn die Kontraste betreffen nur diesen Block.
# Grund: In K5 entfernt glmmTMB Pendlersaldo (= Einpendler - Auspendler, linear abhaengig); fixef() enthaelt dafuer NA,
# der in 01 auf dem vollen Vektor gerechnete Test ist dort NA. Fuer alle anderen Saetze identisch zu 01 (geprueft).
wald_kt <- function(k, V, terms) {
  C <- do.call(rbind, lapply(terms, function(t) {
    ref <- which(k$term == t & k$grp == GR_COARSE[1])
    t(vapply(which(k$term == t & k$grp != GR_COARSE[1]), function(j) { x <- numeric(nrow(k)); x[j] <- 1; x[ref] <- -1; x },
             numeric(nrow(k))))
  }))
  cb <- C %*% k$est; chi2 <- as.numeric(t(cb) %*% solve(C %*% V %*% t(C), cb))
  data.table(chi2 = chi2, df = nrow(C), p = pchisq(chi2, nrow(C), lower.tail = FALSE))
}
tests <- rbindlist(lapply(fits, function(r) {
  stopifnot(nrow(r$V_kt) == nrow(r$kt), max(abs(sqrt(diag(r$V_kt)) - r$kt$se)) < 1e-12)
  rbind(wald_kt(r$kt, r$V_kt, c("T2", "T3", "T4"))[, test := "alle Typen"],
        rbindlist(lapply(c("T2", "T3", "T4"), function(t) wald_kt(r$kt, r$V_kt, t)[, test := t])))[
    , `:=`(set = r$set, wave = r$wave, chi2_01 = r$wald$chi2)]
}))
stopifnot(tests[set != "K5", max(abs(chi2 - chi2_01))] < 1e-6, tests[set == "K5", all(is.na(chi2_01))])
tests[, chi2_01 := NULL]
tests[test == "alle Typen", p_holm := p.adjust(p, "holm"), by = set]
setcolorder(tests, c("set", "wave", "test", "chi2", "df", "p", "p_holm"))
fwrite(tests, TAB("tests.csv"))
th <- dcast(tests[test == "alle Typen"], set ~ wave, value.var = "p_holm")[order(match(set, SET_ORDER))]
th[, holm_sig := rowSums(.SD < .05), .SDcols = WAVES]
fwrite(th, TAB("tests_holm.csv"))
cat("\n== Holm-p (Kreistyp x Alter, df 18, je Satz ueber 8 Wellen) ==\n")
print(th[, lapply(.SD, function(v) if (is.numeric(v)) signif(v, 2) else v)])

# ---- 5. Vergleich mit m1 (19_covariates_pca_cv.R) ---------------------------------------------
m1 <- fread(file.path(DIR_TAB, "cv_kt_sensitivity.csv"))
m1[, term := c(ktT2_staedtisch = "T2", ktT3_laendl_Verdichtung = "T3", ktT4_duenn_besiedelt = "T4")[term]]
m1[, sig := abs(est / se) > 1.96]
m1r <- merge(m1[set != "S1_bisher"], m1[set == "S1_bisher", .(wave, grp, term, est1 = est, sig1 = sig)], by = c("wave", "grp", "term"))
m1v <- m1r[, .(r_m1 = cor(est, est1), mittel_abs_d_m1 = mean(abs(est - est1)), sig_m1 = sum(sig), sig_S1_m1 = sum(sig1)), by = set]
m1v[, set_a1 := c(S0_ohne = "K0", S2_pca = "K4", S3_alle = "K5")[set]]
m1v <- merge(m1v, vgl[, .(set_a1 = set, r_a1 = r, mittel_abs_d_a1 = mittel_abs_d, sig_a1 = sig, sig_K1_a1 = sig_K1)], by = "set_a1")
fwrite(m1v, TAB("m1_vergleich.csv"))
cat("\n== Empfindlichkeit m1 vs. A1 (gleiche Saetze) ==\n"); print(m1v[, lapply(.SD, function(v) if (is.numeric(v)) round(v, 3) else v)])

# ---- 6. Kreis-Faktor, Kovariaten-Koeffizienten, AIC --------------------------------------------
kf <- rbindlist(lapply(fits, function(r) data.table(set = r$set, wave = r$wave, grp = names(r$sd_kreis), sd_kreis = unname(r$sd_kreis),
                                                    theta = unname(r$theta[names(r$sd_kreis)]))))
fwrite(kf, TAB("kreisfaktor.csv"))
cat("\n== SD des Kreis-Faktors (Median ueber Altersgruppen) je Satz und Welle ==\n")
print(dcast(kf, set ~ wave, value.var = "sd_kreis", fun.aggregate = function(x) round(median(x), 3))[order(match(set, SET_ORDER))])
cc <- rbindlist(lapply(fits, function(r) if (nrow(r$cov_coef)) r$cov_coef[, `:=`(set = r$set, wave = r$wave)]))
fwrite(cc, TAB("kov_coef.csv"))
aic <- konv[, .(aic_summe = sum(aic), npar_summe = sum(npar), logLik_summe = sum(logLik)), by = set]
aic[, d_aic_zu_K1 := aic_summe - aic_summe[set == "K1"]]
fwrite(aic, TAB("aic.csv"))
cat("\n== AIC-Summe ueber 8 Wellen (deskriptiv) ==\n"); print(aic)

# ---- 7. Abbildungen ---------------------------------------------------------------------------
de2 <- function(x, d = 2) formatC(x, format = "f", digits = d, decimal.mark = ",")
KT3_COL <- setNames(KT_COL[2:4], c("T2", "T3", "T4"))
KT3_LAB <- c(T2 = "T2 Städtischer Kreis", T3 = "T3 Ländlich mit Verdichtung", T4 = "T4 Dünn besiedelt")
IRR_BREAKS <- c(.4, .5, .6, .7, .8, 1, 1.25, 1.5, 2)

# fig36: jeder Satz gegen K1 (168 Kreistyp-Koeffizienten)
d36 <- cmp[, .(set, term, est, est1)]
d36[, set_lab := factor(SET_LAB[set], SET_LAB[setdiff(SET_ORDER, "K1")])]
a36 <- vgl[, .(set_lab = factor(SET_LAB[set], SET_LAB[setdiff(SET_ORDER, "K1")]),
               lab = sprintf("r = %s · mittl. |Δ| = %s\nsignifikant: %d (K1: %d)", de2(r), de2(mittel_abs_d, 3), sig, sig_K1))]
lim <- exp(range(c(d36$est, d36$est1))) * c(.97, 1.03)
p36 <- ggplot(d36, aes(exp(est1), exp(est))) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey55", linewidth = .4) +
  geom_hline(yintercept = 1, colour = "grey80", linewidth = .3) + geom_vline(xintercept = 1, colour = "grey80", linewidth = .3) +
  geom_point(aes(fill = term), shape = 21, colour = "white", stroke = .35, size = 2.3, alpha = .9) +
  geom_text(data = a36, aes(x = lim[1], y = lim[2], label = lab), inherit.aes = FALSE, hjust = 0, vjust = 1,
            size = 3, colour = "grey20", lineheight = .95) +
  facet_wrap(~ set_lab, ncol = 3) +
  scale_x_log10(breaks = IRR_BREAKS, labels = function(x) de2(x), limits = lim) +
  scale_y_log10(breaks = IRR_BREAKS, labels = function(x) de2(x), limits = lim) +
  scale_fill_manual(values = KT3_COL, labels = KT3_LAB, name = "Kreistyp gegen kreisfreie Großstadt") +
  coord_equal() +
  labs(x = "IRR in K1 (bisheriges A1: SGB-II, Anteil 65+, Tourismus)", y = "IRR im alternativen Kovariatensatz",
       title = "A1 mit anderen Kovariatensätzen: Kreistyp-Effekte im Vergleich zu K1",
       subtitle = "Je Punkt ein Kreistyp-Koeffizient (8 Wellen × 7 Altersgruppen × 3 Kreistypen = 168); gestrichelt: keine Änderung",
       caption = paste("Signifikant: 95-%-KI ohne 1, unkorrigiert (nur zur Einordnung). mittl. |Δ| auf der log-IRR-Skala.",
                       "K5 enthält 25 Merkmale (Pendlersaldo = Einpendler − Auspendler, linear abhängig).")) +
  theme_proj(10)
save_fig(p36, "fig36_a1_kovsets_vergleich_k1.png", 12, 9)

# fig37: Haupttest Kreistyp x Alter, Holm-p je Satz und Welle
d37 <- tests[test == "alle Typen", .(set, wave, p_holm)]
d37[, set_lab := factor(SET_LAB[set], rev(SET_LAB[SET_ORDER]))]
d37[, klasse := cut(p_holm, c(-Inf, .001, .01, .05, Inf), c("< 0,001", "0,001–0,01", "0,01–0,05", "≥ 0,05"), right = FALSE)]
d37[, lab := fifelse(p_holm < .001, formatC(p_holm, format = "e", digits = 0), de2(p_holm, 3))]
d37[, lab := sub("e-0?", "·10⁻", lab)]
sup <- c("0" = "⁰", "1" = "¹", "2" = "²", "3" = "³", "4" = "⁴", "5" = "⁵", "6" = "⁶", "7" = "⁷", "8" = "⁸", "9" = "⁹")
d37[grepl("·10⁻", lab), lab := vapply(lab, function(s) {
  parts <- strsplit(s, "·10⁻")[[1]]; paste0(parts[1], "·10⁻", paste(sup[strsplit(parts[2], "")[[1]]], collapse = ""))
}, "")]
SEQ <- c("< 0,001" = "#08306B", "0,001–0,01" = "#2171B5", "0,01–0,05" = "#9ECAE1", "≥ 0,05" = "#F3F4F5")
p37 <- ggplot(d37, aes(wave, set_lab, fill = klasse)) +
  geom_tile(colour = "white", linewidth = 1.2) +
  geom_text(aes(label = lab, colour = klasse %in% c("< 0,001", "0,001–0,01")), size = 3.2, show.legend = FALSE) +
  scale_fill_manual(values = SEQ, drop = FALSE, name = "Holm-p") +
  scale_colour_manual(values = c(`TRUE` = "white", `FALSE` = "grey15")) +
  scale_x_discrete(position = "top") +
  labs(x = NULL, y = NULL,
       title = "Haupttest Kreistyp × Alter je Kovariatensatz",
       subtitle = "Wald-Test „Kreistyp-Effekt in allen Altersgruppen gleich“ (18 Kontraste je Welle), Holm über die 8 Wellen je Satz",
       caption = "Explorativ. K1 = bisheriges A1 (Werte identisch mit a1faktor_tests.csv).") +
  theme_proj(10) + theme(panel.grid = element_blank(), axis.text.y = element_text(hjust = 0))
save_fig(p37, "fig37_a1_kovsets_haupttest.png", 11, 4.6)

# fig38: T4 (duenn besiedelt) gegen Grossstadt je Altersgruppe und Welle, vier Saetze
SEL <- c("K0", "K1", "K3", "K5")
SEL_COL <- setNames(c("#E69F00", "#0072B2", "#009E73", "#D55E00"), SEL)   # validiert (dataviz-Validator, alle Paare)
SEL_SHP <- setNames(c(21, 22, 24, 23), SEL)
d38 <- kt[term == "T4" & set %in% SEL]
GRP_LAB <- sub("-", "–", GR_COARSE, fixed = TRUE)
d38[, `:=`(set = factor(set, SEL), x = match(grp, GR_COARSE) + (match(set, SEL) - 2.5) * .18)]
p38 <- ggplot(d38, aes(x, irr)) +
  geom_hline(yintercept = 1, colour = "grey60", linewidth = .35) +
  geom_linerange(data = d38[set == "K1"], aes(ymin = lo, ymax = hi), colour = SEL_COL["K1"], linewidth = .6, alpha = .5) +
  geom_point(aes(fill = set, shape = set), colour = "white", stroke = .35, size = 2.3) +
  facet_wrap(~ wave, ncol = 4) +
  scale_x_continuous(breaks = seq_along(GRP_LAB), labels = GRP_LAB, minor_breaks = NULL) +
  scale_y_log10(breaks = IRR_BREAKS, labels = function(x) de2(x)) +
  scale_fill_manual(values = SEL_COL, labels = SET_LAB[SEL], name = NULL) +
  scale_shape_manual(values = SEL_SHP, labels = SET_LAB[SEL], name = NULL) +
  guides(fill = guide_legend(nrow = 2), shape = guide_legend(nrow = 2)) +
  labs(x = "Altersgruppe", y = "IRR dünn besiedelter Kreis gegen kreisfreie Großstadt (log)",
       title = "Dünn besiedelte Kreise gegen Großstädte: A1 mit vier Kovariatensätzen",
       subtitle = "Punkte: Schätzer je Satz; Linie: 95-%-KI von K1 (bisheriges A1)",
       caption = "Adjustiert für Bundesland und den jeweiligen Kovariatensatz, je Altersgruppe eigener Koeffizient; Kreis-Faktor mit Ladung je Altersgruppe.") +
  theme_proj(10) + theme(axis.text.x = element_text(size = 7.5))
save_fig(p38, "fig38_a1_kovsets_t4_alter.png", 13, 7.5)
cat("\nAbbildungen fig36-fig38 gespeichert.\n")
