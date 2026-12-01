# Sensitivitaet von A1 gegenueber auffaelligen Kreisen (01.12.2026) – Auswertung.
# Braucht: data_processed/modellauswahl/ausreisser/fit_*.rds (31_ausreisser_01_fit.R);
#          a1diag_simres_ausreisser.csv, a1diag_boot_residkorrelation.csv, a1diag_boot_dispersion.csv (Task 01);
#          a1kal_p_empfindlichkeit.csv (Kalibrierung, Faktor der gepoolten Skalierung);
#          covid_wave_kreis.rds, covid_age_unknown.rds, covid_long.rds, kreis_key.rds, waves.rds
# Ausgabe (results/modellauswahl/tables/, Praefix a1aus_): konvergenz, kreise, kreisfaktor, haupttest, koeffizienten,
#   koef_zusammenfassung, diagnose; Abbildungen fig42_a1_ausreisser_einfluss.png, fig43_a1_ausreisser_verlauf.png
# Ausfuehren mit UTF-8-Locale: LANG=de_DE.UTF-8 Rscript Scripts/modellauswahl/31_ausreisser_02_auswertung.R

if (!isTRUE(l10n_info()[["UTF-8"]])) stop("Bitte mit UTF-8-Locale ausfuehren: LANG=de_DE.UTF-8 Rscript ...")
source("Scripts/modellauswahl/archiv/29_kalib_00_funs.R")
source("Scripts/modellauswahl/00_theme.R")
AUS_DIR <- file.path(DIR_CLEAN, "ausreisser")
TAB <- function(f) file.path(DIR_TAB, paste0("a1aus_", f))
q <- function(x, p) unname(quantile(x, p))
p_rand <- function(obs, ref) (1 + sum(abs(ref) >= abs(obs))) / (length(ref) + 1)     # Anteil Zufallsziehungen mit mind. so grosser Aenderung

FITS <- lapply(list.files(AUS_DIR, "^fit_.*\\.rds$", full.names = TRUE), readRDS)
bad <- Filter(function(z) !isTRUE(z$ok), FITS)
key <- readRDS(file.path(DIR_CLEAN, "kreis_key.rds"))[, .(ags, name = name_rki)]

# ---- 1. Konvergenz ------------------------------------------------------------------------------------------------
kon <- rbindlist(lapply(FITS, function(z) data.table(variante = z$variante, wave = z$wave, rep = z$rep, n_drop = length(z$drop),
  ok = isTRUE(z$ok), fehler = if (is.null(z$error)) "" else z$error, theta_fix = if (is.null(z$theta_fix)) NA_character_ else z$theta_fix,
  secs = if (is.null(z$secs)) NA_real_ else z$secs)))
konv <- kon[, .(n = .N, ok = sum(ok), kreise_entfernt = paste(unique(range(n_drop)), collapse = "–"),
                randregel_4059 = sum(theta_fix == "40-59", na.rm = TRUE), andere_randregel = sum(!theta_fix %in% c("", "40-59"), na.rm = TRUE),
                median_s = round(median(secs, na.rm = TRUE))), by = .(variante, wave)]
fwrite(konv, TAB("konvergenz.csv"))
cat("== Konvergenz ==\n"); print(dcast(konv, variante ~ wave, value.var = "ok")); print(kon[ok == FALSE])
stopifnot(length(bad) == 0)
get1 <- function(v, w) Filter(function(z) z$variante == v && z$wave == w && z$rep == 0L, FITS)[[1]]
VOLL <- setNames(lapply(WAVES, get1, v = "voll"), WAVES)

# Kontrolle: voll reproduziert A1 (Haupttest aus der Kalibrierung, Residualkorrelation und Dispersion aus Task 01)
beob <- fread(file.path(DIR_TAB, "a1kal_beobachtet.csv"))
stopifnot(max(abs(vapply(WAVES, function(w) VOLL[[w]]$wald["alle", "chi2"], 0) - beob[match(WAVES, wave), chi2_A1])) < 1e-6)
REF_RC <- fread(file.path(DIR_TAB, "a1diag_boot_residkorrelation.csv"))[, .(wave, g1, g2, q025, q975, beob)]
REF_PD <- fread(file.path(DIR_TAB, "a1diag_boot_dispersion.csv"))[kennzahl == "disp_c", .(wave, grp, q025, q975, beob)]
chk_rc <- merge(rbindlist(lapply(VOLL, function(z) z$rcor[, wave := z$wave])), REF_RC, by = c("wave", "g1", "g2"))
chk_pd <- merge(rbindlist(lapply(VOLL, function(z) z$disp[, wave := z$wave])), REF_PD, by = c("wave", "grp"))
stopifnot(nrow(chk_rc) == 168, max(abs(chk_rc$cor - chk_rc$beob)) < 1e-8, nrow(chk_pd) == 56, max(abs(chk_pd$disp_c - chk_pd$beob)) < 1e-8)

# ---- 2. Die auffaelligen Kreise: Daten ------------------------------------------------------------------------------
ph <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases[type == "Welle", .(wave = id, start, end)]
in_wave <- function(week) { i <- findInterval(as.numeric(week), as.numeric(ph$start)); w <- rep(NA_character_, length(week))
  ok <- i > 0; ok[ok] <- week[ok] <= ph$end[i[ok]]; w[ok] <- ph$wave[i[ok]]; w }
kw <- readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase %in% WAVES, .(faelle = sum(cases), pop = sum(pop_rki)),
                                                               by = .(ags, state, wave = phase)]
unk <- readRDS(file.path(DIR_CLEAN, "covid_age_unknown.rds"))[, wave := in_wave(week)][!is.na(wave), .(ohne_alter = sum(cases)), by = .(ags, wave)]
wk <- readRDS(file.path(DIR_CLEAN, "covid_long.rds"))[, .(faelle = sum(cases)), by = .(ags, week)][, wave := in_wave(week)][!is.na(wave)]
wk <- merge(wk, kw[, .(ags, state, wave, pop)], by = c("ags", "wave"))[, inz := faelle / pop * 1e5]
# Referenz Bundesland (A1 enthaelt Bundesland x Alter als feste Effekte): Median der Kreise desselben Landes je Woche
wk[, inz_land := median(inz), by = .(wave, week, state)]
kd <- merge(merge(kw, unk, by = c("ags", "wave"), all.x = TRUE),
            wk[, .(max_wochenanteil = max(faelle) / sum(faelle), wochen = .N, null_wochen = sum(faelle < .5),
                   wochen_unter25_land = sum(inz < .25 * inz_land)), by = .(ags, wave)],
            by = c("ags", "wave"))
kd[is.na(ohne_alter), ohne_alter := 0]
kd[, `:=`(anteil_ohne_alter = ohne_alter / faelle, inz_welle = faelle / pop * 1e5)]
kd[, inz_rel_land := inz_welle / median(inz_welle), by = .(wave, state)]
kd[, `:=`(perz_ohne_alter = frank(anteil_ohne_alter) / .N, perz_wochenanteil = frank(max_wochenanteil) / .N,
          perz_inz = frank(inz_welle) / .N), by = wave]
stopifnot(abs(kd[ags == "03460" & wave == "W5", anteil_ohne_alter] - .16) < .01)      # Vechta W5: 16 % (Gesamtbericht 4.1)
uk <- rbindlist(lapply(VOLL, function(z) data.table(wave = z$wave, ags = names(z$u), u_k = unname(z$u))))
uk[, perz_u := frank(u_k) / .N, by = wave]
kd <- merge(kd, uk, by = c("ags", "wave"))

aus <- fread(file.path(DIR_TAB, "a1diag_simres_ausreisser.csv"), colClasses = list(character = "ags"))[variante == "unbedingt"]
kr <- aus[, .(n_auff = .N, richtung = fifelse(all(res == 1), "hoch", fifelse(all(res == 0), "niedrig", "gemischt")),
              altersgruppen = paste(sub("-", "–", grp, fixed = TRUE), collapse = ", ")), by = .(wave, ags)]
kr[, kern := n_auff >= 3]
kr <- merge(kr, kd, by = c("ags", "wave"))
# Einfluss jedes einzelnen Kreises (Variante "einzeln": nur dieser Kreis entfernt), falls gerechnet
ein <- rbindlist(lapply(Filter(function(z) z$variante == "einzeln", FITS), function(z) {
  v <- VOLL[[z$wave]]
  data.table(wave = z$wave, ags = z$drop, d_chi2_einzeln = z$wald["alle", "chi2"] - v$wald["alle", "chi2"],
             max_dz_einzeln = max(abs(z$b_kt - v$b_kt) / v$se_kt))
}))
if (nrow(ein)) kr <- merge(kr, ein, by = c("wave", "ags"), all.x = TRUE)
kr <- merge(kr, key, by = "ags")
setcolorder(kr, c("wave", "ags", "name", "n_auff", "richtung", "altersgruppen", "kern"))
fwrite(kr[order(wave, -n_auff, name)], TAB("kreise.csv"))
cat("\n== Auffaellige Kreise (Kern = mind. 3 Altersgruppen) ==\n")
print(kr[order(wave, -n_auff), .(wave, name = substr(name, 1, 22), n_auff, richtung, kern, u_k = round(u_k, 2), perz_u = round(perz_u, 3),
          ohne_alter = round(100 * anteil_ohne_alter, 1), perz_oa = round(perz_ohne_alter, 2), max_woche = round(max_wochenanteil, 2),
          perz_mw = round(perz_wochenanteil, 2), null_w = null_wochen, perz_inz = round(perz_inz, 3),
          d_chi2 = if (nrow(ein)) round(d_chi2_einzeln, 1) else NA)], nrows = 100)
cat("\nAnteil ohne Alter je Welle (alle Kreise):\n"); print(kd[, .(anteil = round(100 * sum(ohne_alter) / sum(faelle), 3),
  kreise_ueber_1pct = sum(anteil_ohne_alter > .01)), by = wave])
print(kr[order(wave, -n_auff), .(wave, name = substr(name, 1, 22), richtung, inz_rel_land = round(inz_rel_land, 2), wochen,
                                 wochen_unter25_land)], nrows = 100)

# Kreis-Faktor: schwerere Raender als die Normalverteilung? (bedingte Modi u_k aus A1 mit allen Kreisen; die Modi sind
# zur 0 geschrumpft, ihre Streuung ist kleiner als 1 -> die Erwartung unter N(0, 1) ist eine OBERE Grenze)
kf <- uk[, .(sd_u = sd(u_k), n_abs_u_3 = sum(abs(u_k) > 3), n_abs_u_35 = sum(abs(u_k) > 3.5),
             exzess_kurtosis = mean((u_k - mean(u_k))^4) / var(u_k)^2 - 3, min_u = min(u_k), max_u = max(u_k)), by = wave]
kf[, `:=`(erwartet_abs_u_3 = 400 * 2 * pnorm(-3), erwartet_abs_u_35 = 400 * 2 * pnorm(-3.5))]
kf <- merge(kf, kr[kern == TRUE, .(kern_kreise = .N, kern_min_abs_u = min(abs(u_k))), by = wave], by = "wave", all.x = TRUE)
fwrite(kf, TAB("kreisfaktor.csv"))
cat("\n== Kreis-Faktor (bedingte Modi) ==\n"); print(kf[, lapply(.SD, function(x) if (is.numeric(x)) round(x, 2) else x)])

# ---- 3. Haupttest -----------------------------------------------------------------------------------------------------
kal <- fread(file.path(DIR_TAB, "a1kal_p_empfindlichkeit.csv"))[truth == "R2H0" & test == "modell"]
C_POOL <- kal$faktor_gepoolt[1]; NU_POOL <- kal$df_gepoolt[1]
stopifnot(uniqueN(kal$faktor_gepoolt) == 1)
ht <- rbindlist(lapply(Filter(function(z) z$rep == 0L & z$variante %in% c("voll", "kern", "alle"), FITS), function(z)
  data.table(variante = z$variante, wave = z$wave, n_drop = length(z$drop), test = rownames(z$wald), chi2 = z$wald[, "chi2"],
             df = z$wald[, "df"], p = z$wald[, "p"])))
ht[test == "alle", `:=`(holm = p.adjust(p, "holm"), p_skaliert = pchisq(chi2 / C_POOL, NU_POOL, lower.tail = FALSE)), by = variante]
ht[test == "alle", holm_skaliert := p.adjust(p_skaliert, "holm"), by = variante]
ht <- merge(ht, ht[variante == "voll", .(wave, test, chi2_voll = chi2)], by = c("wave", "test"))[, d_chi2 := chi2 - chi2_voll]
zr <- rbindlist(lapply(Filter(function(z) grepl("^zufall_", z$variante), FITS), function(z)
  data.table(variante = sub("^zufall_", "", z$variante), wave = z$wave, rep = z$rep,
             d_chi2 = z$wald["alle", "chi2"] - VOLL[[z$wave]]$wald["alle", "chi2"],
             max_dz = max(abs(z$b_kt - VOLL[[z$wave]]$b_kt) / VOLL[[z$wave]]$se_kt))))
if (nrow(zr)) {
  ref_ht <- zr[, .(B_zufall = .N, zufall_q025 = q(d_chi2, .025), zufall_median = median(d_chi2), zufall_q975 = q(d_chi2, .975),
                   zufall_sd = sd(d_chi2)), by = .(variante, wave)]
  ht <- merge(ht, ref_ht, by = c("variante", "wave"), all.x = TRUE)
  ht[test == "alle" & variante != "voll", p_zufall := mapply(function(v, w, d) p_rand(d, zr[variante == v & wave == w, d_chi2]),
                                                             variante, wave, d_chi2)]
}
ht[, variante := factor(variante, c("voll", "kern", "alle"))]
setorder(ht, test, variante, wave)
fwrite(ht, TAB("haupttest.csv"))
cat("\n== Haupttest (alle Typen, 18 Kontraste) ==\n")
print(dcast(ht[test == "alle"], wave ~ variante, value.var = c("chi2", "holm", "holm_skaliert"), fun.aggregate = function(x) signif(x[1], 3)))
if (nrow(zr)) print(ht[test == "alle" & variante != "voll", .(variante, wave, n_drop, d_chi2 = round(d_chi2, 1), zufall_q025 = round(zufall_q025, 1),
                                                              zufall_q975 = round(zufall_q975, 1), p_zufall = round(p_zufall, 3))])
cat("\nJe Typ (p nominal):\n"); print(dcast(ht[test != "alle"], test + wave ~ variante, value.var = "p", fun.aggregate = function(x) signif(x[1], 2)))

# ---- 4. Koeffizienten ---------------------------------------------------------------------------------------------------
cf <- rbindlist(lapply(Filter(function(z) z$rep == 0L & z$variante %in% c("voll", "kern", "alle"), FITS), function(z)
  data.table(variante = z$variante, wave = z$wave, coef = names(z$b_kt), est = unname(z$b_kt), se = unname(z$se_kt))))
cf <- merge(cf, cf[variante == "voll", .(wave, coef, est_voll = est, se_voll = se)], by = c("wave", "coef"))
cf[, `:=`(grp = sub("^grp(.+):kt.*$", "\\1", coef), typ = TERMS[sub("^grp.+:(kt.*)$", "\\1", coef)],
          delta = est - est_voll, dz = (est - est_voll) / se_voll)]
fwrite(cf[variante != "voll", .(variante, wave, typ, grp, est_voll, se_voll, est, se, delta, dz)][order(variante, wave, typ, match(grp, GR_COARSE))],
       TAB("koeffizienten.csv"))
ks <- cf[variante != "voll", .(max_abs_delta = max(abs(delta)), max_abs_dz = max(abs(dz)), mittel_abs_dz = mean(abs(dz)),
                               vorzeichen_gleich = sum(sign(est) == sign(est_voll)), von = .N), by = .(variante, wave)]
if (nrow(zr)) {
  ks <- merge(ks, zr[, .(zufall_median_max_dz = median(max_dz), zufall_q95_max_dz = q(max_dz, .95)), by = .(variante, wave)], by = c("variante", "wave"))
  ks[, p_zufall := mapply(function(v, w, d) (1 + sum(zr[variante == v & wave == w, max_dz] >= d)) / (1 + nrow(zr[variante == v & wave == w])),
                          variante, wave, max_abs_dz)]
}
fwrite(ks[order(variante, wave)], TAB("koef_zusammenfassung.csv"))
cat("\n== Kreistyp-Koeffizienten: Aenderung gegenueber allen Kreisen ==\n"); print(ks[, lapply(.SD, function(x) if (is.numeric(x)) round(x, 3) else x)])
# Vorzeichenwechsel nur bei kleinen Effekten?
cat("\nVorzeichenwechsel:\n"); print(cf[variante != "voll" & sign(est) != sign(est_voll), .(variante, wave, typ, grp, est_voll = round(est_voll, 3), est = round(est, 3), se_voll = round(se_voll, 3))])

# ---- 5. Diagnose: Residualkorrelation und Dispersion -------------------------------------------------------------------
ADJ <- paste(GR_COARSE[-length(GR_COARSE)], GR_COARSE[-1], sep = "|")
diag_one <- function(z) {
  rc <- merge(z$rcor, REF_RC[wave == z$wave], by = c("g1", "g2"))
  pd <- merge(z$disp, REF_PD[wave == z$wave], by = "grp")
  data.table(variante = z$variante, wave = z$wave, rep = z$rep,
             rc_ausserhalb = sum(rc$cor < rc$q025 | rc$cor > rc$q975),
             rc_benachbart_ausserhalb = sum((rc$cor < rc$q025 | rc$cor > rc$q975) & paste(rc$g1, rc$g2, sep = "|") %in% ADJ),
             disp_oberhalb = sum(pd$disp_c > pd$q975), disp_unterhalb = sum(pd$disp_c < pd$q025))
}
dg <- rbindlist(lapply(Filter(function(z) z$variante != "einzeln", FITS), diag_one))
dg[, gruppe := fifelse(grepl("^zufall_", variante), "zufall", "beobachtet")][, groesse := sub("^zufall_", "", variante)]
dgs <- rbind(dg[gruppe == "beobachtet", .(rc_ausserhalb = sum(rc_ausserhalb), rc_benachbart_ausserhalb = sum(rc_benachbart_ausserhalb),
                                          disp_oberhalb = sum(disp_oberhalb), disp_unterhalb = sum(disp_unterhalb)), by = .(variante)],
             dg[gruppe == "zufall", .(rc_ausserhalb = sum(rc_ausserhalb), rc_benachbart_ausserhalb = sum(rc_benachbart_ausserhalb),
                                      disp_oberhalb = sum(disp_oberhalb), disp_unterhalb = sum(disp_unterhalb)), by = .(variante, rep)][
                 , .(rc_ausserhalb = median(rc_ausserhalb), rc_benachbart_ausserhalb = median(rc_benachbart_ausserhalb),
                     disp_oberhalb = median(disp_oberhalb), disp_unterhalb = median(disp_unterhalb)), by = variante][, variante := paste0(variante, " (Median)")])
dgs[, `:=`(rc_von = 168L, rc_benachbart_von = 48L, disp_von = 56L)]
fwrite(dgs, TAB("diagnose.csv"))
cat("\n== Diagnose ausserhalb der A1-Referenz (Task 01) ==\n"); print(dgs)
print(dcast(dg[gruppe == "beobachtet"], wave ~ variante, value.var = c("rc_ausserhalb", "disp_oberhalb")))

# ---- 6. Abbildungen ---------------------------------------------------------------------------------------------------
if (nrow(zr)) {
  lab_g <- c(kern = "Kern: Kreise mit mind. 3 auffälligen Altersgruppen (1–3 je Welle)",
             alle = "Alle: Kreise mit mind. 1 auffälligen Zeile (3–13 je Welle)")
  lab_m <- c(d_chi2 = "Änderung des Haupttests\n(χ², 18 df)", max_dz = "Größte Änderung eines\nKreistyp-Effekts (in SE)")
  pz <- melt(zr, id.vars = c("variante", "wave", "rep"), measure.vars = c("d_chi2", "max_dz"), variable.name = "m")
  po <- melt(merge(ht[test == "alle" & variante != "voll", .(variante = as.character(variante), wave, d_chi2)],
                   ks[, .(variante, wave, max_dz = max_abs_dz)], by = c("variante", "wave")),
             id.vars = c("variante", "wave"), measure.vars = c("d_chi2", "max_dz"), variable.name = "m")
  for (dt in list(pz, po)) dt[, `:=`(g = factor(lab_g[variante], lab_g), m = factor(lab_m[as.character(m)], lab_m))]
  hl <- data.table(m = factor(lab_m, lab_m), y = c(0, NA))
  p42 <- ggplot(mapping = aes(wave, value)) +
    geom_hline(data = hl[!is.na(y)], aes(yintercept = y), colour = "grey55", linewidth = .4) +
    geom_point(data = pz, aes(colour = "Ebenso viele zufällig gewählte unauffällige Kreise entfernt (30 Ziehungen)"),
               position = position_jitter(width = .18, height = 0, seed = 1), size = 1.3, alpha = .55) +
    geom_point(data = po, aes(colour = "Auffällige Kreise entfernt"), size = 3.2, shape = 21, fill = "#D55E00", stroke = .7) +
    facet_grid(m ~ g, scales = "free_y", switch = "y") +
    scale_colour_manual(NULL, values = c("Auffällige Kreise entfernt" = "white",
                                         "Ebenso viele zufällig gewählte unauffällige Kreise entfernt (30 Ziehungen)" = "grey55"),
                        guide = guide_legend(override.aes = list(shape = c(21, 16), fill = c("#D55E00", NA), size = c(3.2, 1.8),
                                                                 alpha = c(1, .7), colour = c("white", "grey55")))) +
    labs(x = NULL, y = NULL, title = "Wie stark hängt A1 an den auffälligen Kreisen?",
         subtitle = "Änderung gegenüber der Anpassung mit allen 400 Kreisen, je Welle",
         caption = paste("Auffällig = beobachteter Wert außerhalb aller 1.000 unbedingten Simulationen aus A1 (Task 01).",
                         "Obere Reihe: positiver Wert = Altersunterschied des Kreistyp-Effekts deutlicher.",
                         "Untere Reihe: größte Änderung der 21 Kreistyp-Koeffizienten, geteilt durch ihren SE mit allen Kreisen.", sep = "\n")) +
    theme_proj() + theme(strip.placement = "outside", strip.text.y.left = element_text(angle = 90, hjust = .5, face = "plain", size = 10),
                         strip.text.x = element_text(size = 10))
  save_fig(p42, "fig42_a1_ausreisser_einfluss.png", 11, 7.2)
}

# fig43: Wochenverlauf der Kern-Kreise gegen die uebrigen Kreise desselben Bundeslands (A1 vergleicht innerhalb des Landes)
LAND <- unique(readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[, .(state, state_name)])
kk <- kr[kern == TRUE][order(wave, -n_auff)]
kk <- merge(kk, LAND, by = "state", sort = FALSE)[order(wave, -n_auff)]
umlaut <- function(x) { x <- gsub("ue", "ü", x, fixed = TRUE); gsub("ae", "ä", x, fixed = TRUE) }   # Thueringen, Baden-Wuerttemberg
kk[, lab := sprintf("%s · %s\n%s", wave, sub("^Landkreis (Eifelkreis )?", "", name), umlaut(state_name))]
kk[, lab := factor(lab, lab)]
bd <- rbindlist(lapply(seq_len(nrow(kk)), function(i) wk[wave == kk$wave[i] & state == kk$state[i] & ags != kk$ags[i],
  .(q25 = q(inz, .25), med = median(inz), q75 = q(inz, .75), n_land = .N), by = .(wave, week)][, lab := kk$lab[i]]))
dk <- wk[kk[, .(ags, wave, lab, richtung)], on = .(ags, wave)]
LAB_B <- "Übrige Kreise des Bundeslands: mittlere Hälfte"; LAB_M <- "Übrige Kreise des Bundeslands: Median"
p43 <- ggplot(mapping = aes(week)) +
  geom_ribbon(data = bd, aes(ymin = q25, ymax = q75, fill = LAB_B), alpha = .9) +
  geom_line(data = bd, aes(y = med, linetype = LAB_M), colour = "grey40", linewidth = .4) +
  geom_line(data = dk, aes(y = inz, colour = richtung), linewidth = .8) +
  facet_wrap(~ lab, scales = "free", ncol = 4) +
  scale_fill_manual(NULL, values = setNames("grey88", LAB_B)) +
  scale_linetype_manual(NULL, values = setNames("dashed", LAB_M)) +
  scale_colour_manual("Kreis, in A1 auffällig:", values = c(hoch = "#D55E00", niedrig = "#0072B2", gemischt = "#009E73"),
                      labels = c(hoch = "zu hoch", niedrig = "zu niedrig", gemischt = "gemischt")) +
  scale_x_date(date_labels = "%b %y", breaks = scales::breaks_pretty(3)) +
  scale_y_continuous(labels = lab_de, limits = c(0, NA)) +
  guides(colour = guide_legend(order = 1), linetype = guide_legend(order = 2), fill = guide_legend(order = 3)) +
  labs(x = NULL, y = "Fälle je 100.000 und Woche (alle Altersgruppen)",
       title = "Ausbruch, Niveau oder Meldelücke? Wochenverlauf der Kern-Kreise",
       subtitle = "Kreise mit mindestens 3 auffälligen Altersgruppen in der Welle, gegen die übrigen Kreise desselben Bundeslands",
       caption = "Fälle einschließlich der proportional verteilten Fälle ohne Altersangabe. Eigene y-Achse je Feld.") +
  theme_proj() + theme(strip.text = element_text(size = 10), legend.box = "horizontal")
save_fig(p43, "fig43_a1_ausreisser_verlauf.png", 12.5, 8.6)
cat("\nAbbildungen gespeichert.\n")
