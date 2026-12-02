# Task 01 (30.11.2026): Simulationsbasierte Residualdiagnostik des Modellvorschlags A1 – gemeinsame Funktionen.
# Wird von 26_a1_diag_01 ... 26_a1_diag_05 geladen (nicht einzeln ausfuehren, nicht Teil von run_all.R).
#
# A1 wird hier EXAKT wie in 22_main_model_tmb.R angepasst (Daten, Formel, Familie, dispformula, Optimierer,
# Randregel theta <= 1e4). Die Funktionen fit_tmb() und fit_main() sind aus 22 uebernommen; fit_main() merkt sich
# zusaetzlich die Diagnose der freien Anpassung (vor der Randregel).
#
# Bezeichnungen:
#   eta_f  = linearer Praediktor nur mit festen Effekten und Offset (Kreis-Faktor u_k = 0)
#   eta_c  = linearer Praediktor bedingt auf die geschaetzten Kreis-Faktoren (u_k = bedingter Modus)
#   lam    = Ladungen lambda_a des Rang-1-Kreis-Faktors (Vorzeichen so, dass sum(lam) > 0)
#   theta  = NB2-Dispersionsparameter je Altersgruppe (Var = mu + mu^2 / theta)
#   Pearson-Dispersion wie in 22: mean(r^2) je Altersgruppe, r = bedingtes Pearson-Residuum von glmmTMB,
#   Nenner = Zahl der Zeilen (400), KEIN Abzug von Freiheitsgraden.

source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages(library(glmmTMB))

A1D_DIR <- file.path(DIR_CLEAN, "a1diag")              # kompakte Modell- und Simulationsobjekte dieses Tasks
dir.create(A1D_DIR, showWarnings = FALSE, recursive = TRUE)
A1D_TAB <- function(f) file.path(DIR_TAB, paste0("a1diag_", f))

WAVES <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases[type == "Welle", id]
G <- length(GR_COARSE)
P_FIX_PER_GRP <- 22L   # feste Effekte je Altersgruppe: Achsenabschnitt 1 + Kreistyp 3 + Bundesland 15 + Kovariaten 3

# ---- Daten wie in 22 -------------------------------------------------------------------------
a1_data <- function() {
  cv <- model_covariates()
  kw <- merge(readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase %in% WAVES],
              cv[, .(ags, kt, z_sgb2, z_p65, z_ltour)], by = "ags")
  setNames(lapply(WAVES, function(w) {
    d <- as.data.frame(kw[phase == w])
    d$grp <- factor(d$grp, GR_COARSE); d$state <- factor(d$state); d$ags <- factor(d$ags); d$lpop <- log(d$pop_rki)
    d
  }), WAVES)
}

# ---- Modell wie in 22 ------------------------------------------------------------------------
CTRL <- glmmTMBControl(optCtrl = list(iter.max = 5000, eval.max = 10000))
THETA_MAX <- 1e4
F_MAIN <- cases ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + rr(0 + grp | ags, d = 1) + offset(lpop)
fit_tmb <- function(disp, d, ...) withCallingHandlers(
  glmmTMB(F_MAIN, dispformula = disp, family = nbinom2, data = d, control = CTRL, ...),
  warning = function(w) {
    m <- conditionMessage(w)
    if (grepl("non-integer counts", m) || grepl("non-positive-definite Hessian", m)) invokeRestart("muffleWarning")
  })
max_grad <- function(m) tryCatch(max(abs(m$sdr$gradient.fixed)), error = function(e) NA_real_)
# Hauptmodell mit Randregel (identisch zu 22); attr "free" = Diagnose der freien Anpassung vor der Randregel
fit_main <- function(d) {
  m <- fit_tmb(~ 0 + grp, d)
  bd <- m$fit$par[names(m$fit$par) == "betadisp"]
  free <- list(conv = m$fit$convergence, msg = m$fit$message, pdHess = isTRUE(m$sdr$pdHess),
               theta = setNames(exp(unname(bd)), levels(d$grp)), logLik = as.numeric(logLik(m)), max_grad = max_grad(m))
  fix <- bd > log(THETA_MAX)
  if (!isTRUE(m$sdr$pdHess) && !any(fix)) fix <- bd == max(bd)      # sonst die Gruppe mit dem groessten theta
  if (any(fix)) {
    st <- pmin(bd, log(THETA_MAX)); st[fix] <- log(THETA_MAX)
    m <- fit_tmb(~ 0 + grp, d, start = list(betadisp = unname(st)),
                 map = list(betadisp = factor(ifelse(fix, NA, seq_along(bd)))))
  }
  attr(m, "theta_fix") <- paste(levels(d$grp)[fix], collapse = ", ")
  attr(m, "free") <- free
  m
}
fit_ok <- function(m) !is.null(m) && !inherits(m, "error") && m$fit$convergence == 0 && isTRUE(m$sdr$pdHess)

# ---- Kompakte Darstellung eines angepassten Modells ------------------------------------------
# Alles, was fuer Simulation und Residuen gebraucht wird, ohne das (grosse) glmmTMB-Objekt.
a1_extract <- function(m, d) {
  lev <- levels(d$grp)
  eta_c <- unname(predict(m, type = "link"))
  eta_f <- unname(predict(m, type = "link", re.form = NA))
  th <- unname(predict(m, type = "disp"))
  theta <- setNames(tapply(th, d$grp, `[`, 1), lev)
  S <- VarCorr(m)$cond$ags
  e <- eigen(S, symmetric = TRUE)
  lam <- sqrt(max(e$values[1], 0)) * e$vectors[, 1]
  if (sum(lam) < 0) lam <- -lam
  names(lam) <- sub("^grp", "", rownames(S))
  lam <- lam[lev]
  la <- lam[as.integer(d$grp)]
  kidx <- as.integer(d$ags)
  # bedingter Modus u_k aus eta_c - eta_f = lam_a * u_k (gewichtete KQ ueber die Altersgruppen eines Kreises)
  u <- as.vector(rowsum(la * (eta_c - eta_f), kidx) / rowsum(la^2, kidx))
  list(lev = lev, y = d$cases, grp = as.integer(d$grp), kidx = kidx, ags = levels(d$ags),
       eta_f = eta_f, eta_c = eta_c, lam = lam, theta = theta, u = u,
       rank1_err = max(abs(eta_c - eta_f - la * u[kidx])),            # Kontrolle: Rang-1-Struktur exakt?
       theta_fix = attr(m, "theta_fix"), free = attr(m, "free"),
       conv = m$fit$convergence, pdHess = isTRUE(m$sdr$pdHess), max_grad = max_grad(m),
       logLik = as.numeric(logLik(m)), beta = fixef(m)$cond)
}

# ---- Bedingter Modus des Kreis-Faktors (Fisher-Scoring, vektorisiert ueber Kreise) -----------
# Maximiert sum_a w_a * log NB(y_ka | exp(eta_f + lam_a u), theta_a) - u^2/2 je Kreis bei festen Parametern.
# use = logischer Vektor (Zeilen, die zur Schaetzung von u_k beitragen); use = alle -> bedingter Modus wie in glmmTMB.
u_mode <- function(y, eta_f, la, th, kidx, use = rep(TRUE, length(y)), u0 = NULL, tol = 1e-10, maxit = 100) {
  K <- max(kidx); u <- if (is.null(u0)) numeric(K) else u0
  for (it in seq_len(maxit)) {
    mu <- exp(eta_f + la * u[kidx])
    s <- ifelse(use, la * (y - mu) * th / (th + mu), 0)
    w <- ifelse(use, la^2 * mu * th / (th + mu), 0)
    step <- (as.vector(rowsum(s, kidx)) - u) / (as.vector(rowsum(w, kidx)) + 1)
    u <- u + step
    if (max(abs(step)) < tol) break
  }
  u
}

# ---- Kennzahlen eines (beobachteten oder simulierten) Datensatzes bei gegebenen Parametern ---
# x = Ergebnis von a1_extract(); y = Fallzahlen (Standard: die, an die angepasst wurde)
pearson_disp_stats <- function(x, y = x$y) {
  g <- x$grp; k <- x$kidx; lam <- x$lam; th <- x$theta[g]; la <- lam[g]
  # 1) bedingte Pearson-Residuen (wie residuals(m, "pearson") in glmmTMB)
  mu_c <- exp(x$eta_c); v_c <- mu_c + mu_c^2 / th
  r_c <- (y - mu_c) / sqrt(v_c)
  # 2) marginale Pearson-Residuen (u_k integriert, analytische Momente der NB-Lognormal-Mischung)
  m1 <- exp(x$eta_f + la^2 / 2); m2 <- exp(2 * x$eta_f + 2 * la^2)
  v_m <- m1 + m2 * (1 + 1 / th) - m1^2
  r_m <- (y - m1) / sqrt(v_m)
  # 3) Hebelwirkung des Kreis-Faktors: h_ka = lam_a^2 w_ka / (1 + sum_a' lam_a'^2 w_ka')  (Laplace/Linearisierung)
  w <- la^2 * mu_c * th / (th + mu_c)
  W <- as.vector(rowsum(w, k))
  h <- w / (1 + W[k])
  # 4) Leave-group-out: u_k ohne Altersgruppe a geschaetzt (Parameter fest), Residuum von a "vorhergesagt"
  r_lgo <- numeric(length(y)); h_lgo <- numeric(length(y))
  for (a in seq_along(lam)) {
    use <- g != a
    ua <- u_mode(y, x$eta_f, la, th, k, use = use, u0 = x$u)
    i <- which(g == a)
    mu <- exp(x$eta_f[i] + la[i] * ua[k[i]]); r_lgo[i] <- (y[i] - mu) / sqrt(mu + mu^2 / th[i])
    Wa <- as.vector(rowsum(ifelse(use, w, 0), k))
    h_lgo[i] <- w[i] / (1 + Wa[k[i]])
  }
  # info_share = Anteil der Altersgruppe an der Information ueber u_k (ohne den Prior-Anteil 1), gemittelt ueber Kreise
  dt <- data.table(grp = factor(x$lev[g], x$lev), r_c, r_m, r_lgo, h, h_lgo, ish = w / W[k])
  out <- dt[, .(disp_c = mean(r_c^2), disp_c_df = sum(r_c^2) / (.N - P_FIX_PER_GRP),
                disp_m = mean(r_m^2), disp_lgo = mean(r_lgo^2),
                exp_disp_c = mean(1 - h), exp_disp_lgo = mean(1 + h_lgo),
                info_share = mean(ish), h_mean = mean(h),
                # robuste Varianten: ohne die 4 groessten r^2 (1 % der Kreise), Median von r^2, Anteil der Top-4 an sum(r^2)
                disp_c_trim = mean(sort(r_c^2)[seq_len(.N - 4)]), med_r2 = median(r_c^2),
                top4_share = sum(tail(sort(r_c^2), 4)) / sum(r_c^2),
                n_abs3 = sum(r_c^2 > 9)), by = grp]
  out[, `:=`(cor_u_rc = vapply(seq_along(x$lev), function(a) cor(x$u[k[g == a]], r_c[g == a]), 0)[match(grp, x$lev)],
             theta = x$theta[as.character(grp)], lam = lam[as.character(grp)])]
  tot <- data.table(disp_c_all = mean(r_c^2), disp_m_all = mean(r_m^2), disp_lgo_all = mean(r_lgo^2))
  # Korrelation der bedingten Pearson-Residuen zwischen Altersgruppen desselben Kreises
  R <- matrix(r_c[order(g, k)], ncol = length(x$lev)); C <- cor(R)
  ij <- which(lower.tri(C), arr.ind = TRUE)
  rc <- data.table(g1 = x$lev[ij[, 2]], g2 = x$lev[ij[, 1]], cor = C[ij])
  list(grp = out[order(grp)], all = tot, rcor = rc, r_c = r_c, r_m = r_m, r_lgo = r_lgo, h = h)
}

# ---- Simulation aus A1 -----------------------------------------------------------------------
# conditional = TRUE : u_k fest auf dem bedingten Modus (bedingte Simulation)
# conditional = FALSE: u_k ~ N(0, 1) neu gezogen (unbedingte Simulation, Rang-1-Struktur lam_a u_k)
sim_a1 <- function(x, conditional = FALSE) {
  la <- x$lam[x$grp]
  eta <- if (conditional) x$eta_c else x$eta_f + la * rnorm(length(x$ags))[x$kidx]
  rnbinom(length(eta), size = x$theta[x$grp], mu = exp(eta))
}

lab_grp <- function(x) sub("-", "–", x, fixed = TRUE)   # Altersgruppen mit Halbgeviertstrich fuer Abbildungen
