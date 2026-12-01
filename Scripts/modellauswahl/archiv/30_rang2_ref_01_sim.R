# Rang 2 mit eigener Simulationsreferenz (01.12.2026), Schritt 1: Simulation.
#
# Frage (offen aus Task 01, A1_Simulationsbasierte_Residualdiagnostik.md, 9.2 Punkt 1): Bildet Rang 2 (A1 mit zwei
# Kreis-Faktoren, Skript 25) die Abhaengigkeit zwischen den Altersgruppen eines Kreises ab? Nach A1 liegen 126 von 168
# Residualkorrelationen (Paar x Welle) ausserhalb dessen, was A1 selbst erzeugt. Bedingte Residuen sind auch bei richtigem
# Modell nicht unkorreliert; deshalb braucht Rang 2 eine eigene Referenz aus Simulation und Neuanpassung.
#
# 1. Setup je Welle (data_processed/modellauswahl/rang2ref/setup.rds): Rang 2 mit dem in 25 gewaehlten Startwert
#    (Kontrolle der Loglikelihood gegen rank2_starts.csv); beobachtete Kennzahlen; Wahrheit = angepasstes Rang 2
#    (truth_h0(..., h0 = FALSE): Kreistyp-Effekte wie geschaetzt)
# 2. Je Welle und Replikation r:
#    - Seed 40261201 + 100000 * (Nummer der Welle) + r; Kreis-Effekte ~ N(0, L L'); Fallzahlen ~ NB2
#    - Rang 2 neu anpassen mit zwei Startwerten: (a) Ladungen der beobachteten Anpassung, (b) glmmTMB-Standard; gewaehlt
#      wird wie in 25 die Loesung mit der hoechsten Loglikelihood unter denen mit Konvergenz und positiv definiter
#      Hessematrix (2 statt 5 Starts, aus Zeitgruenden; die Loglikelihood beider Starts wird gespeichert)
#    - Kennzahlen wie bei den echten Daten: Korrelation der bedingten Pearson-Residuen zwischen den Altersgruppen eines
#      Kreises (21 Paare), Pearson-Dispersion je Altersgruppe (Definition aus 22), dazu der Wald-Test der 18 Kreistyp-
#      Kontraste gegen ihre wahren Werte (prueft, ob der Rang-2-Test selbst kalibriert ist)
# Fortsetzbar: data_processed/modellauswahl/rang2ref/sim/sim_<Welle>.rds
# Umgebungsvariablen: R2R_B (Standard 100), R2R_CORES (Standard 8), R2R_WAVES, R2R_CHUNK (Standard 2 * Kerne)
# Laufzeit: je Replikation zwei Rang-2-Anpassungen, ca. 20-60 s
# Braucht: wie 29_kalib_01_sim.R; rank2_starts.csv (25)
# Ausgabe: rang2ref/setup.rds, rang2ref/sim/sim_*.rds; Auswertung in 30_rang2_ref_02_auswertung.R

source("Scripts/modellauswahl/archiv/29_kalib_00_funs.R")
library(parallel)
B <- as.integer(Sys.getenv("R2R_B", "100"))
CORES <- as.integer(Sys.getenv("R2R_CORES", "8"))
CHUNK <- as.integer(Sys.getenv("R2R_CHUNK", 2 * CORES))
RUN_WAVES <- strsplit(Sys.getenv("R2R_WAVES", paste(WAVES, collapse = ",")), ",")[[1]]
R2R_DIR <- file.path(DIR_CLEAN, "rang2ref"); SIM_DIR <- file.path(R2R_DIR, "sim")
dir.create(SIM_DIR, showWarnings = FALSE, recursive = TRUE)
D <- a1_data()
stamp <- function() format(Sys.time(), "%H:%M:%S")
pdisp <- function(m, d) { r <- residuals(m, type = "pearson"); setNames(as.vector(tapply(r^2, d$grp, mean)), GR_COARSE) }
th_par <- function(m) unname(m$fit$par[names(m$fit$par) == "theta"])

# ---- 1. Setup -----------------------------------------------------------------------------------------------------
setup_file <- file.path(R2R_DIR, "setup.rds")
if (!file.exists(setup_file)) {
  cat(stamp(), "Setup: Rang 2 auf den beobachteten Daten ...\n")
  st_all <- fread(file.path(DIR_TAB, "rank2_starts.csv"))[gewaehlt == TRUE]
  setup <- mclapply(WAVES, function(w) {
    d <- D[[w]]; st <- st_all[wave == w]
    r2 <- fit_r2(d, r2_start(st$start))
    if (!fit_ok(r2) || abs(as.numeric(logLik(r2)) - st$logLik) > 1e-3) stop(w, ": Rang 2 reproduziert rank2_starts.csv nicht")
    list(wave = w, start = st$start, theta_start = th_par(r2), logLik = as.numeric(logLik(r2)),
         theta_fix = attr(r2, "theta_fix"), rcor = resid_cor_vec(r2, d), pdisp = pdisp(r2, d),
         truth = truth_h0(r2, d, h0 = FALSE))
  }, mc.cores = min(CORES, length(WAVES)), mc.preschedule = FALSE)
  err <- vapply(setup, function(x) inherits(x, "try-error"), TRUE)
  if (any(err)) stop("Setup fehlgeschlagen: ", paste(unlist(setup[err]), collapse = " | "))
  names(setup) <- WAVES
  saveRDS(setup, setup_file)
}
SETUP <- readRDS(setup_file)

# ---- 2. Replikationen ---------------------------------------------------------------------------------------------
r2r_seed <- function(w, r) 40261201L + 100000L * match(w, WAVES) + as.integer(r)
one_rep <- function(w, r) {
  t0 <- Sys.time(); s <- SETUP[[w]]; tr <- s$truth; d <- D[[w]]
  set.seed(r2r_seed(w, r)); d$cases <- sim_h0(tr)
  cand <- list(beob = tryCatch(fit_r2(d, s$theta_start), error = function(e) NULL),
               standard = tryCatch(fit_r2(d), error = function(e) NULL))
  ok <- vapply(cand, fit_ok, TRUE)
  ll <- vapply(cand, function(m) if (is.null(m)) NA_real_ else as.numeric(logLik(m)), 0)
  out <- list(wave = w, rep = r, seed = r2r_seed(w, r), ok = any(ok), ll_beob = ll[["beob"]], ll_standard = ll[["standard"]],
              ok_beob = ok[["beob"]], ok_standard = ok[["standard"]])
  if (!any(ok)) return(c(out, list(secs = as.numeric(difftime(Sys.time(), t0, units = "secs")))))
  best <- names(cand)[ok][which.max(ll[ok])]; m <- cand[[best]]
  k <- kt_part(m)
  c(out, list(gewaehlt = best, theta_fix = attr(m, "theta_fix"), rcor = resid_cor_vec(m, d), pdisp = pdisp(m, d),
              wald_zentriert = wald_kt(k$b - tr$b_kt, k$V), b = k$b, se = sqrt(diag(k$V)),
              secs = as.numeric(difftime(Sys.time(), t0, units = "secs"))))
}

for (w in RUN_WAVES) {
  f <- file.path(SIM_DIR, sprintf("sim_%s.rds", w))
  res <- if (file.exists(f)) readRDS(f) else list()
  todo <- setdiff(seq_len(B), vapply(res, `[[`, 0L, "rep"))
  if (!length(todo)) { cat(stamp(), w, ": fertig (", length(res), ")\n"); next }
  cat(stamp(), w, ":", length(todo), "Replikationen offen\n")
  for (ch in split(todo, ceiling(seq_along(todo) / CHUNK))) {
    new <- mclapply(ch, function(r) tryCatch(one_rep(w, r), error = function(e)
      list(wave = w, rep = r, ok = FALSE, status = paste("Fehler:", conditionMessage(e)))),
      mc.cores = CORES, mc.preschedule = FALSE)
    bad <- vapply(new, function(x) inherits(x, "try-error"), TRUE)
    if (any(bad)) new[bad] <- lapply(which(bad), function(i) list(wave = w, rep = ch[i], ok = FALSE, status = "Prozessfehler"))
    res <- c(res, new); saveRDS(res, f)
    okv <- vapply(res, function(x) isTRUE(x$ok), TRUE)
    diff_ll <- vapply(res[okv], function(x) abs(x$ll_beob - x$ll_standard), 0)
    cat(sprintf("%s   %s: %d/%d ok | Starts uneinig (|dlogLik| > 0,1): %d | %.0f s je Replikation\n", stamp(), w,
                sum(okv), length(res), sum(diff_ll > .1, na.rm = TRUE),
                mean(vapply(new, function(x) if (is.null(x$secs)) NA_real_ else x$secs, 0), na.rm = TRUE)))
  }
}
cat(stamp(), "fertig\n")
