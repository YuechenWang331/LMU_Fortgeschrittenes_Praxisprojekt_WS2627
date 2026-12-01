# Kalibrierung des Haupttests von A1 (01.12.2026) – gemeinsame Funktionen.
# Wird von 29_kalib_01_sim.R und 29_kalib_02_auswertung.R geladen (nicht einzeln ausfuehren, nicht Teil von run_all.R).
#
# Frage: Nach A1 korrelieren die Residuen benachbarter Altersgruppen eines Kreises staerker, als A1 selbst erzeugt
# (Task 01, A1_Simulationsbasierte_Residualdiagnostik.md). Haelt der Wald-Test "Kreistyp-Effekt in allen
# Altersgruppen gleich" (df 18 je Welle) trotzdem sein Niveau?
#
# Bausteine:
#   - A1 exakt wie in 22 (fit_main aus 26_a1_diag_00_funs.R, mit Randregel theta <= 1e4)
#   - Rang 2 exakt wie in 25 (gleiche Formel bis auf d = 2, gleiche Randregel), mit dem dort gewaehlten Startwert
#     (rank2_starts.csv, Spalte gewaehlt); die Loglikelihood wird gegen rank2_starts.csv geprueft
#   - "Wahrheit" fuer die Simulation unter H0: angepasstes Modell, aber die Kreistyp-Effekte je Altersgruppe durch ihr
#     ungewichtetes Mittel ueber die 7 Altersgruppen ersetzt (= Niveau, kein Altersmuster; H0 gilt exakt)
#   - Wald-Test wie in 22/25 (Differenzen zur ersten Altersgruppe, 18 Kontraste) mit modellbasierter Kovarianz
#     und mit cluster-robuster Kovarianz (Sandwich, Cluster = Kreis, glmmTMB::estfun, Korrektur K/(K-1))

source("Scripts/modellauswahl/archiv/26_a1_diag_00_funs.R")     # a1_data, fit_main, fit_tmb, fit_ok, CTRL, THETA_MAX, WAVES, G

KAL_DIR <- file.path(DIR_CLEAN, "kalib")
dir.create(KAL_DIR, showWarnings = FALSE, recursive = TRUE)
KAL_TAB <- function(f) file.path(DIR_TAB, paste0("a1kal_", f))
TERMS <- c(ktT2_staedtisch = "T2", ktT3_laendl_Verdichtung = "T3", ktT4_duenn_besiedelt = "T4")
KT_NAMES <- as.vector(outer(paste0("grp", GR_COARSE), names(TERMS), paste, sep = ":"))   # 21 Koeffizienten, Altersgruppe schnell

# ---- Rang 2 wie in 25 ------------------------------------------------------------------------------------------
F_R2 <- cases ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + rr(0 + grp | ags, d = 2) + offset(lpop)
fit_r2 <- function(d, start_theta = NULL) {
  f <- function(...) withCallingHandlers(
    glmmTMB(F_R2, dispformula = ~ 0 + grp, family = nbinom2, data = d, control = CTRL, ...),
    warning = function(w) {
      m <- conditionMessage(w)
      if (grepl("non-integer counts", m) || grepl("non-positive-definite Hessian", m)) invokeRestart("muffleWarning")
    })
  st0 <- if (is.null(start_theta)) list() else list(theta = start_theta)
  m <- if (length(st0)) f(start = st0) else f()
  bd <- m$fit$par[names(m$fit$par) == "betadisp"]
  fix <- bd > log(THETA_MAX)
  if (!isTRUE(m$sdr$pdHess) && !any(fix)) fix <- bd == max(bd)
  if (any(fix)) {
    s <- pmin(bd, log(THETA_MAX)); s[fix] <- log(THETA_MAX)
    m <- f(start = c(st0, list(betadisp = unname(s))), map = list(betadisp = factor(ifelse(fix, NA, seq_along(bd)))))
  }
  attr(m, "theta_fix") <- paste(levels(d$grp)[fix], collapse = ", ")
  m
}
# Startwert der Ladungen wie in 25: Standard (NULL) oder set.seed(s); rnorm(2G - 1, sd = .18); erstes Element .25
r2_start <- function(lbl) {
  if (lbl == "Standard") return(NULL)
  set.seed(as.integer(sub("Seed ", "", lbl))); x <- rnorm(2 * G - 1, sd = .18); x[1] <- .25; x
}

# ---- Wald-Test Kreistyp x Alter ---------------------------------------------------------------------------------
# Kontrastmatrix auf den 21 Kreistyp-Koeffizienten (Reihenfolge KT_NAMES): je Typ Altersgruppe a minus erste Gruppe
L_KT <- local({
  L <- matrix(0, 18, 21); i <- 0
  for (t in seq_along(TERMS)) for (a in 2:G) { i <- i + 1; L[i, (t - 1) * G + a] <- 1; L[i, (t - 1) * G + 1] <- -1 }
  L
})
wald_kt <- function(b_kt, V_kt) {          # b_kt, V_kt in der Reihenfolge KT_NAMES
  cb <- L_KT %*% b_kt
  chi2 <- as.numeric(crossprod(cb, solve(L_KT %*% V_kt %*% t(L_KT), cb)))
  c(chi2 = chi2, p = pchisq(chi2, 18, lower.tail = FALSE))
}
# Cluster-robuste Kovarianz der festen Effekte (Sandwich mit allen geschaetzten Parametern, Cluster = Kreis).
# estfun.glmmTMB berechnet je Kreis den Gradienten der (Laplace-)Loglikelihood; die Kreise sind unabhaengig
# (Zufallseffekte nur je Kreis), die Summe der Kreis-Beitraege muss die Gesamt-Loglikelihood ergeben (glmmTMB prueft das).
robust_vcov_kt <- function(m) {
  sc <- glmmTMB:::estfun.glmmTMB(m, full = TRUE, rawnames = TRUE)
  # Kovarianz der geschaetzten Parameter in der Reihenfolge von fit$par. vcov(m, full = TRUE) enthaelt auch die per
  # Randregel festgehaltenen theta (map) und passt dann nicht zu den Scores; sdr$cov.fixed enthaelt nur geschaetzte.
  Vf <- m$sdr$cov.fixed
  stopifnot(ncol(sc) == ncol(Vf), identical(unname(colnames(sc)), names(m$fit$par)),
            identical(unname(colnames(Vf)), names(m$fit$par)))
  stopifnot(max(abs(Vf[names(m$fit$par) == "beta", names(m$fit$par) == "beta"] - vcov(m)$cond)) < 1e-10)
  K <- nrow(sc)
  Vr <- Vf %*% crossprod(sc) %*% Vf * K / (K - 1)
  ib <- which(names(m$fit$par) == "beta")
  Vr <- Vr[ib, ib]; dimnames(Vr) <- list(names(fixef(m)$cond), names(fixef(m)$cond))
  Vr[KT_NAMES, KT_NAMES]
}
kt_part <- function(m) {
  b <- fixef(m)$cond; V <- vcov(m)$cond
  list(b = b[KT_NAMES], V = V[KT_NAMES, KT_NAMES])
}

# ---- Wahrheit fuer die Simulation unter H0 -----------------------------------------------------------------------
# m = angepasstes Modell (A1 oder Rang 2), d = Daten. Ergebnis: alles, was die Simulation braucht.
#   eta_h0 = feste Effekte + Offset, Kreistyp-Effekte je Altersgruppe durch ihr Mittel ueber die Altersgruppen ersetzt
#   L      = Ladungsmatrix (7 x Rang) mit L %*% t(L) = geschaetzte Kovarianz des Kreis-Effekts
#   h0 = FALSE: Kreistyp-Effekte unveraendert (Simulation aus dem angepassten Modell, z. B. fuer eine Diagnose-Referenz)
truth_h0 <- function(m, d, h0 = TRUE) {
  lev <- levels(d$grp)
  eta_f <- unname(predict(m, type = "link", re.form = NA))
  th <- unname(predict(m, type = "disp")); theta <- setNames(tapply(th, d$grp, `[`, 1), lev)
  S <- VarCorr(m)$cond$ags; stopifnot(identical(sub("^grp", "", rownames(S)), lev))
  e <- eigen(S, symmetric = TRUE); r <- sum(e$values > 1e-8 * e$values[1])
  L <- e$vectors[, seq_len(r), drop = FALSE] %*% diag(sqrt(e$values[seq_len(r)]), r)
  b <- fixef(m)$cond[KT_NAMES]
  bm <- matrix(b, G)                                  # Altersgruppe x Typ
  delta <- sweep(bm, 2, colMeans(bm))                 # Altersmuster (Abweichung vom Mittel ueber die Altersgruppen)
  rownames(delta) <- lev; colnames(delta) <- names(TERMS)
  it <- match(paste0("kt", as.character(d$kt)), names(TERMS))          # NA = Referenz Grossstadt
  dl <- numeric(nrow(d)); j <- which(!is.na(it))
  dl[j] <- delta[cbind(as.integer(d$grp)[j], it[j])]
  if (!h0) dl[] <- 0
  list(eta_h0 = eta_f - dl, theta = theta, L = L, rank = r, grp = as.integer(d$grp), kidx = as.integer(d$ags),
       K = nlevels(d$ags), b_kt = b, niveau = colMeans(bm), logLik = as.numeric(logLik(m)),
       theta_fix = attr(m, "theta_fix"))
}
sim_h0 <- function(tr) {
  U <- matrix(rnorm(tr$K * tr$rank), tr$K)            # Kreis-Faktoren ~ N(0, I)
  B <- U %*% t(tr$L)                                  # Kreis x Altersgruppe
  eta <- tr$eta_h0 + B[cbind(tr$kidx, tr$grp)]
  rnbinom(length(eta), size = tr$theta[tr$grp], mu = exp(eta))
}

# Korrelation der bedingten Pearson-Residuen zwischen den Altersgruppen eines Kreises (21 Paare, wie in 25)
resid_cor_vec <- function(m, d) {
  r <- residuals(m, type = "pearson")
  R <- matrix(r[order(d$grp, d$ags)], ncol = G); C <- cor(R)
  ij <- which(lower.tri(C), arr.ind = TRUE)
  setNames(C[ij], paste(GR_COARSE[ij[, 2]], GR_COARSE[ij[, 1]], sep = "|"))
}
