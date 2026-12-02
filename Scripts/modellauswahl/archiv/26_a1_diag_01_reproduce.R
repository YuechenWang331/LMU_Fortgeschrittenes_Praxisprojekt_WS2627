# Task 01, Schritt 1: Reproduktion von A1 (22_main_model_tmb.R) und Pruefung der bisherigen Diagnostik.
#
# - passt A1 je Welle exakt wie in 22 neu an (main_models.rds enthaelt keine Modellobjekte, nur Tabellen)
# - vergleicht theta, Kreis-SD, Pearson-Dispersion und Kreistyp-Koeffizienten mit a1faktor_dispersion.csv/a1faktor_kt_coef.csv
# - prueft die Definition der Pearson-Dispersion (Residuentyp, bedingt auf u_k, Nenner) gegen residuals(m, "pearson")
# - Konvergenz, Gradienten, Hessematrix (freie Anpassung und Anpassung mit Randregel), Neustart von nlminb ab dem Optimum
# - Profil der Loglikelihood in theta(40-59) fuer W4-W6 (Randregel 1e4)
# - Sensitivitaet nicht ganzzahlige Fallzahlen: A1 mit gerundeten Fallzahlen
# - Abgleich der eigenen Simulation (Rang-1-Struktur) mit glmmTMB::simulate (unbedingt) und set_simcodes("fix") (bedingt)
# Laufzeit: ca. 5-8 min mit 8 Kernen (A1D_CORES).
# Ausgabe: data_processed/modellauswahl/a1diag/a1_fits.rds (kompakte Modelle, Grundlage fuer 02-05),
#          results/modellauswahl/tables/a1diag_reproduktion.csv, a1diag_konvergenz.csv, a1diag_theta_profil.csv,
#          a1diag_gerundet.csv, a1diag_simcheck.csv, a1diag_dispersion_beob.csv

source("Scripts/modellauswahl/archiv/26_a1_diag_00_funs.R")
library(parallel)
CORES <- as.integer(Sys.getenv("A1D_CORES", "8"))
D <- a1_data()
PROFILE_THETA <- c(1e3, 3e3, 1e4, 1e5, 1e6)

one_wave <- function(w) {
  d <- D[[w]]; t0 <- Sys.time()
  m <- fit_main(d)
  x <- a1_extract(m, d)
  t_fit <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  # Definition der Pearson-Dispersion pruefen
  r_glmm <- residuals(m, type = "pearson")
  st <- pearson_disp_stats(x)
  u_chk <- u_mode(x$y, x$eta_f, x$lam[x$grp], x$theta[x$grp], x$kidx, u0 = x$u)
  # Hessematrix: Eigenwerte = Kehrwerte der Eigenwerte von cov.fixed
  ev <- eigen(m$sdr$cov.fixed, symmetric = TRUE, only.values = TRUE)$values
  # Restgradient: nlminb ab dem Optimum mit strenger Toleranz neu starten (aendert sich etwas?)
  p0 <- m$fit$par; f0 <- m$fit$objective
  rs <- nlminb(p0, m$obj$fn, m$obj$gr, control = list(iter.max = 2000, eval.max = 4000, rel.tol = 1e-14))
  ikt <- grep("^grp.+:kt", names(fixef(m)$cond))
  restart <- list(d_obj = f0 - rs$objective, max_abs_dpar = max(abs(rs$par - p0)),
                  max_abs_dkt = max(abs(rs$par[names(rs$par) == "beta"][ikt] - p0[names(p0) == "beta"][ikt])),
                  max_grad_after = max(abs(m$obj$gr(rs$par))))
  m$obj$fn(p0)    # interne Zustaende des TMB-Objekts auf das urspruengliche Optimum zuruecksetzen
  conv <- data.table(wave = w, fit_seconds = t_fit,
    free_conv = x$free$conv, free_pdHess = x$free$pdHess, free_max_grad = x$free$max_grad, free_logLik = x$free$logLik,
    free_theta_4059 = x$free$theta[["40-59"]], free_theta_max_grp = names(which.max(x$free$theta)),
    theta_fix = x$theta_fix, conv = x$conv, message = m$fit$message, pdHess = x$pdHess, max_grad = x$max_grad,
    logLik = x$logLik, hess_min_eig = 1 / max(ev), hess_cond = max(ev) / min(ev), n_par_fixed = length(ev),
    max_abs_diff_resid = max(abs(r_glmm - st$r_c)), max_abs_diff_u = max(abs(u_chk - x$u)), rank1_err = x$rank1_err,
    restart_d_negloglik = restart$d_obj, restart_max_abs_dpar = restart$max_abs_dpar,
    restart_max_abs_dkt = restart$max_abs_dkt, restart_max_grad = restart$max_grad_after)
  # Profil theta(40-59) in W4-W6 (alle anderen theta frei)
  prof <- NULL
  if (w %in% c("W4", "W5", "W6")) {
    i <- match("40-59", levels(d$grp))
    prof <- rbindlist(lapply(PROFILE_THETA, function(tv) {
      st0 <- log(x$theta); st0[i] <- log(tv)
      mp <- fit_tmb(~ 0 + grp, d, start = list(betadisp = unname(st0)),
                    map = list(betadisp = factor(ifelse(seq_len(G) == i, NA, seq_len(G)))))
      xp <- a1_extract(mp, d); sp <- pearson_disp_stats(xp)$grp
      b <- fixef(mp)$cond; kt <- grep("^grp.+:kt", names(b))
      data.table(wave = w, theta_4059 = tv, logLik = xp$logLik, conv = xp$conv, pdHess = xp$pdHess,
                 disp_c_4059 = sp[grp == "40-59", disp_c], lam_4059 = xp$lam[["40-59"]],
                 max_abs_dkt = max(abs(b[kt] - x$beta[kt])))
    }))
  }
  # Sensitivitaet: gerundete Fallzahlen
  dr <- d; dr$cases <- round(d$cases)
  mr <- fit_main(dr); xr <- a1_extract(mr, dr); sr <- pearson_disp_stats(xr)$grp
  b <- x$beta; kt <- grep("^grp.+:kt", names(b))
  rnd <- data.table(wave = w, grp = sr$grp, disp_c_round = sr$disp_c, theta_round = sr$theta,
                    conv_round = xr$conv, pdHess_round = xr$pdHess, theta_fix_round = xr$theta_fix,
                    max_abs_dkt_round = max(abs(xr$beta[kt] - b[kt])))
  # Simulation: glmmTMB vs. eigene Funktion (Mittel und Varianz je Zeile, 300 Simulationen)
  NS <- 300
  set.seed(1000 + match(w, WAVES)); s_tmb_u <- as.matrix(simulate(m, nsim = NS))
  set.seed(2000 + match(w, WAVES)); s_own_u <- replicate(NS, sim_a1(x, conditional = FALSE))
  mc <- m; set_simcodes(mc$obj, val = "fix")
  set.seed(3000 + match(w, WAVES)); s_tmb_c <- as.matrix(simulate(mc, nsim = NS))
  set.seed(4000 + match(w, WAVES)); s_own_c <- replicate(NS, sim_a1(x, conditional = TRUE))
  # theoretische Momente
  mu_c <- exp(x$eta_c); v_c <- mu_c + mu_c^2 / x$theta[x$grp]
  la <- x$lam[x$grp]; m1 <- exp(x$eta_f + la^2 / 2); m2 <- exp(2 * x$eta_f + 2 * la^2)
  v_m <- m1 + m2 * (1 + 1 / x$theta[x$grp]) - m1^2
  simchk <- rbindlist(list(
    data.table(variante = "unbedingt", quelle = c("glmmTMB::simulate", "eigene sim_a1"),
               mean_ratio_med = c(median(rowMeans(s_tmb_u) / m1), median(rowMeans(s_own_u) / m1)),
               var_ratio_med = c(median(apply(s_tmb_u, 1, var) / v_m), median(apply(s_own_u, 1, var) / v_m))),
    data.table(variante = "bedingt (u_k fest)", quelle = c("glmmTMB set_simcodes('fix')", "eigene sim_a1"),
               mean_ratio_med = c(median(rowMeans(s_tmb_c) / mu_c), median(rowMeans(s_own_c) / mu_c)),
               var_ratio_med = c(median(apply(s_tmb_c, 1, var) / v_c), median(apply(s_own_c, 1, var) / v_c)))))
  # Kreis-Korrelation in den unbedingten Simulationen: Korrelation von log((y+0.5)/mu) zwischen 18-39 und 40-59
  lr <- function(S) { z <- log((S + 0.5) / m1); a <- x$grp == 3; b2 <- x$grp == 4
    mean(vapply(seq_len(ncol(S)), function(j) cor(z[a, j], z[b2, j]), 0)) }
  simchk[, cor_1839_4059 := c(lr(s_tmb_u), lr(s_own_u), NA, NA)]
  simchk[, wave := w]
  cat(sprintf("%s fertig (%.0f s)\n", w, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  list(x = x, stats = st$grp[, wave := w], conv = conv, prof = prof, rnd = rnd, simchk = simchk,
       kt = data.table(wave = w, coef = names(b)[kt], est = unname(b[kt]), se = unname(sqrt(diag(vcov(m)$cond))[kt])))
}

RES <- mclapply(WAVES, one_wave, mc.cores = min(CORES, length(WAVES)), mc.preschedule = FALSE)
names(RES) <- WAVES
bad <- vapply(RES, inherits, NA, "try-error"); if (any(bad)) stop("Fehler in ", paste(WAVES[bad], collapse = ", "), ": ", RES[bad][[1]])

fits <- lapply(RES, `[[`, "x")
saveRDS(fits, file.path(A1D_DIR, "a1_fits.rds"))
stats <- rbindlist(lapply(RES, `[[`, "stats")); conv <- rbindlist(lapply(RES, `[[`, "conv"))
prof <- rbindlist(lapply(RES, `[[`, "prof")); rnd <- rbindlist(lapply(RES, `[[`, "rnd"))
simchk <- rbindlist(lapply(RES, `[[`, "simchk")); kt <- rbindlist(lapply(RES, `[[`, "kt"))

# ---- Vergleich mit den gespeicherten Tabellen aus 22 ----------------------------------------
old <- fread(file.path(DIR_TAB, "a1faktor_dispersion.csv"))
rep <- merge(old, stats[, .(wave, grp = as.character(grp), theta_neu = theta, sd_kreis_neu = abs(lam),
                            pearson_disp_neu = disp_c, n_abs3_neu = n_abs3)], by = c("wave", "grp"))
rep[, `:=`(d_pearson = pearson_disp_neu - pearson_disp, rel_d_theta = theta_neu / theta - 1, d_sd_kreis = sd_kreis_neu - sd_kreis)]
oldkt <- fread(file.path(DIR_TAB, "a1faktor_kt_coef.csv"))
kt[, `:=`(grp = sub("^grp(.+):kt.*$", "\\1", coef),
          term = c(ktT2_staedtisch = "T2", ktT3_laendl_Verdichtung = "T3", ktT4_duenn_besiedelt = "T4")[sub("^grp.+:(kt.*)$", "\\1", coef)])]
ktc <- merge(oldkt[, .(wave, grp, term, est_alt = est, se_alt = se)], kt[, .(wave, grp, term, est, se)], by = c("wave", "grp", "term"))
fwrite(rep, A1D_TAB("reproduktion.csv")); fwrite(conv, A1D_TAB("konvergenz.csv")); fwrite(prof, A1D_TAB("theta_profil.csv"))
fwrite(merge(rnd, stats[, .(wave, grp, disp_c)], by = c("wave", "grp")), A1D_TAB("gerundet.csv"))
fwrite(simchk, A1D_TAB("simcheck.csv"))
fwrite(stats, A1D_TAB("dispersion_beob.csv"))

cat("\n== Reproduktion a1faktor_dispersion.csv ==\n")
cat(sprintf("max |Delta Pearson-Dispersion| = %.2e | max |rel. Delta theta| = %.2e | max |Delta SD Kreis| = %.2e | n_abs3 gleich: %s\n",
            max(abs(rep$d_pearson)), max(abs(rep$rel_d_theta)), max(abs(rep$d_sd_kreis)), all(rep$n_abs3 == rep$n_abs3_neu)))
cat(sprintf("Kreistyp-Koeffizienten: max |Delta est| = %.2e, max |Delta se| = %.2e (n = %d)\n",
            ktc[, max(abs(est - est_alt))], ktc[, max(abs(se - se_alt))], nrow(ktc)))
print(dcast(stats, grp ~ wave, value.var = "disp_c", fun.aggregate = function(v) round(v, 2)))
cat("\n== Konvergenz ==\n"); print(conv[, .(wave, free_conv, free_pdHess, signif(free_theta_4059, 3), theta_fix, conv, pdHess,
                                          max_grad = signif(max_grad, 2), hess_min_eig = signif(hess_min_eig, 2),
                                          d_resid = signif(max_abs_diff_resid, 2), d_u = signif(max_abs_diff_u, 2), rank1_err = signif(rank1_err, 2))])
cat("\n== Profil theta(40-59) ==\n"); print(prof)
cat("\n== gerundete Fallzahlen ==\n"); print(rnd[grp == "40-59"])
cat("\n== Simulationsabgleich ==\n"); print(simchk)
