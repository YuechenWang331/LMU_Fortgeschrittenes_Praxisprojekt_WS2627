# Task 01, Schritt 3: Parametrischer Bootstrap mit Neuanpassung von A1 (Referenzverteilung der Pearson-Dispersion).
#
# Je Welle und Replikation r:
#   1. Seed 20261130 + 100000 * (Nummer der Welle) + r (unabhaengig davon, welcher Rechenkern die Replikation rechnet)
#   2. u_k ~ N(0, 1) fuer die 400 Kreise neu ziehen; eta = eta_f + lambda_a * u_k (Rang-1-Struktur, angepasste Ladungen);
#      eta_f = feste Effekte + Offset aus dem angepassten A1 (gleiche Kreise, Kovariaten, Bundeslaender, Offsets)
#   3. Fallzahlen ~ NB2(mu = exp(eta), theta_a) mit den angepassten theta je Altersgruppe
#      (theta(40-59) in W4-W6 = 1e4, wie im angepassten Modell festgehalten)
#   4. A1 vollstaendig neu anpassen: dieselbe Formel, derselbe Optimierer, dieselbe Randregel (fit_main aus 22)
#   5. Kennzahlen wie bei den beobachteten Daten (pearson_disp_stats): Pearson-Dispersion je Altersgruppe (Definition
#      aus 22), dazu marginale und leave-group-out-Dispersion, Informationsanteile, Korrelation u_k mit Residuen,
#      Residualkorrelationen zwischen Altersgruppen, theta, Ladungen.
# Fehlgeschlagene Anpassungen (Fehler, keine Konvergenz, Hessematrix nicht positiv definit nach Randregel) werden
# gezaehlt und mit ihren Kennzahlen (soweit vorhanden) gespeichert, damit die Selektion pruefbar ist.
# Fortsetzbar: Ergebnisse je Welle in data_processed/modellauswahl/a1diag/boot/boot_<Welle>.rds; ein erneuter Aufruf
# mit groesserem A1D_BOOT_B rechnet nur die fehlenden Replikationen (gleiche Seeds -> Pilotlauf ist Teil des Endlaufs).
# Umgebungsvariablen: A1D_BOOT_B (Replikationen je Welle, Standard 200), A1D_CORES (Standard 8),
#                     A1D_WAVES (z.B. "W4,W5"; Standard alle), A1D_CHUNK (Replikationen je Speicherpunkt, Standard 2 * Kerne)
# Laufzeit: ca. 15-40 s je Anpassung (W4-W6 wegen Randregel am laengsten); 8 Wellen x 500 Replikationen mit
#   9 Kernen ca. 3,3 Stunden (Lauf vom 30.11.2026: A1D_BOOT_B=500 A1D_CORES=9 A1D_CHUNK=45, alle 4.000 erfolgreich).
# Braucht: data_processed/modellauswahl/a1diag/a1_fits.rds (26_a1_diag_01_reproduce.R)
# Ausgabe: data_processed/modellauswahl/a1diag/boot/boot_W*.rds; Zusammenfassung mit 26_a1_diag_05_figures.R

source("Scripts/modellauswahl/archiv/26_a1_diag_00_funs.R")
library(parallel)
B <- as.integer(Sys.getenv("A1D_BOOT_B", "200"))
CORES <- as.integer(Sys.getenv("A1D_CORES", "8"))
CHUNK <- as.integer(Sys.getenv("A1D_CHUNK", 2 * CORES))
RUN_WAVES <- strsplit(Sys.getenv("A1D_WAVES", paste(WAVES, collapse = ",")), ",")[[1]]
BOOT_DIR <- file.path(A1D_DIR, "boot"); dir.create(BOOT_DIR, showWarnings = FALSE)
D <- a1_data()
FITS <- readRDS(file.path(A1D_DIR, "a1_fits.rds"))
boot_seed <- function(w, r) 20261130L + 100000L * match(w, WAVES) + as.integer(r)

one_rep <- function(w, r) {
  t0 <- Sys.time()
  x <- FITS[[w]]; d <- D[[w]]
  set.seed(boot_seed(w, r))
  d$cases <- sim_a1(x, conditional = FALSE)
  m <- tryCatch(fit_main(d), error = function(e) e)
  base <- list(wave = w, rep = r, seed = boot_seed(w, r), n_zero = sum(d$cases == 0))
  if (inherits(m, "error"))
    return(c(base, list(ok = FALSE, status = paste("Fehler:", conditionMessage(m)), secs = as.numeric(difftime(Sys.time(), t0, units = "secs")))))
  xs <- tryCatch(a1_extract(m, d), error = function(e) e)
  st <- if (inherits(xs, "error")) xs else tryCatch(pearson_disp_stats(xs), error = function(e) e)
  ok <- fit_ok(m)
  status <- if (ok) "ok" else if (m$fit$convergence != 0) paste("keine Konvergenz:", m$fit$message) else "Hessematrix nicht positiv definit"
  if (inherits(st, "error")) return(c(base, list(ok = FALSE, status = paste("Kennzahlen:", conditionMessage(st)),
                                                 secs = as.numeric(difftime(Sys.time(), t0, units = "secs")))))
  c(base, list(ok = ok, status = status, conv = xs$conv, pdHess = xs$pdHess, max_grad = xs$max_grad,
               theta_fix = xs$theta_fix, free_conv = xs$free$conv, free_pdHess = xs$free$pdHess,
               free_theta = xs$free$theta, logLik = xs$logLik,
               grp = st$grp, all = st$all, rcor = st$rcor, kt = xs$beta[grep("^grp.+:kt", names(xs$beta))],
               secs = as.numeric(difftime(Sys.time(), t0, units = "secs"))))
}

for (w in RUN_WAVES) {
  f <- file.path(BOOT_DIR, paste0("boot_", w, ".rds"))
  have <- if (file.exists(f)) readRDS(f) else list()
  done <- vapply(have, `[[`, 0, "rep")
  todo <- setdiff(seq_len(B), done)
  cat(sprintf("%s: %d vorhanden, %d zu rechnen\n", w, length(done), length(todo)))
  while (length(todo)) {
    batch <- head(todo, CHUNK); t0 <- Sys.time()
    res <- mclapply(batch, function(r) one_rep(w, r), mc.cores = CORES, mc.preschedule = FALSE)
    res <- Map(function(z, r) if (inherits(z, "try-error")) list(wave = w, rep = r, ok = FALSE, status = paste("Prozessfehler:", z)) else z,
               res, batch)
    have <- c(have, res); saveRDS(have, f)
    todo <- setdiff(todo, batch)
    n_ok <- sum(vapply(have, function(z) isTRUE(z$ok), NA))
    cat(sprintf("  %s: Replikation %d-%d in %.0f s | gesamt %d, erfolgreich %d | %s\n", w, min(batch), max(batch),
                as.numeric(difftime(Sys.time(), t0, units = "secs")), length(have), n_ok, format(Sys.time(), "%H:%M")))
  }
}
