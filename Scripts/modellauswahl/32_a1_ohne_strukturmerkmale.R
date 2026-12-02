# Sensitivitaet: Modell A1 ohne die drei Strukturmerkmale (SGB-II-Quote, Anteil 65+, Tourismus).
#
# Stand 02.12.2026. Fuer die Zwischenpraesentation (Folie "Ohne Strukturmerkmale").
# Das Modell ist A1 aus 22_main_model_tmb.R mit genau einer Aenderung: die Terme grp:(z_sgb2 + z_p65 + z_ltour) entfallen.
#   cases ~ grp + grp:kt + grp:state + (1 | ags) + offset(log pop)
#   Familie nbinom2, dispformula = ~ 0 + grp (eigenes theta je Altersgruppe), zufaelliger Achsenabschnitt je Kreis, ML.
#   Randregel fuer theta, Haupttest (LR-Test Kreistyp x Alter, df 18, Holm ueber die 8 Wellen): wie in 22.
#   Das Hauptmodell A1 und seine Tabellen (main_*.csv) bleiben unveraendert.
# Ausgabe: results/modellauswahl/tables/a1_ohne_strukturmerkmale_kt_coef.csv, _tests.csv, _dispersion.csv, _vergleich.csv
# Einstellung: MAIN_CORES (Wellen parallel, Standard 8). Laufzeit rund 1 min.

source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages({library(glmmTMB); library(parallel)})

WAVES <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases[type == "Welle", id]
cv <- model_covariates()
kw <- merge(readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase %in% WAVES],
            cv[, .(ags, kt, z_sgb2, z_p65, z_ltour)], by = "ags")
TERMS <- c(ktT2_staedtisch = "T2", ktT3_laendl_Verdichtung = "T3", ktT4_duenn_besiedelt = "T4")
CORES <- as.integer(Sys.getenv("MAIN_CORES", "8"))

CTRL <- glmmTMBControl(optCtrl = list(iter.max = 5000, eval.max = 10000))
THETA_MAX <- 1e4
F_OHNE    <- cases ~ grp + grp:kt + grp:state + (1 | ags) + offset(lpop)
F_OHNE_H0 <- cases ~ grp + kt + grp:state + (1 | ags) + offset(lpop)       # ohne Kreistyp x Alter

fit_tmb <- function(f, disp, d, ...) withCallingHandlers(
  glmmTMB(f, dispformula = disp, family = nbinom2, data = d, control = CTRL, ...),
  warning = function(w) {
    m <- conditionMessage(w)
    if (grepl("non-integer counts", m) || grepl("non-positive-definite Hessian", m)) invokeRestart("muffleWarning")
  })
fit_rule <- function(f, d) {                # wie in 22: theta je Altersgruppe, bei Randloesung auf THETA_MAX festhalten
  m <- fit_tmb(f, ~ 0 + grp, d)
  bd <- m$fit$par[names(m$fit$par) == "betadisp"]
  fix <- bd > log(THETA_MAX)
  if (!isTRUE(m$sdr$pdHess) && !any(fix)) fix <- bd == max(bd)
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
             est = unname(b[i]), se = unname(sqrt(diag(V)[i])))
}
ok <- function(m) m$fit$convergence == 0 && isTRUE(m$sdr$pdHess)

RES <- mclapply(WAVES, function(w) {
  d <- as.data.frame(kw[phase == w])
  d$grp <- factor(d$grp, GR_COARSE); d$state <- factor(d$state); d$ags <- factor(d$ags); d$lpop <- log(d$pop_rki)
  m  <- fit_rule(F_OHNE, d)
  mh <- fit_rule(F_OHNE_H0, d)
  if (!ok(m) || !ok(mh)) stop(w, ": Modell nicht konvergiert")
  lk <- 2 * (as.numeric(logLik(m)) - as.numeric(logLik(mh)))
  dfk <- length(fixef(m)$cond) - length(fixef(mh)$cond); stopifnot(dfk == 18)
  r <- residuals(m, type = "pearson")
  vk <- VarCorr(m)$cond$ags
  list(coefs = kt_coefs(m)[, wave := w],
       tests = data.table(wave = w, chi2_LR = lk, df_LR = dfk, p_LR = pchisq(lk, dfk, lower.tail = FALSE),
                          theta_fix = attr(m, "theta_fix"), AIC = AIC(m), n_fix = length(fixef(m)$cond)),
       disp = data.table(wave = w, grp = d$grp, theta = predict(m, type = "disp"), r2 = r^2)[
         , .(theta = theta[1], pearson_disp = mean(r2)), by = .(wave, grp)][, sd_kreis := sqrt(vk[1, 1])])
}, mc.cores = CORES, mc.preschedule = FALSE)
bad <- vapply(RES, inherits, NA, "try-error")
if (any(bad)) stop("Fehler in ", paste(WAVES[bad], collapse = ", "), ": ", paste(unique(unlist(RES[bad])), collapse = " | "))

coefs <- rbindlist(lapply(RES, `[[`, "coefs"))
coefs[, `:=`(irr = exp(est), lo = exp(est - 1.96 * se), hi = exp(est + 1.96 * se))]
tests <- rbindlist(lapply(RES, `[[`, "tests"))[, p_holm_LR := p.adjust(p_LR, "holm")]
disp  <- rbindlist(lapply(RES, `[[`, "disp"))
setorder(coefs, wave, term, grp)
fwrite(coefs, file.path(DIR_TAB, "a1_ohne_strukturmerkmale_kt_coef.csv"))
fwrite(tests, file.path(DIR_TAB, "a1_ohne_strukturmerkmale_tests.csv"))
fwrite(disp,  file.path(DIR_TAB, "a1_ohne_strukturmerkmale_dispersion.csv"))

# Vergleich mit A1 (main_kt_coef.csv): gleiche 168 Koeffizienten
a1 <- fread(file.path(DIR_TAB, "main_kt_coef.csv"))[, .(wave, grp, term, est_a1 = est, irr_a1 = irr, lo_a1 = lo, hi_a1 = hi)]
vg <- merge(coefs[, .(wave, grp, term, est, irr, lo, hi)], a1, by = c("wave", "grp", "term"))
vg[, `:=`(sig_ohne = lo > 1 | hi < 1, sig_a1 = lo_a1 > 1 | hi_a1 < 1)]
fwrite(vg, file.path(DIR_TAB, "a1_ohne_strukturmerkmale_vergleich.csv"))

cat("\n== A1 ohne Strukturmerkmale: Haupttest (LR, df 18) ==\n")
print(tests[, .(wave, chi2_LR = signif(chi2_LR, 3), p_LR = signif(p_LR, 2), p_holm_LR = signif(p_holm_LR, 2), theta_fix)])
cat(sprintf("\nKorrelation der 168 log-IRR (ohne gegen mit): %.3f | mittlere |Differenz| %.3f | max %.3f\n",
            cor(vg$est, vg$est_a1), mean(abs(vg$est - vg$est_a1)), max(abs(vg$est - vg$est_a1))))
cat("signifikant (unkorrigiert, von 168): ohne", vg[, sum(sig_ohne)], "| mit (A1)", vg[, sum(sig_a1)], "\n")
cat("\nIRR Typ 4 gegen Grossstadt (ohne Strukturmerkmale; * = 95 %-KI ohne 1):\n")
x <- coefs[term == "T4"][, lab := sprintf("%.2f%s", irr, fifelse(lo > 1 | hi < 1, "*", ""))]
print(dcast(x, grp ~ wave, value.var = "lab")[match(GR_COARSE, grp)])
