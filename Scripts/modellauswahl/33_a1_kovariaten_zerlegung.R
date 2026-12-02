# Wie viel verändert jedes der drei Strukturmerkmale den Kreistyp-Effekt? (Sensitivität, Beispiel W6, 0-5 Jahre, Typ 4)
#
# Stand 02.12.2026. Alle 8 Kombinationen von SGB-II-Quote (S), Anteil 65+ (A) und Tourismus (T) im Modell A1:
#   cases ~ grp + grp:kt + grp:state [+ grp:(gewaehlte Merkmale)] + (1 | ags) + offset(log pop)
#   Spezifikation, theta je Altersgruppe und Randregel wie in 22_main_model_tmb.R (nur Welle W6).
# Ausgabe je Kombination: IRR Typ 4 gegen Grossstadt in der Altersgruppe 0-5 (exp des Koeffizienten grp0-5:ktT4).
# Zerlegung: Die Veraenderung von "nur Bundesland" bis "alle drei" wird auf die drei Merkmale verteilt, indem man
#   den Zuwachs je Merkmal ueber alle 6 Reihenfolgen des Hinzufuegens mittelt (Shapley-Mittel, in Prozentpunkten des IRR).
# Das ist eine Beschreibung fuer diese Welle, diese Altersgruppe und diesen Typ, keine Aussage ueber Ursachen.
# Ausgabe: results/modellauswahl/tables/a1_kovariaten_zerlegung_w6.csv (Kombinationen) und _anteile.csv (Zerlegung)
# Einstellung: MAIN_CORES (Standard 8). Laufzeit rund 1 min.

source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages({library(glmmTMB); library(parallel)})

WELLE <- "W6"; GRP <- "0-5"; TERM <- "grp0-5:ktT4_duenn_besiedelt"
cv <- model_covariates()
kw <- merge(readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase == WELLE],
            cv[, .(ags, kt, z_sgb2, z_p65, z_ltour)], by = "ags")
CORES <- as.integer(Sys.getenv("MAIN_CORES", "8"))
CTRL <- glmmTMBControl(optCtrl = list(iter.max = 5000, eval.max = 10000)); THETA_MAX <- 1e4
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
d <- as.data.frame(kw)
d$grp <- factor(d$grp, GR_COARSE); d$state <- factor(d$state); d$ags <- factor(d$ags); d$lpop <- log(d$pop_rki)

COV <- c(S = "z_sgb2", A = "z_p65", T = "z_ltour")
subsets <- list(character(0), "S", "A", "T", c("S", "A"), c("S", "T"), c("A", "T"), c("S", "A", "T"))
res <- mclapply(subsets, function(s) {
  fx <- "grp + grp:kt + grp:state"
  if (length(s)) fx <- paste0(fx, " + grp:(", paste(COV[s], collapse = " + "), ")")
  m <- fit_rule(as.formula(paste("cases ~", fx, "+ (1 | ags) + offset(lpop)")), d)
  stopifnot(m$fit$convergence == 0, isTRUE(m$sdr$pdHess))
  data.table(merkmale = if (length(s)) paste(s, collapse = "+") else "nur Bundesland", irr = exp(fixef(m)$cond[[TERM]]))
}, mc.cores = CORES)
R <- rbindlist(res); R[, `:=`(welle = WELLE, grp = GRP, term = "T4")]

# Shapley-Mittel ueber die 6 Reihenfolgen (Prozentpunkte des IRR)
key <- function(s) if (length(s) == 0) "nur Bundesland" else paste(intersect(c("S", "A", "T"), s), collapse = "+")
v <- setNames(R$irr, R$merkmale)
perms <- list(c("S","A","T"), c("S","T","A"), c("A","S","T"), c("A","T","S"), c("T","S","A"), c("T","A","S"))
anteil <- sapply(c("S", "A", "T"), function(x) mean(sapply(perms, function(p) {
  pre <- p[seq_len(match(x, p) - 1)]; 100 * (v[[key(c(pre, x))]] - v[[key(pre)]]) })))
A <- data.table(merkmal = c("SGB-II-Quote", "Anteil 65+", "Tourismus"), pp_irr = unname(anteil),
                gesamt_pp = 100 * (v[["S+A+T"]] - v[["nur Bundesland"]]), welle = WELLE, grp = GRP, term = "T4")
fwrite(R, file.path(DIR_TAB, "a1_kovariaten_zerlegung_w6.csv"))
fwrite(A, file.path(DIR_TAB, "a1_kovariaten_zerlegung_w6_anteile.csv"))
cat("\nIRR Typ 4 gegen Grossstadt, W6, 0-5 Jahre:\n"); print(R[, .(merkmale, irr = round(irr, 3))])
cat("\nZerlegung (Prozentpunkte des IRR, negativ = Abstand zur Grossstadt waechst):\n"); print(A[, .(merkmal, pp_irr = round(pp_irr, 1), gesamt_pp = round(gesamt_pp, 1))])
