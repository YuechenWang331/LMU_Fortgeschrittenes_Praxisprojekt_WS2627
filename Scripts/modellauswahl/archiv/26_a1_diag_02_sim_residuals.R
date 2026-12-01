# Task 01, Schritt 2: Simulationsbasierte (skalierte) Residuen fuer A1, Algorithmus wie DHARMa.
#
# DHARMa ist in dieser R-Umgebung NICHT installiert (geprueft 30.11.2026; R 4.5.1, glmmTMB 1.1.15.2). Statt das Paket
# nachzuinstallieren, wird der DHARMa-Algorithmus hier offen nachgebaut (ca. 30 Zeilen), damit jede Einstellung sichtbar ist:
#   - NSIM Datensaetze aus dem angepassten A1 simulieren (Parameter fest, KEINE Neuanpassung)
#   - skaliertes Residuum je Zeile = randomisierter PIT-Wert wie DHARMa (method "PIT", integerResponse):
#       lo = Anteil simulierter Werte < y, hi = Anteil <= y, Residuum ~ U(lo, hi); bei richtigem Modell ~ U(0, 1)
#   - Tests je Welle (alle 2800 Zeilen) und je Welle x Altersgruppe (400 Kreise):
#       Uniformitaet (Kolmogorov-Smirnov), Dispersion (simulationsbasiert, s.u.), Ausreisser (Residuum 0 oder 1,
#       Binomialtest gegen 2/(NSIM+1)), Nullen (Zahl der Fallzahlen 0 gegen die simulierte Verteilung)
# Zwei Varianten:
#   "unbedingt": u_k ~ N(0,1) je Simulation neu gezogen -> prueft das ganze hierarchische Modell (Rang-1-Faktor + NB2).
#                Residuen derselben Kreise sind dann korreliert (gemeinsames u_k); Tests ueber alle 2800 Zeilen sind
#                deshalb nur naeherungsweise, die Tests je Altersgruppe (400 unabhaengige Kreise) nicht betroffen.
#   "bedingt":   u_k fest auf dem bedingten Modus -> prueft nur die NB2-Verteilung gegeben die geschaetzten u_k.
#                Weil u_k aus denselben Daten geschaetzt ist, sind die beobachteten Residuen hier systematisch zu
#                "gut" (Ueberanpassung); Unterdispersion in dieser Variante ist allein KEIN Beleg gegen A1.
#                (Dafuer: parametrischer Bootstrap mit Neuanpassung, 26_a1_diag_03_bootstrap.R.)
# Dispersionstest: T(y) = sum_i (y_i - m_i)^2 / v_i mit m_i, v_i = Mittel und Varianz der Simulationen in Zeile i
#   ("Pearson-Statistik mit simulierten Momenten"); Verhaeltnis T(y_beob) / Mittel T(y_sim), zweiseitiger p-Wert aus den
#   Simulationen. Zusaetzlich die DHARMa-Standardstatistik var(y - m) (ungewichtet, von grossen Kreisen dominiert).
# Nicht ganzzahlige beobachtete Fallzahlen (verteilte Faelle ohne Alter; ca. 30 % der Zeilen, im Mittel 0,04-0,09 Faelle
#   Abweichung): der PIT braucht ganzzahlige Werte -> Hauptvariante mit round(y); Sensitivitaet mit floor(y) und
#   ceiling(y) (Anteil geaenderter Residuen, Teststatistiken).
# Umgebungsvariablen: A1D_NSIM (Standard 1000; Pilot z.B. 100), A1D_CORES (Standard 8).
# Braucht: data_processed/modellauswahl/a1diag/a1_fits.rds (26_a1_diag_01_reproduce.R)
# Ausgabe: results/modellauswahl/tables/a1diag_simres_tests.csv, a1diag_simres_rundung.csv;
#          data_processed/modellauswahl/a1diag/simres_residuals.rds (Residuen je Zeile fuer die Abbildungen)

source("Scripts/modellauswahl/archiv/26_a1_diag_00_funs.R")
library(parallel)
NSIM <- as.integer(Sys.getenv("A1D_NSIM", "1000"))
CORES <- as.integer(Sys.getenv("A1D_CORES", "8"))
FITS <- readRDS(file.path(A1D_DIR, "a1_fits.rds"))

p_two <- function(tobs, tsim) min(1, 2 * min(mean(c(tsim, tobs) >= tobs), mean(c(tsim, tobs) <= tobs)))

tests_one <- function(res, y, S, idx, label) {
  n <- length(idx); Si <- S[idx, , drop = FALSE]; yi <- y[idx]; ri <- res[idx]
  m <- rowMeans(Si); v <- pmax(apply(Si, 1, var), 1e-8)
  Tp <- function(z) sum((z - m)^2 / v); Td <- function(z) var(z - m)
  tp_obs <- Tp(yi); tp_sim <- apply(Si, 2, Tp); td_obs <- Td(yi); td_sim <- apply(Si, 2, Td)
  n_out <- sum(ri == 0 | ri == 1)
  z_obs <- sum(yi == 0); z_sim <- colSums(Si == 0)
  data.table(ebene = label, n = n,
             ks_D = unname(ks.test(ri, "punif")$statistic), ks_p = suppressWarnings(ks.test(ri, "punif")$p.value),
             res_median = median(ri), res_q25 = unname(quantile(ri, .25)), res_q75 = unname(quantile(ri, .75)),
             anteil_unter_05 = mean(ri < .05), anteil_ueber_95 = mean(ri > .95),
             disp_ratio = tp_obs / mean(tp_sim), disp_p = p_two(tp_obs, tp_sim),
             disp_dharma_ratio = td_obs / mean(td_sim), disp_dharma_p = p_two(td_obs, td_sim),
             n_ausreisser = n_out, erwartet_ausreisser = n * 2 / (NSIM + 1),
             ausreisser_p = binom.test(n_out, n, 2 / (NSIM + 1))$p.value,
             nullen_beob = z_obs, nullen_sim_mittel = mean(z_sim),
             nullen_p = if (z_obs == 0 && all(z_sim == 0)) NA_real_ else p_two(z_obs, z_sim))
}

one_wave <- function(w) {
  x <- FITS[[w]]; wi <- match(w, WAVES); yr <- round(x$y)
  out <- list(); resid <- list(); rnd <- list()
  for (cond in c(FALSE, TRUE)) {
    var <- if (cond) "bedingt" else "unbedingt"
    set.seed(30000 + 100 * wi + cond)
    S <- replicate(NSIM, sim_a1(x, conditional = cond))
    set.seed(40000 + 100 * wi + cond)
    U <- runif(length(yr))                                    # dieselbe Randomisierung fuer round/floor/ceiling
    pit_u <- function(yy) { lo <- rowMeans(S < yy); hi <- rowMeans(S <= yy); lo + (hi - lo) * U }
    res <- pit_u(yr); res_f <- pit_u(floor(x$y)); res_c <- pit_u(ceiling(x$y))
    tt <- rbind(tests_one(res, yr, S, seq_along(yr), "alle"),
                rbindlist(lapply(seq_len(G), function(a) tests_one(res, yr, S, which(x$grp == a), x$lev[a]))))
    out[[var]] <- tt[, `:=`(wave = w, variante = var, nsim = NSIM)]
    # Sensitivitaet Rundung: floor/ceiling statt round
    rnd[[var]] <- rbindlist(lapply(list(floor = res_f, ceiling = res_c), function(rr) {
      data.table(anteil_geaendert = mean(abs(rr - res) > 1e-12), max_abs_diff = max(abs(rr - res)),
                 ks_D = unname(ks.test(rr, "punif")$statistic),
                 ks_D_4059 = unname(ks.test(rr[x$grp == 4], "punif")$statistic))
    }), idcol = "rundung")[, `:=`(wave = w, variante = var, ks_D_round = tt[ebene == "alle", ks_D],
                                   ks_D_4059_round = tt[ebene == "40-59", ks_D])]
    resid[[var]] <- data.table(wave = w, variante = var, ags = x$ags[x$kidx], grp = factor(x$lev[x$grp], x$lev),
                               y = x$y, pred_f = exp(x$eta_f), pred_c = exp(x$eta_c), res = res)
  }
  cat(w, "fertig\n")
  list(tests = rbindlist(out), resid = rbindlist(resid), rnd = rbindlist(rnd))
}

t0 <- Sys.time()
RES <- mclapply(WAVES, one_wave, mc.cores = min(CORES, length(WAVES)), mc.preschedule = FALSE)
bad <- vapply(RES, inherits, NA, "try-error"); if (any(bad)) stop(RES[bad][[1]])
tests <- rbindlist(lapply(RES, `[[`, "tests")); resid <- rbindlist(lapply(RES, `[[`, "resid")); rnd <- rbindlist(lapply(RES, `[[`, "rnd"))
setcolorder(tests, c("wave", "variante", "ebene", "nsim"))
fwrite(tests, A1D_TAB("simres_tests.csv")); fwrite(rnd, A1D_TAB("simres_rundung.csv"))
saveRDS(resid, file.path(A1D_DIR, "simres_residuals.rds"))
cat(sprintf("NSIM = %d, Laufzeit %.0f s\n", NSIM, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
f <- function(v) signif(v, 2)
for (var in c("unbedingt", "bedingt")) {
  cat("\n== Variante:", var, "==\n")
  print(dcast(tests[variante == var], ebene ~ wave, value.var = "disp_ratio", fun.aggregate = function(v) round(v, 2))[match(c("alle", GR_COARSE), ebene)])
  print(dcast(tests[variante == var], ebene ~ wave, value.var = "ks_p", fun.aggregate = function(v) signif(v, 2))[match(c("alle", GR_COARSE), ebene)])
}
cat("\n== Rundung ==\n"); print(rnd[, lapply(.SD, f), by = .(wave, variante, rundung), .SDcols = is.numeric])
