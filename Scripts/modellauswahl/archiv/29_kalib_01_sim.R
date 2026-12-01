# Kalibrierung des Haupttests von A1 (01.12.2026), Schritt 1: Simulation unter H0.
#
# 1. Einmal je Welle (gespeichert in data_processed/modellauswahl/kalib/setup.rds):
#    - A1 auf den beobachteten Daten (wie 22; Kontrolle gegen a1faktor_tests.csv), Wald-Test modellbasiert und
#      cluster-robust (Sandwich, Cluster = Kreis)
#    - Rang 2 mit dem in 25 gewaehlten Startwert (Kontrolle der Loglikelihood gegen rank2_starts.csv), Wald-Test
#      modellbasiert und cluster-robust
#    - zwei "Wahrheiten" unter H0 (truth_h0): R2H0 = angepasstes Rang 2, A1H0 = angepasstes A1, jeweils mit
#      Kreistyp-Effekten ohne Altersmuster (Mittel ueber die Altersgruppen)
# 2. Je Wahrheit, Welle und Replikation r:
#    - Seed (R2H0: 20261201, A1H0: 30261201) + 100000 * (Nummer der Welle) + r
#    - Kreis-Effekte ~ N(0, L L'), Fallzahlen ~ NB2 mit den angepassten theta (sim_h0)
#    - A1 vollstaendig neu anpassen (fit_main wie 22, mit Randregel)
#    - Wald-Test Kreistyp x Alter (df 18) modellbasiert und cluster-robust; Kreistyp-Koeffizienten und SE;
#      Korrelation der bedingten Pearson-Residuen zwischen den Altersgruppen (21 Paare)
#    Unter R2H0 ist A1 fehlspezifiziert (ein statt zwei Kreis-Faktoren) wie vermutlich bei den echten Daten;
#    A1H0 ist die Kontrolle mit richtig spezifiziertem Modell.
# Fortsetzbar: data_processed/modellauswahl/kalib/sim/sim_<Wahrheit>_<Welle>.rds; ein erneuter Aufruf mit groesserem
# KAL_B rechnet nur die fehlenden Replikationen.
# Umgebungsvariablen: KAL_TRUTHS (Standard "R2H0,A1H0"), KAL_B (Replikationen je Welle, eine Zahl oder je Wahrheit,
#   Standard "200,100"), KAL_CORES (Standard 8), KAL_WAVES (Standard alle), KAL_CHUNK (Standard 2 * Kerne),
#   KAL_ROBUST (1 = robuster Wald-Test auch in den Replikationen, Standard 1)
# Laufzeit: je Replikation ca. 20 s (A1 ca. 9 s, robuste Kovarianz ca. 9 s; W4-W6 mit Randregel laenger)
# Braucht: covid_wave_kreis.rds, waves.rds (01-09), a1faktor_tests.csv (22), rank2_starts.csv (25)
# Ausgabe: data_processed/modellauswahl/kalib/setup.rds, kalib/sim/sim_*.rds; Auswertung in 29_kalib_02_auswertung.R

source("Scripts/modellauswahl/archiv/29_kalib_00_funs.R")
library(parallel)
TRUTHS <- strsplit(Sys.getenv("KAL_TRUTHS", "R2H0,A1H0"), ",")[[1]]
B_ALL <- as.integer(strsplit(Sys.getenv("KAL_B", "200,100"), ",")[[1]])
B_ALL <- setNames(rep_len(B_ALL, length(TRUTHS)), TRUTHS)
CORES <- as.integer(Sys.getenv("KAL_CORES", "8"))
CHUNK <- as.integer(Sys.getenv("KAL_CHUNK", 2 * CORES))
RUN_WAVES <- strsplit(Sys.getenv("KAL_WAVES", paste(WAVES, collapse = ",")), ",")[[1]]
ROBUST <- Sys.getenv("KAL_ROBUST", "1") == "1"
SIM_DIR <- file.path(KAL_DIR, "sim"); dir.create(SIM_DIR, showWarnings = FALSE)
D <- a1_data()
stamp <- function() format(Sys.time(), "%H:%M:%S")

# Warnungen zaehlen statt ausgeben (z. B. aus estfun), Ergebnis als Attribut
with_warn <- function(expr) {
  ws <- character()
  val <- withCallingHandlers(expr, warning = function(w) { ws <<- c(ws, conditionMessage(w)); invokeRestart("muffleWarning") })
  attr(val, "warn") <- ws
  val
}

# ---- 1. Setup je Welle --------------------------------------------------------------------------------------------
setup_file <- file.path(KAL_DIR, "setup.rds")
if (!file.exists(setup_file)) {
  cat(stamp(), "Setup: A1 und Rang 2 auf den beobachteten Daten ...\n")
  st_all <- fread(file.path(DIR_TAB, "rank2_starts.csv"))[gewaehlt == TRUE]
  mt <- fread(file.path(DIR_TAB, "a1faktor_tests.csv"))[test == "alle Typen"]
  setup <- mclapply(WAVES, function(w) {
    t0 <- Sys.time(); d <- D[[w]]
    a1 <- fit_main(d); if (!fit_ok(a1)) stop(w, ": A1 nicht konvergiert")
    k <- kt_part(a1); wm <- wald_kt(k$b, k$V)
    if (abs(wm[["chi2"]] - mt[wave == w, chi2]) > 1e-4) stop(w, ": A1 reproduziert a1faktor_tests.csv nicht")
    Vr <- with_warn(robust_vcov_kt(a1)); wr <- wald_kt(k$b, Vr)
    st <- st_all[wave == w]
    r2 <- fit_r2(d, r2_start(st$start))
    if (!fit_ok(r2) || abs(as.numeric(logLik(r2)) - st$logLik) > 1e-3) stop(w, ": Rang 2 reproduziert rank2_starts.csv nicht")
    k2 <- kt_part(r2); V2r <- with_warn(robust_vcov_kt(r2))
    list(wave = w, secs = as.numeric(difftime(Sys.time(), t0, units = "secs")),
         a1 = list(b = k$b, V = k$V, V_rob = Vr, wald = wm, wald_rob = wr, warn_rob = attr(Vr, "warn"),
                   theta_fix = attr(a1, "theta_fix"), logLik = as.numeric(logLik(a1)), rcor = resid_cor_vec(a1, d)),
         r2 = list(b = k2$b, V = k2$V, V_rob = V2r, wald = wald_kt(k2$b, k2$V), wald_rob = wald_kt(k2$b, V2r),
                   warn_rob = attr(V2r, "warn"), start = st$start, theta_fix = attr(r2, "theta_fix"),
                   logLik = as.numeric(logLik(r2)), rcor = resid_cor_vec(r2, d)),
         truth = list(R2H0 = truth_h0(r2, d), A1H0 = truth_h0(a1, d)))
  }, mc.cores = min(CORES, length(WAVES)), mc.preschedule = FALSE)
  err <- vapply(setup, function(x) inherits(x, "try-error"), TRUE)
  if (any(err)) stop("Setup fehlgeschlagen: ", paste(unlist(setup[err]), collapse = " | "))
  names(setup) <- WAVES
  saveRDS(setup, setup_file)
  for (s in setup) cat(sprintf("  %s: %.0f s | A1 Wald p %.3g, robust %.3g | Rang 2 Wald p %.3g, robust %.3g | Warnungen robust: %d\n",
                               s$wave, s$secs, s$a1$wald[["p"]], s$a1$wald_rob[["p"]], s$r2$wald[["p"]], s$r2$wald_rob[["p"]],
                               length(s$a1$warn_rob) + length(s$r2$warn_rob)))
}
SETUP <- readRDS(setup_file)

# ---- 2. Replikationen ---------------------------------------------------------------------------------------------
kal_seed <- function(truth, w, r) c(R2H0 = 20261201L, A1H0 = 30261201L)[[truth]] + 100000L * match(w, WAVES) + as.integer(r)
NA2 <- c(chi2 = NA_real_, p = NA_real_)

one_rep <- function(truth, w, r) {
  t0 <- Sys.time(); tr <- SETUP[[w]]$truth[[truth]]; d <- D[[w]]
  set.seed(kal_seed(truth, w, r)); d$cases <- sim_h0(tr)
  out <- list(truth = truth, wave = w, rep = r, seed = kal_seed(truth, w, r), ok = FALSE, status = "")
  m <- tryCatch(fit_main(d), error = function(e) e)
  if (inherits(m, "error")) { out$status <- paste("Fehler:", conditionMessage(m)); return(out) }
  ok <- fit_ok(m); k <- kt_part(m)
  wm <- if (ok) wald_kt(k$b, k$V) else NA2
  wr <- NA2; warn <- character()
  if (ok && ROBUST) {
    Vr <- tryCatch(with_warn(robust_vcov_kt(m)), error = function(e) e)
    if (!inherits(Vr, "error")) { wr <- wald_kt(k$b, Vr); warn <- attr(Vr, "warn") } else warn <- conditionMessage(Vr)
  }
  c(out[setdiff(names(out), c("ok", "status"))],
    list(ok = ok, status = if (ok) "ok" else "keine Konvergenz / Hessematrix", conv = m$fit$convergence,
         pdHess = isTRUE(m$sdr$pdHess), theta_fix = attr(m, "theta_fix"), b = k$b, se = sqrt(diag(k$V)),
         chi2 = wm[["chi2"]], p = wm[["p"]], chi2_rob = wr[["chi2"]], p_rob = wr[["p"]], warn_rob = warn,
         rcor = resid_cor_vec(m, d), secs = as.numeric(difftime(Sys.time(), t0, units = "secs"))))
}

for (truth in TRUTHS) for (w in RUN_WAVES) {
  f <- file.path(SIM_DIR, sprintf("sim_%s_%s.rds", truth, w))
  res <- if (file.exists(f)) readRDS(f) else list()
  done <- vapply(res, `[[`, 0L, "rep")
  todo <- setdiff(seq_len(B_ALL[[truth]]), done)
  if (!length(todo)) { cat(stamp(), truth, w, ": fertig (", length(res), ")\n"); next }
  cat(stamp(), truth, w, ":", length(todo), "Replikationen offen\n")
  for (ch in split(todo, ceiling(seq_along(todo) / CHUNK))) {
    new <- mclapply(ch, function(r) tryCatch(one_rep(truth, w, r), error = function(e)
      list(truth = truth, wave = w, rep = r, ok = FALSE, status = paste("Fehler:", conditionMessage(e)))),
      mc.cores = CORES, mc.preschedule = FALSE)
    bad <- vapply(new, function(x) inherits(x, "try-error"), TRUE)
    if (any(bad)) new[bad] <- lapply(which(bad), function(i)
      list(truth = truth, wave = w, rep = ch[i], ok = FALSE, status = paste("Prozessfehler:", as.character(new[[i]]))))
    res <- c(res, new); saveRDS(res, f)
    ok <- vapply(res, function(x) isTRUE(x$ok), TRUE)
    p <- vapply(res[ok], function(x) x$p, 0); pr <- vapply(res[ok], function(x) x$p_rob, 0)
    cat(sprintf("%s   %s %s: %d/%d ok | Ablehnung 5 %%: Modell %.3f, robust %.3f | %.0f s je Replikation\n",
                stamp(), truth, w, sum(ok), length(res), mean(p < .05), mean(pr < .05, na.rm = TRUE),
                mean(vapply(new, function(x) if (is.null(x$secs)) NA_real_ else x$secs, 0), na.rm = TRUE)))
  }
}
cat(stamp(), "fertig\n")
