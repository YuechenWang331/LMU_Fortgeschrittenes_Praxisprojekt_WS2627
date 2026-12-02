# Task 01, Schritt 4: Einfluss der Altersgruppen auf den Kreis-Faktor (explorative Einflussdiagnostik).
#
# Prueft die bisherige Erklaerung "der Kreis-Faktor u_k wird vor allem aus 40-59 geschaetzt, deshalb sind deren
# bedingte Residuen klein" mit drei Groessen:
#   a) Informationsanteil je Altersgruppe am bedingten Modus u_k (Laplace-Naeherung):
#        Information der Gruppe a ueber u_k = lambda_a^2 * w_ka, w_ka = mu_ka * theta_a / (theta_a + mu_ka) (NB2, Log-Link);
#        Anteil = lambda_a^2 w_ka / sum_a' lambda_a'^2 w_ka', gemittelt ueber die 400 Kreise (aus pearson_disp_stats)
#   b) daraus erwartete bedingte Pearson-Dispersion ~ mittleres (1 - h_ka), h_ka = lambda_a^2 w_ka / (1 + sum_a' lambda_a'^2 w_ka')
#      (lineare Naeherung; ohne den Verlust durch die 22 festen Effekte je Altersgruppe)
#   c) Leave-one-age-group-out (LOAO): A1 ohne jeweils eine Altersgruppe neu anpassen (gleiche Formel, 6 Gruppen,
#      gleiche Randregel) und den Kreis-Faktor mit dem des vollen Modells vergleichen (Korrelation, mittlere Aenderung);
#      zusaetzlich: wie gut sagt der ohne Gruppe a geschaetzte Faktor die marginalen Residuen von a vorher?
# LOAO ist explorativ: Ohne eine Gruppe aendern sich auch Ladungen und theta der uebrigen; die Groessen sind Hinweise auf
# Einfluss, keine Tests.
# Laufzeit: ca. 3-5 min (56 Anpassungen, A1D_CORES Kerne).
# Braucht: data_processed/modellauswahl/a1diag/a1_fits.rds (26_a1_diag_01_reproduce.R)
# Ausgabe: results/modellauswahl/tables/a1diag_kreisfaktor_loao.csv, a1diag_info_verteilung.csv;
#          data_processed/modellauswahl/a1diag/loao.rds

source("Scripts/modellauswahl/archiv/26_a1_diag_00_funs.R")
library(parallel)
CORES <- as.integer(Sys.getenv("A1D_CORES", "8"))
D <- a1_data()
FITS <- readRDS(file.path(A1D_DIR, "a1_fits.rds"))

tasks <- CJ(wave = WAVES, drop = GR_COARSE, sorted = FALSE)
one <- function(i) {
  w <- tasks$wave[i]; a <- tasks$drop[i]; x <- FITS[[w]]
  d <- D[[w]]; d <- d[d$grp != a, ]; d$grp <- droplevels(d$grp); d$ags <- droplevels(d$ags)
  m <- tryCatch(fit_main(d), error = function(e) e)
  if (inherits(m, "error")) return(data.table(wave = w, drop = a, ok = FALSE, status = conditionMessage(m)))
  xs <- a1_extract(m, d)
  # Vorzeichen des Faktors an das volle Modell angleichen (Ladungen sind nur bis auf das Vorzeichen bestimmt)
  u_full <- x$u; u_lo <- xs$u
  if (cor(u_full, u_lo) < 0) { u_lo <- -u_lo; xs$lam <- -xs$lam }
  # marginale Residuen der weggelassenen Gruppe (volles Modell, u_k = 0) gegen den ohne sie geschaetzten Faktor
  ia <- which(x$grp == match(a, x$lev)); k <- x$kidx[ia]
  z_a <- log((x$y[ia] + 0.5) / exp(x$eta_f[ia]))          # beobachtete log-Abweichung der Gruppe a vom festen Teil
  data.table(wave = w, drop = a, ok = fit_ok(m), status = if (fit_ok(m)) "ok" else "Konvergenz/Hessematrix",
             theta_fix = xs$theta_fix,
             cor_u = cor(u_full, u_lo), rmsd_u = sqrt(mean((u_full - u_lo)^2)),
             cor_u_full_za = cor(u_full[k], z_a), cor_u_loao_za = cor(u_lo[k], z_a),
             lam_change_max = max(abs(xs$lam - x$lam[names(xs$lam)]) / abs(x$lam[names(xs$lam)])),
             dkt_max = { kt <- grep("^grp.+:kt", names(xs$beta)); max(abs(xs$beta[kt] - x$beta[names(xs$beta)[kt]])) })
}
t0 <- Sys.time()
res <- rbindlist(mclapply(seq_len(nrow(tasks)), one, mc.cores = CORES, mc.preschedule = FALSE), fill = TRUE)
cat(sprintf("LOAO: %d Anpassungen in %.0f s\n", nrow(res), as.numeric(difftime(Sys.time(), t0, units = "secs"))))
fwrite(res, A1D_TAB("kreisfaktor_loao.csv"))
saveRDS(res, file.path(A1D_DIR, "loao.rds"))
print(dcast(res, drop ~ wave, value.var = "cor_u", fun.aggregate = function(v) round(v, 3))[match(GR_COARSE, drop)])
print(dcast(res, drop ~ wave, value.var = "cor_u_loao_za", fun.aggregate = function(v) round(v, 3))[match(GR_COARSE, drop)])
print(res[, .(wave, drop, ok, theta_fix, rmsd_u = round(rmsd_u, 3), lam_change_max = round(lam_change_max, 2), dkt_max = round(dkt_max, 3))])

# Fallzahl- und Informationsverteilung je Altersgruppe (ohne Neuanpassung): Anteil an den Faellen der Welle,
# Median der bedingten Erwartung mu, theta, |Ladung|, Median der Fisher-Information w = mu*theta/(theta+mu),
# lambda^2 * Median(w) und mittlerer Informationsanteil (wie in pearson_disp_stats)
iv <- rbindlist(lapply(WAVES, function(w) {
  x <- FITS[[w]]; mu <- exp(x$eta_c); th <- x$theta[x$grp]
  data.table(wave = w, grp = factor(x$lev[x$grp], x$lev), y = x$y, mu = mu, th = th, lam = abs(x$lam[x$grp]),
             w = mu * th / (th + mu))
}))
iv <- iv[, .(faelle = sum(y), median_mu = median(mu), theta = th[1], lam = lam[1], median_w = median(w)), by = .(wave, grp)]
iv[, `:=`(fall_anteil = faelle / sum(faelle), lam2_median_w = lam^2 * median_w), by = wave]
ish <- rbindlist(lapply(WAVES, function(w) pearson_disp_stats(FITS[[w]])$grp[, .(wave = w, grp, info_share)]))
iv <- merge(iv, ish, by = c("wave", "grp"))
fwrite(iv[, !"faelle"], A1D_TAB("info_verteilung.csv"))
cat("\nFallanteil (%) und Informationsanteil (%) je Altersgruppe:\n")
print(dcast(iv, grp ~ wave, value.var = c("fall_anteil", "info_share"), fun.aggregate = function(v) round(100 * v))[match(GR_COARSE, grp)])
