# Hauptmodell A1 je Welle: negativ-binomiales GLMM ueber alle 7 Altersgruppen mit zufaelligem Achsenabschnitt je Kreis
# und eigenem theta je Altersgruppe (glmmTMB).
#
# Stand 01.12.2026 (Rueckfuehrung auf Bachelor-Niveau): A1 ist das Random-Intercept-GLMM aus den Kursen Lineare Modelle
#   (Kap. 9) und Konzepte der statistischen Modellierung (GLMM), getestet mit LR-Test und Holm (Inferenz).
#   Die fruehere Variante mit Kreis-Faktor und Ladung je Altersgruppe liegt mit den darauf aufbauenden Analysen in
#   Scripts/modellauswahl/archiv/ (siehe README dort); sie aendert Kreistyp-Effekte und Tests nicht.
#
# Warum ein gemeinsames Modell der 7 Altersgruppen (statt 17_joint_age_models.R mit einem theta):
#   Mit einem gemeinsamen theta lag die Pearson-Dispersion je Altersgruppe zwischen 0,26-0,51 (40-59) und
#   1,7-3,4 (0-5) bzw. 1,6-2,6 (80+): Konfidenzintervalle bei 0-5 und 80+ zu schmal, bei Erwachsenen zu breit.
#   Ein eigenes theta je Altersgruppe verbessert die Anpassung stark (LR-Test df 6, siehe main_tests.csv).
#   17 laeuft weiter als Sensitivitaetsanalyse fuer den raeumlichen Effekt (MRF) und GEE.
#
# A1 je Welle (400 Kreise x 7 Altersgruppen = 2800 Zeilen):
#   cases ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + (1 | ags) + offset(log pop)
#   Familie nbinom2 (Var = mu + mu^2 / theta), dispformula = ~ 0 + grp (eigenes theta je Altersgruppe), ML (Laplace).
#   Haupttest: LR-Test "Kreistyp-Effekt in allen Altersgruppen gleich", d.h. Modell mit grp:kt gegen Modell mit kt
#   (df 18), Holm ueber die 8 Wellen. Zusaetzlich Wald-Test derselben Hypothese (18 Kontraste, je Typ 6).
#   Explorativer Einzelkontrast 80+ gegen 0-5 je Kreistyp: IRR(80+) / IRR(0-5) mit unkorrigiertem 95 %-KI.
#
# Randregel fuer theta: Bei 40-59 laeuft theta in einzelnen Wellen gegen sehr grosse Werte (kaum
#   Ueberdispersion ueber den Kreis-Effekt hinaus); dann ist die Hessematrix nicht positiv definit.
#   Regel: theta je Altersgruppe frei schaetzen; liegt ein Schaetzer ueber THETA_MAX = 1e4 oder ist die Hessematrix
#   nicht positiv definit, wird theta dieser Gruppe(n) auf THETA_MAX festgehalten und neu angepasst. Welche Gruppen
#   das betrifft, steht in main_tests.csv (theta_fix; theta_fix_H0 fuer das Modell ohne Kreistyp x Alter).
#   THETA_MAX ist eine numerische Obergrenze, NICHT "gleich Poisson": Varianz / Poisson-Varianz = 1 + mu/theta liegt
#   bei den grossen Fallzahlen noch deutlich ueber 1 (W5, 40-59: Median 2,07; externe Pruefung 26.11.2026).
#   Die Kreistyp-Koeffizienten aendern sich durch die Grenze um hoechstens 0,001 (geprueft am frueheren Modell, W2, W5,
#   W6; extern mit Grenze 1e6: hoechstens 0,00024, kein KI-Wechsel).
#   LR-Test "theta gleich" (df 6): In Wellen mit festgehaltenem theta hat das Modell nur 5 freie theta-Differenzen und
#   einen Parameter auf dem Rand -> chi2(6)-p-Wert dort nur grobe Naeherung.
#   Optimierer: iter.max 5000 (mit dem Standard 300 bricht glmmTMB ohne Konvergenz ab).
#   Die Fallzahlen sind wegen der verteilten Faelle ohne Altersangabe nicht ganzzahlig; die Warnung
#   "non-integer counts" wird unterdrueckt (die NB-Loglikelihood nutzt lgamma und ist stetig).
# Weitere Kennzahlen: LR-Test "theta gleich" (gemeinsames theta, dispformula = ~ 1), Moran's I der Kreis-Residuen
#   (keine raeumliche Komponente im Modell).
# Braucht: data_processed/modellauswahl/kreis_nb.rds (16_spatial.R), results/modellauswahl/tables/joint_kt_coef.csv (17) fuer den Vergleich.
# Ausgabe: results/modellauswahl/tables/main_kt_coef.csv, main_tests.csv, main_dispersion.csv, main_alt_jung.csv
#          (Kontrast 80+ gegen 0-5); data_processed/modellauswahl/main_models.rds
# Einstellung: MAIN_CORES (Wellen parallel, Standard 8). Laufzeit rund 1 min (macOS, 10 Kerne, MAIN_CORES = 8).

source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages({library(glmmTMB); library(parallel)})

WAVES <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases[type == "Welle", id]
cv <- model_covariates()
kw <- merge(readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase %in% WAVES],
            cv[, .(ags, kt, z_sgb2, z_p65, z_ltour)], by = "ags")
TERMS <- c(ktT2_staedtisch = "T2", ktT3_laendl_Verdichtung = "T3", ktT4_duenn_besiedelt = "T4")
CORES <- as.integer(Sys.getenv("MAIN_CORES", "8"))

# Moran's I der Kreis-Residuen (wie in 17_joint_age_models.R)
nbo <- readRDS(file.path(DIR_CLEAN, "kreis_nb.rds"))
W <- matrix(0, 400, 400); for (i in seq_along(nbo$nb)) W[i, nbo$nb[[i]]] <- 1 / length(nbo$nb[[i]])
set.seed(20261121); PERM <- replicate(999, sample.int(400))
moran <- function(x) {
  z <- x - mean(x); den <- sum(z^2); I <- sum(z * (W %*% z)) / den; P <- matrix(z[PERM], 400)
  c(I = I, p = (1 + sum(colSums(P * (W %*% P)) / den >= I)) / (ncol(PERM) + 1))
}

CTRL <- glmmTMBControl(optCtrl = list(iter.max = 5000, eval.max = 10000))
THETA_MAX <- 1e4
FIXED <- "grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour)"
F_MAIN    <- as.formula(paste("cases ~", FIXED, "+ (1 | ags) + offset(lpop)"))                     # A1 (Hauptmodell)
F_MAIN_H0 <- cases ~ grp + kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + (1 | ags) + offset(lpop) # ohne Kreistyp x Alter
fit_tmb <- function(f, disp, d, ...) withCallingHandlers(
  glmmTMB(f, dispformula = disp, family = nbinom2, data = d, control = CTRL, ...),
  warning = function(w) {
    m <- conditionMessage(w)
    if (grepl("non-integer counts", m) || grepl("non-positive-definite Hessian", m)) invokeRestart("muffleWarning")
  })
# Modell mit Randregel: dispformula = ~ 0 + grp, d.h. betadisp = log(theta) je Altersgruppe
fit_rule <- function(f, d) {
  m <- fit_tmb(f, ~ 0 + grp, d)
  bd <- m$fit$par[names(m$fit$par) == "betadisp"]
  fix <- bd > log(THETA_MAX)
  if (!isTRUE(m$sdr$pdHess) && !any(fix)) fix <- bd == max(bd)      # sonst die Gruppe mit dem groessten theta
  if (any(fix)) {
    st <- pmin(bd, log(THETA_MAX)); st[fix] <- log(THETA_MAX)
    m <- fit_tmb(f, ~ 0 + grp, d, start = list(betadisp = unname(st)),
                 map = list(betadisp = factor(ifelse(fix, NA, seq_along(bd)))))
  }
  attr(m, "theta_fix") <- paste(levels(d$grp)[fix], collapse = ", ")
  m
}

kt_coefs <- function(m) {
  b <- fixef(m)$cond; V <- vcov(m)$cond; i <- grep("^grp.+:kt", names(b)); nm <- names(b)[i]
  data.table(grp = sub("^grp(.+):kt.*$", "\\1", nm), term = TERMS[sub("^grp.+:(kt.*)$", "\\1", nm)],
             est = unname(b[i]), se = unname(sqrt(diag(V)[i])), coef = nm)
}
# Wald-Test: Kreistyp-Effekt in allen Altersgruppen gleich (Differenzen zur ersten Altersgruppe)
wald_equal <- function(m, terms) {
  b <- fixef(m)$cond; V <- vcov(m)$cond; k <- kt_coefs(m)[term %in% terms]
  C <- do.call(rbind, lapply(terms, function(t) {
    x <- k[term == t]; ref <- match(x$coef[x$grp == GR_COARSE[1]], names(b))
    t(vapply(x$coef[x$grp != GR_COARSE[1]], function(cn) { r <- numeric(length(b)); r[match(cn, names(b))] <- 1; r[ref] <- -1; r },
             numeric(length(b))))
  }))
  cb <- C %*% b; chi2 <- as.numeric(t(cb) %*% solve(C %*% V %*% t(C), cb))
  data.table(chi2 = chi2, df = nrow(C), p = pchisq(chi2, nrow(C), lower.tail = FALSE))
}
wald_all <- function(m) rbind(wald_equal(m, TERMS)[, test := "alle Typen"],
                              rbindlist(lapply(TERMS, function(t) wald_equal(m, t)[, test := t])))
ok <- function(m) m$fit$convergence == 0 && isTRUE(m$sdr$pdHess)
# Explorativer Kontrast 80+ gegen 0-5 je Kreistyp (wie in 25_rank2_tmb.R)
alt_jung <- function(m) {
  b <- fixef(m)$cond; V <- vcov(m)$cond
  rbindlist(lapply(names(TERMS), function(tn) {
    i1 <- paste0("grp", GR_COARSE[length(GR_COARSE)], ":", tn); i0 <- paste0("grp", GR_COARSE[1], ":", tn)
    dd <- b[[i1]] - b[[i0]]; se <- sqrt(V[i1, i1] + V[i0, i0] - 2 * V[i1, i0])
    data.table(term = TERMS[[tn]], ratio = exp(dd), lo = exp(dd - 1.96 * se), hi = exp(dd + 1.96 * se))
  }))
}

# Ein Modell (Formel f) fuer eine Welle: Koeffizienten, Tests, Dispersion; h0 = Formel ohne Kreistyp x Alter (LR-Test)
fit_one <- function(f, d, w, h0 = NULL) {
  m  <- fit_rule(f, d)                # theta je Altersgruppe (mit Randregel)
  m0 <- fit_tmb(f, ~ 1, d)            # Vergleich: gemeinsames theta
  if (!ok(m)) stop(w, ": Modell nicht konvergiert (", m$fit$message, ")")
  lr <- 2 * (as.numeric(logLik(m)) - as.numeric(logLik(m0)))
  r <- residuals(m, type = "pearson")
  rk <- data.table(ags = as.character(d$ags), r = r)[, .(r = mean(r)), by = ags]
  mi <- moran(rk[match(nbo$ags, ags), r])
  tests <- wald_all(m)[, `:=`(wave = w, LR_theta = lr, p_LR_theta = pchisq(lr, 6, lower.tail = FALSE),
                              dAIC_theta = AIC(m0) - AIC(m), conv_m0 = m0$fit$convergence,
                              theta_fix = attr(m, "theta_fix"), I_resid = mi[["I"]], p_I_resid = mi[["p"]])]
  if (!is.null(h0)) {                 # LR-Test Kreistyp x Alter (df 18)
    mh <- fit_rule(h0, d)
    if (!ok(mh)) stop(w, ": Modell ohne Kreistyp x Alter nicht konvergiert (", mh$fit$message, ")")
    if (attr(mh, "theta_fix") != attr(m, "theta_fix")) warning(w, ": Randregel in H0- und Hauptmodell verschieden")
    lk <- 2 * (as.numeric(logLik(m)) - as.numeric(logLik(mh)))
    dfk <- length(fixef(m)$cond) - length(fixef(mh)$cond); stopifnot(dfk == 18)
    tests[test == "alle Typen", `:=`(chi2_LR = lk, df_LR = dfk, p_LR = pchisq(lk, dfk, lower.tail = FALSE))]
    tests[, `:=`(AIC = AIC(m), theta_fix_H0 = attr(mh, "theta_fix"))]
  }
  vk <- VarCorr(m)$cond$ags
  sdk <- if (nrow(vk) == 1) rep(sqrt(vk[1, 1]), length(GR_COARSE)) else sqrt(diag(vk))[match(paste0("grp", GR_COARSE), rownames(vk))]
  disp <- data.table(wave = w, grp = d$grp, theta = predict(m, type = "disp"), r2 = r^2)[
    , .(theta = theta[1], pearson_disp = mean(r2), n_abs3 = sum(r2 > 9)), by = .(wave, grp)][
    , sd_kreis := sdk[match(grp, GR_COARSE)]]
  list(coefs = kt_coefs(m)[, wave := w], tests = tests, disp = disp, alt_jung = alt_jung(m)[, wave := w],
       logLik = as.numeric(logLik(m)),
       k = attr(logLik(m), "df"))
}

t_all <- Sys.time()
RES <- mclapply(WAVES, function(w) {
  d <- as.data.frame(kw[phase == w])
  d$grp <- factor(d$grp, GR_COARSE); d$state <- factor(d$state); d$ags <- factor(d$ags); d$lpop <- log(d$pop_rki)
  t0 <- Sys.time()
  list(main = fit_one(F_MAIN, d, w, h0 = F_MAIN_H0),
       secs = as.numeric(difftime(Sys.time(), t0, units = "secs")))
}, mc.cores = CORES, mc.preschedule = FALSE)
bad <- vapply(RES, inherits, NA, "try-error")
if (any(bad)) stop("Fehler in ", paste(WAVES[bad], collapse = ", "), ": ", paste(unique(unlist(RES[bad])), collapse = " | "))
names(RES) <- WAVES
cat(sprintf("Laufzeit: %.1f min (%s)\n", as.numeric(difftime(Sys.time(), t_all, units = "mins")),
            paste(sprintf("%s %.0f s", WAVES, sapply(RES, `[[`, "secs")), collapse = ", ")))

# Vergleich mit 17 (int = NB mit gemeinsamem theta + Kreis-RE + MRF; gee = GEE, robuste SE nach Kreis)
j17 <- fread(file.path(DIR_TAB, "joint_kt_coef.csv"))[spec %in% c("int", "gee"), .(wave, spec, grp, term, est, se)]
j17 <- dcast(j17, wave + grp + term ~ spec, value.var = c("est", "se"))
collect <- function(which) {
  coefs <- rbindlist(lapply(RES, function(x) x[[which]]$coefs))
  tests <- rbindlist(lapply(RES, function(x) x[[which]]$tests))
  disp  <- rbindlist(lapply(RES, function(x) x[[which]]$disp))
  aj    <- rbindlist(lapply(RES, function(x) x[[which]]$alt_jung)); setcolorder(aj, "wave")
  coefs[, `:=`(irr = exp(est), lo = exp(est - 1.96 * se), hi = exp(est + 1.96 * se), coef = NULL)]
  # Mehrfachtests ueber die 8 Wellen (globaler Test "alle Typen")
  tests[test == "alle Typen", `:=`(p_bonf = pmin(1, p * .N), p_holm = p.adjust(p, "holm"))]
  if ("p_LR" %in% names(tests)) tests[test == "alle Typen", p_holm_LR := p.adjust(p_LR, "holm")]
  coefs <- merge(coefs, j17, by = c("wave", "grp", "term"), all.x = TRUE)
  setnames(coefs, c("est_int", "se_int", "est_gee", "se_gee"), c("est_mrf", "se_mrf", "est_gee", "se_gee"))
  setcolorder(coefs, c("wave", "grp", "term", "est", "se", "irr", "lo", "hi"))
  setorder(coefs, wave, term, grp)
  setcolorder(tests, c("wave", "test", "chi2", "df", "p", "p_bonf", "p_holm"))
  if ("p_LR" %in% names(tests)) setcolorder(tests, c("chi2_LR", "df_LR", "p_LR", "p_holm_LR"), after = "p_holm")
  list(coefs = coefs, tests = tests, disp = disp, alt_jung = aj)
}
M <- collect("main")
fwrite(M$coefs, file.path(DIR_TAB, "main_kt_coef.csv"))
fwrite(M$tests, file.path(DIR_TAB, "main_tests.csv"))
fwrite(M$disp,  file.path(DIR_TAB, "main_dispersion.csv"))
fwrite(M$alt_jung, file.path(DIR_TAB, "main_alt_jung.csv"))
saveRDS(M, file.path(DIR_CLEAN, "main_models.rds"))

# ---- Zusammenfassung -------------------------------------------------------------------------
sig <- function(x) x[, lapply(.SD, function(v) if (is.numeric(v)) signif(v, 2) else v)]
cat("\n== A1: Kreistyp-Effekt in allen Altersgruppen gleich? (LR-Test df 18; Wald-Test zum Vergleich) ==\n")
print(sig(M$tests[test == "alle Typen", .(wave, chi2_LR, p_LR, p_holm_LR, chi2_Wald = chi2, p_holm_Wald = p_holm,
                                          LR_theta, theta_fix, theta_fix_H0, I_resid, p_I_resid)]))
cat("\n== theta und Pearson-Dispersion je Altersgruppe (A1) ==\n")
print(dcast(M$disp, grp ~ wave, value.var = "theta", fun.aggregate = function(x) signif(x, 3))[match(GR_COARSE, grp)])
print(dcast(M$disp, grp ~ wave, value.var = "pearson_disp", fun.aggregate = function(x) round(x, 2))[match(GR_COARSE, grp)])
cat("SD des Kreis-Effekts:", paste(sprintf("%s %.2f", WAVES, M$disp[grp == GR_COARSE[1], sd_kreis]), collapse = ", "), "\n")
cat("\n== Kreistyp-log-IRR: A1 im Vergleich mit 17 ==\n")
coefs <- M$coefs
cat(sprintf("mit MRF (17, gemeinsames theta): Korrelation %.3f | mittlere |Differenz| %.3f | SE-Verhaeltnis 17/A1 (Median) %.2f\n",
            cor(coefs$est, coefs$est_mrf), mean(abs(coefs$est - coefs$est_mrf)), median(coefs$se_mrf / coefs$se)))
cat(sprintf("GEE (17):                        Korrelation %.3f | mittlere |Differenz| %.3f\n",
            cor(coefs$est, coefs$est_gee), mean(abs(coefs$est - coefs$est_gee))))
cat("signifikante Kreistyp-Koeffizienten (von 168, unkorrigiert):", coefs[, sum(lo > 1 | hi < 1)],
    "| mit MRF (17):", coefs[, sum(abs(est_mrf / se_mrf) > 1.96)], "\n")
cat("\nIRR Typ 4 vs. Grossstadt je Altersgruppe (* = 95 %-KI ohne 1, unkorrigiert):\n")
x <- coefs[term == "T4"][, lab := sprintf("%.2f%s", irr, fifelse(lo > 1 | hi < 1, "*", ""))]
print(dcast(x, grp ~ wave, value.var = "lab")[match(GR_COARSE, grp)])
