# Sensitivitaet von A1 gegenueber auffaelligen Kreisen (01.12.2026) – Anpassung.
# Frage (Gesamtbericht 15, Punkt 7): Haengen die Kreistyp-Effekte, der Haupttest (Kreistyp x Alter) und die
# Diagnose von A1 an den Kreisen, die in der simulationsbasierten Residualdiagnostik (Task 01) auffielen?
#
# Auswahl der Kreise (je Welle, aus a1diag_simres_ausreisser.csv, Variante "unbedingt" = ganzes Modell geprueft;
# eine Zeile ist auffaellig, wenn der beobachtete Wert ausserhalb aller 1.000 Simulationen liegt):
#   kern  = Kreise mit mindestens 3 auffaelligen Altersgruppen in der Welle. In W1, W5 und W6 sind das genau die im
#           Gesamtbericht benannten Kreise (Tirschenreuth; Vechta, Borken, Duisburg; Olpe, Eichsfeld), dazu je ein
#           Kreis in W2, W3, W4, W7, W8.
#   alle  = Kreise mit mindestens 1 auffaelligen Zeile in der Welle (3 bis 13 Kreise je Welle).
#   zufall_kern / zufall_alle = Referenz: ebenso viele Kreise zufaellig aus den uebrigen Kreisen der Welle entfernt
#           (ohne Berlin und Hamburg, die allein ein Bundesland bilden), N_RAND Ziehungen je Welle und Groesse.
#           Beantwortet: Aendert das Weglassen GERADE dieser Kreise mehr als das Weglassen beliebiger Kreise?
#   einzeln = jeder Kreis aus "alle" allein entfernt (50 Anpassungen): Welcher einzelne Kreis bewegt den Haupttest?
# Die Auswahl nutzt die Residuen von A1 selbst. Dass Dispersion und Residualkorrelation ohne diese Kreise besser
# aussehen, ist deshalb teilweise zirkulaer; die Frage ist vor allem, ob sich die EFFEKTE und der Haupttest aendern.
#
# A1 exakt wie in 22 (fit_main aus 26_a1_diag_00_funs.R, Randregel theta <= 1e4); nur die Zeilen der entfernten Kreise
# fehlen (alle 7 Altersgruppen eines Kreises). Haupttest wie in 22/29 (18 Kontraste, wald_kt aus 29_kalib_00_funs.R).
#
# Ausgabe: data_processed/modellauswahl/ausreisser/fit_<Variante>_<Welle>_<Ziehung>.rds (kompakt), fortsetzbar
#   (vorhandene Dateien werden uebersprungen; AUS_REFIT=1 erzwingt Neuanpassung).
# Einstellungen: AUS_CORES (Standard 8), AUS_NRAND (Ziehungen je Welle und Groesse, Standard 30).
# Auswertung: 31_ausreisser_02_auswertung.R

source("Scripts/modellauswahl/archiv/29_kalib_00_funs.R")      # a1_data, fit_main, fit_ok, a1_extract, pearson_disp_stats, wald_kt, ...
library(parallel)

AUS_DIR <- file.path(DIR_CLEAN, "ausreisser")
dir.create(AUS_DIR, showWarnings = FALSE, recursive = TRUE)
CORES <- as.integer(Sys.getenv("AUS_CORES", "8"))
N_RAND <- as.integer(Sys.getenv("AUS_NRAND", "30"))
REFIT <- Sys.getenv("AUS_REFIT") == "1"

# ---- 1. Auswahl der Kreise ------------------------------------------------------------------------------------
aus <- fread(file.path(DIR_TAB, "a1diag_simres_ausreisser.csv"), colClasses = list(character = "ags"))
aus <- aus[variante == "unbedingt", .(n_auff = .N), by = .(wave, ags)]
SEL <- list(kern = aus[n_auff >= 3], alle = aus)
BENANNT <- list(W1 = "09377", W5 = c("03460", "05554", "05112"), W6 = c("05966", "16061"))
for (w in names(BENANNT)) stopifnot(setequal(SEL$kern[wave == w, ags], BENANNT[[w]]))   # Kern = benannte Kreise in W1/W5/W6
stopifnot(all(WAVES %in% SEL$kern$wave), all(WAVES %in% SEL$alle$wave))

D <- a1_data()
ALLEIN <- c("11000", "02000")                                      # Berlin, Hamburg: einziger Kreis ihres Bundeslands
stopifnot(all(ALLEIN %in% levels(D$W1$ags)))

jobs <- rbindlist(lapply(WAVES, function(w) {
  wi <- match(w, WAVES); out <- list(data.table(variante = "voll", wave = w, rep = 0L, drop = list(character(0))))
  for (v in names(SEL)) {
    dr <- SEL[[v]][wave == w, ags]
    out[[length(out) + 1]] <- data.table(variante = v, wave = w, rep = 0L, drop = list(dr))
    pool <- setdiff(levels(D[[w]]$ags), c(SEL$alle[wave == w, ags], ALLEIN))
    for (r in seq_len(N_RAND)) {
      set.seed(31000L + 1000L * wi + 100L * match(v, names(SEL)) + r)
      out[[length(out) + 1]] <- data.table(variante = paste0("zufall_", v), wave = w, rep = r, drop = list(sample(pool, length(dr))))
    }
  }
  ea <- SEL$alle[wave == w, ags]
  for (i in seq_along(ea)) out[[length(out) + 1]] <- data.table(variante = "einzeln", wave = w, rep = i, drop = list(ea[i]))
  rbindlist(out)
}))
jobs[, file := file.path(AUS_DIR, sprintf("fit_%s_%s_%02d.rds", variante, wave, rep))]
todo <- if (REFIT) jobs else jobs[!file.exists(file)]
cat(sprintf("%d Anpassungen (%d bereits vorhanden), %d Kerne\n", nrow(todo), nrow(jobs) - nrow(todo), CORES))

# ---- 2. Anpassen und kompakt speichern --------------------------------------------------------------------------
wald_typ <- function(b, V) {          # Haupttest gesamt (18 Kontraste) und je Typ (je 6 Kontraste)
  cb <- L_KT %*% b; VL <- L_KT %*% V %*% t(L_KT)
  one <- function(i) { x <- as.numeric(crossprod(cb[i], solve(VL[i, i], cb[i]))); c(chi2 = x, df = length(i), p = pchisq(x, length(i), lower.tail = FALSE)) }
  rbind(alle = one(1:18), T2 = one(1:6), T3 = one(7:12), T4 = one(13:18))
}
run_job <- function(j) {
  jb <- todo[j]; t0 <- Sys.time()
  res <- tryCatch({
    d <- D[[jb$wave]]
    d <- droplevels(d[!as.character(d$ags) %in% jb$drop[[1]], ])
    stopifnot(nlevels(d$ags) == 400 - length(jb$drop[[1]]), nrow(d) == G * nlevels(d$ags), nlevels(d$kt) == 4)
    m <- fit_main(d)
    x <- a1_extract(m, d); st <- pearson_disp_stats(x); kp <- kt_part(m)
    list(variante = jb$variante, wave = jb$wave, rep = jb$rep, drop = jb$drop[[1]], ok = fit_ok(m),
         conv = x$conv, pdHess = x$pdHess, max_grad = x$max_grad, theta_fix = x$theta_fix, logLik = x$logLik,
         b_kt = kp$b, se_kt = sqrt(diag(kp$V)), wald = wald_typ(kp$b, kp$V),
         theta = x$theta, lam = x$lam, disp = st$grp[, .(grp, disp_c)], rcor = st$rcor,
         u = if (jb$rep == 0L) setNames(x$u, x$ags) else NULL,
         secs = as.numeric(difftime(Sys.time(), t0, units = "secs")))
  }, error = function(e) list(variante = jb$variante, wave = jb$wave, rep = jb$rep, drop = jb$drop[[1]], ok = FALSE,
                              error = conditionMessage(e)))
  saveRDS(res, jb$file)
  sprintf("%s %s %02d: %s (%.0f s)", jb$variante, jb$wave, jb$rep,
          if (is.null(res$error)) sprintf("ok %s, theta_fix [%s]", res$ok, res$theta_fix) else paste("FEHLER", res$error),
          as.numeric(difftime(Sys.time(), t0, units = "secs")))
}
if (nrow(todo)) {
  t_all <- Sys.time()
  log <- mclapply(seq_len(nrow(todo)), run_job, mc.cores = CORES, mc.preschedule = FALSE)
  bad <- vapply(log, inherits, NA, "try-error")
  cat(unlist(log[!bad]), sep = "\n")
  if (any(bad)) cat(sprintf("%d Prozessfehler\n", sum(bad)))
  cat(sprintf("Gesamtlaufzeit: %.1f min\n", as.numeric(difftime(Sys.time(), t_all, units = "mins"))))
}
