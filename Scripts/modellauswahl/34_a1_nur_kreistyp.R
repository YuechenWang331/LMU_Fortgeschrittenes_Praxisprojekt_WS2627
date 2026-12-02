# Schrittweiser Aufbau von A1: Kreistyp-Effekte im Modell nur mit Kreistyp (ohne Bundesland, ohne Strukturmerkmale).
#
# Stand 02.12.2026. Fuer die Folien "Bundesland" und "Strukturmerkmale" der Zwischenpraesentation: Sie zeigen, wie sich die
# Kreistyp-Koeffizienten aendern, wenn man erst das Bundesland und dann die drei Strukturmerkmale hinzufuegt.
#   nur Kreistyp:           cases ~ grp + grp:kt                                   + (1 | ags) + offset(log pop)   (diese Datei)
#   + Bundesland:           cases ~ grp + grp:kt + grp:state                       + (1 | ags) + offset(log pop)   (32_a1_ohne_strukturmerkmale.R)
#   + Strukturmerkmale = A1: cases ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + (1 | ags) + ...     (22_main_model_tmb.R)
# Alle drei Modelle: NB2, zufaelliger Achsenabschnitt je Kreis, theta je Altersgruppe, Randregel fuer theta wie in 22.
# Ausgabe: results/modellauswahl/tables/a1_aufbau_nur_kreistyp_kt_coef.csv
# Einstellung: MAIN_CORES (Standard 8). Laufzeit rund 40 s.

source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages({library(glmmTMB); library(parallel)})

WAVES <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases[type == "Welle", id]
cv <- model_covariates()
kw <- merge(readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase %in% WAVES], cv[, .(ags, kt)], by = "ags")
TERMS <- c(ktT2_staedtisch = "T2", ktT3_laendl_Verdichtung = "T3", ktT4_duenn_besiedelt = "T4")
CORES <- as.integer(Sys.getenv("MAIN_CORES", "8"))
CTRL <- glmmTMBControl(optCtrl = list(iter.max = 5000, eval.max = 10000)); THETA_MAX <- 1e4
F_KT <- cases ~ grp + grp:kt + (1 | ags) + offset(lpop)

fit_tmb <- function(f, disp, d, ...) withCallingHandlers(
  glmmTMB(f, dispformula = disp, family = nbinom2, data = d, control = CTRL, ...),
  warning = function(w) { m <- conditionMessage(w)
    if (grepl("non-integer counts", m) || grepl("non-positive-definite Hessian", m)) invokeRestart("muffleWarning") })
fit_rule <- function(f, d) {                # wie in 22
  m <- fit_tmb(f, ~ 0 + grp, d); bd <- m$fit$par[names(m$fit$par) == "betadisp"]; fix <- bd > log(THETA_MAX)
  if (!isTRUE(m$sdr$pdHess) && !any(fix)) fix <- bd == max(bd)
  if (any(fix)) { st <- pmin(bd, log(THETA_MAX)); st[fix] <- log(THETA_MAX)
    m <- fit_tmb(f, ~ 0 + grp, d, start = list(betadisp = unname(st)),
                 map = list(betadisp = factor(ifelse(fix, NA, seq_along(bd))))) }
  m
}
RES <- mclapply(WAVES, function(w) {
  d <- as.data.frame(kw[phase == w])
  d$grp <- factor(d$grp, GR_COARSE); d$ags <- factor(d$ags); d$lpop <- log(d$pop_rki)
  m <- fit_rule(F_KT, d)
  if (m$fit$convergence != 0 || !isTRUE(m$sdr$pdHess)) stop(w, ": Modell nicht konvergiert")
  b <- fixef(m)$cond; V <- vcov(m)$cond; i <- grep("^grp.+:kt", names(b)); nm <- names(b)[i]
  data.table(wave = w, grp = sub("^grp(.+):kt.*$", "\\1", nm), term = TERMS[sub("^grp.+:(kt.*)$", "\\1", nm)],
             est = unname(b[i]), se = unname(sqrt(diag(V)[i])))
}, mc.cores = CORES, mc.preschedule = FALSE)
bad <- vapply(RES, inherits, NA, "try-error")
if (any(bad)) stop("Fehler in ", paste(WAVES[bad], collapse = ", "), ": ", paste(unique(unlist(RES[bad])), collapse = " | "))
coefs <- rbindlist(RES)[, `:=`(irr = exp(est), lo = exp(est - 1.96 * se), hi = exp(est + 1.96 * se))]
setorder(coefs, wave, term, grp)
fwrite(coefs, file.path(DIR_TAB, "a1_aufbau_nur_kreistyp_kt_coef.csv"))

cat("\nIRR Typ 4 gegen Grossstadt, nur Kreistyp (* = 95 %-KI ohne 1):\n")
x <- coefs[term == "T4"][, lab := sprintf("%.2f%s", irr, fifelse(lo > 1 | hi < 1, "*", ""))]
print(dcast(x, grp ~ wave, value.var = "lab")[match(GR_COARSE, grp)])
