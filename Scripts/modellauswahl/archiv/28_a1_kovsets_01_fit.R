# Task 02 (30.11.2026): A1 mit verschiedenen Kovariatensaetzen – Anpassung.
# Frage: Wie stark haengen die Kreistyp-Effekte und der Haupttest (Kreistyp x Alter) von A1 vom Kovariatensatz ab?
# Bisher nur fuer m1 geprueft (19_covariates_pca_cv.R; Gesamtbericht 12.2: r = 0,68 zwischen 3 und 26 Merkmalen).
#
# A1 wird EXAKT wie in 22_main_model_tmb.R angepasst (Daten, Familie nbinom2, dispformula ~ 0 + grp, Optimierer,
# Randregel theta <= 1e4); nur der Kovariatenblock grp:(...) wechselt. Alle Kovariaten wirken altersspezifisch.
#
# Kovariatensaetze (inhaltlich begruendet, NICHT nach CV/AIC ausgewaehlt; die Festlegung trifft die Gruppe):
#   K0  ohne Strukturmerkmale             nur Kreistyp + Bundesland (wie viel macht Adjustierung ueberhaupt aus?)
#   K1  bisher (A1)                        SGB-II, Anteil 65+, log Tourismus                       (Referenz)
#   K1t bisher, Tourismus 2020 ergaenzt    wie K1; 2020 fehlt fuer 25 Kreise -> 2021-Wert x Median-Verhaeltnis
#                                          2020/2021 der uebrigen Kreise (Task 04, Gesamtbericht 4.3 Punkt 5)
#   K2  Kern-Confounder                    SGB-II, Anteil 65+ (soziale Lage, Altersstruktur; ohne Tourismus)
#   K3  Confounder breit (PC1 + PC2)       Hauptkomponenten "soziale Lage" und "Altersstruktur" der 26 Merkmale
#                                          (Vorschlag Gesamtbericht 12.3)
#   K4  6 Hauptkomponenten (= S2 in 19)    zusaetzlich Zentralitaet/Pendler, Pflege, Gewerbe/Tourismus, Asyl
#                                          -> enthaelt moegliche Mediatoren (Ueberadjustierung), Sensitivitaet
#   K5  alle 26 Merkmale (= S3 in 19)      obere Grenze der Adjustierung, Sensitivitaet
# PCA identisch zu 19 (struct_matrix(), Kaiser-Kriterium, gleiche Vorzeichenregel); Komponenten und Einzelmerkmale
# z-standardisiert (Koeffizient = log-IRR je 1 SD).
#
# Ausgabe: data_processed/modellauswahl/kovsets/fit_<Satz>_<Welle>.rds (kompakt: Kreistyp-Block mit Kovarianz,
#   Wald-Tests, theta, Kreis-Faktor, Kovariaten-Koeffizienten, Konvergenz). Fortsetzbar: vorhandene Dateien werden
#   uebersprungen (KOV_REFIT=1 erzwingt Neuanpassung).
# Einstellungen: KOV_CORES (Standard 8), KOV_SETS (Teilmenge, z. B. "K0,K1"), KOV_WAVES (z. B. "W1,W5").
# Laufzeit (macOS, aarch64, 10 Kerne, KOV_CORES=9): siehe Bericht reports/modellauswahl/A1_Kovariatensaetze.md.
# Auswertung: 28_a1_kovsets_02_auswertung.R

source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages({ library(glmmTMB); library(parallel) })

OUT_DIR <- file.path(DIR_CLEAN, "kovsets")
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)
env_list <- function(v, default) { x <- Sys.getenv(v); if (nzchar(x)) strsplit(x, ",")[[1]] else default }
CORES <- as.integer(Sys.getenv("KOV_CORES", "8"))
REFIT <- Sys.getenv("KOV_REFIT") == "1"

WAVES_ALL <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases[type == "Welle", id]
WAVES <- env_list("KOV_WAVES", WAVES_ALL)

# ---- 1. Kovariaten -----------------------------------------------------------------------------
cv <- model_covariates()[, .(ags, kt, z_sgb2, z_p65, z_ltour)]
z  <- function(x) as.numeric(scale(x))

# K1t: Tourismus 2020 ergaenzen. struct_kreis_const enthaelt den Mittelwert der vorhandenen Jahre (2020 fehlt fuer
# 25 Kreise -> deren Mittel nur aus 2021-2023, systematisch zu hoch, weil 2020 das Tiefjahr war).
ty <- dcast(readRDS(file.path(DIR_CLEAN, "struct_kreis_year.rds"))[, .(ags, year, x = uebernachtungen_je_einw)],
            ags ~ year, value.var = "x")
setnames(ty, c("ags", "y20", "y21", "y22", "y23"))
stopifnot(nrow(ty) == 400, !anyNA(ty[, .(y21, y22, y23)]))
TOUR_RATIO <- ty[!is.na(y20) & y21 > 0, median(y20 / y21)]
ty[, tour_fix := rowMeans(cbind(fifelse(is.na(y20), y21 * TOUR_RATIO, y20), y21, y22, y23))]
cv <- merge(cv, ty[, .(ags, z_ltour_fix = z(log(tour_fix)), tour_2020_ergaenzt = is.na(y20))], by = "ags")

# PCA wie in 19_covariates_pca_cv.R
X <- struct_matrix()
VARS <- setdiff(names(X), c("ags", "state"))
pc <- prcomp(X[, VARS, with = FALSE], center = TRUE, scale. = TRUE)
K_PC <- sum(pc$sdev^2 > 1)
L <- pc$rotation; S <- pc$x
for (j in seq_len(ncol(L))) if (L[which.max(abs(L[, j])), j] < 0) { L[, j] <- -L[, j]; S[, j] <- -S[, j] }
# Kontrolle: gleiche Ladungen wie die gespeicherte Tabelle aus 19
L19 <- fread(file.path(DIR_TAB, "pca_loadings.csv"))
stopifnot(K_PC == 6, max(abs(as.matrix(L19[match(rownames(L), variable), -1]) - L[, seq_len(K_PC)])) < 1e-8)
PCS <- data.table(ags = X$ags, apply(S[, seq_len(K_PC)], 2, z)); setnames(PCS, c("ags", paste0("pc", seq_len(K_PC))))
ZX  <- data.table(ags = X$ags, X[, lapply(.SD, z), .SDcols = VARS]); setnames(ZX, c("ags", paste0("x_", VARS)))
cv <- merge(merge(cv, PCS, by = "ags"), ZX, by = "ags")
stopifnot(nrow(cv) == 400, !anyNA(cv))

SETS <- list(
  K0  = character(0),
  K1  = c("z_sgb2", "z_p65", "z_ltour"),
  K1t = c("z_sgb2", "z_p65", "z_ltour_fix"),
  K2  = c("z_sgb2", "z_p65"),
  K3  = c("pc1", "pc2"),
  K4  = paste0("pc", seq_len(K_PC)),
  K5  = paste0("x_", VARS)
)
saveRDS(list(cv = cv, sets = SETS, tour_ratio = TOUR_RATIO, k_pc = K_PC, pca_var = pc$sdev^2 / sum(pc$sdev^2)),
        file.path(OUT_DIR, "kovariaten.rds"))
SETS <- SETS[env_list("KOV_SETS", names(SETS))]

# ---- 2. Daten wie in 22 ------------------------------------------------------------------------
kw <- merge(readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase %in% WAVES], cv, by = "ags")
wave_data <- function(w) {
  d <- as.data.frame(kw[phase == w])
  d$grp <- factor(d$grp, GR_COARSE); d$state <- factor(d$state); d$ags <- factor(d$ags); d$lpop <- log(d$pop_rki)
  d
}

# ---- 3. Modell wie in 22, Kovariatenblock austauschbar ----------------------------------------
CTRL <- glmmTMBControl(optCtrl = list(iter.max = 5000, eval.max = 10000))
THETA_MAX <- 1e4
TERMS <- c(ktT2_staedtisch = "T2", ktT3_laendl_Verdichtung = "T3", ktT4_duenn_besiedelt = "T4")
a1_formula <- function(covs) as.formula(paste(
  "cases ~ grp + grp:kt + grp:state",
  if (length(covs)) paste0("+ grp:(", paste(covs, collapse = " + "), ")"),
  "+ rr(0 + grp | ags, d = 1) + offset(lpop)"))
stopifnot(identical(deparse(a1_formula(c("z_sgb2", "z_p65", "z_ltour"))),     # K1 = Formel aus 22
                    deparse(cases ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + rr(0 + grp | ags, d = 1) + offset(lpop))))

fit_tmb <- function(f, disp, d, ...) withCallingHandlers(
  glmmTMB(f, dispformula = disp, family = nbinom2, data = d, control = CTRL, ...),
  warning = function(w) {
    m <- conditionMessage(w)
    if (grepl("non-integer counts", m) || grepl("non-positive-definite Hessian", m)) invokeRestart("muffleWarning")
  })
max_grad <- function(m) tryCatch(max(abs(m$sdr$gradient.fixed)), error = function(e) NA_real_)
fit_main <- function(f, d) {                         # Randregel identisch zu 22
  m <- fit_tmb(f, ~ 0 + grp, d)
  bd <- m$fit$par[names(m$fit$par) == "betadisp"]
  free <- list(conv = m$fit$convergence, pdHess = isTRUE(m$sdr$pdHess), theta = setNames(exp(unname(bd)), levels(d$grp)),
               logLik = as.numeric(logLik(m)), max_grad = max_grad(m))
  fix <- bd > log(THETA_MAX)
  if (!isTRUE(m$sdr$pdHess) && !any(fix)) fix <- bd == max(bd)
  if (any(fix)) {
    st <- pmin(bd, log(THETA_MAX)); st[fix] <- log(THETA_MAX)
    m <- fit_tmb(f, ~ 0 + grp, d, start = list(betadisp = unname(st)),
                 map = list(betadisp = factor(ifelse(fix, NA, seq_along(bd)))))
  }
  attr(m, "theta_fix") <- paste(levels(d$grp)[fix], collapse = ", ")
  attr(m, "free") <- free
  m
}

# Wald-Test "Kreistyp-Effekt in allen Altersgruppen gleich" wie in 22 (Differenzen zur ersten Altersgruppe)
wald_equal <- function(b, V, k, terms) {
  C <- do.call(rbind, lapply(terms, function(t) {
    x <- k[term == t]; ref <- match(x$coef[x$grp == GR_COARSE[1]], names(b))
    t(vapply(x$coef[x$grp != GR_COARSE[1]], function(cn) { r <- numeric(length(b)); r[match(cn, names(b))] <- 1; r[ref] <- -1; r },
             numeric(length(b))))
  }))
  cb <- C %*% b; chi2 <- as.numeric(t(cb) %*% solve(C %*% V %*% t(C), cb))
  data.table(chi2 = chi2, df = nrow(C), p = pchisq(chi2, nrow(C), lower.tail = FALSE))
}

extract <- function(m, d, set, w, covs, secs) {
  b <- fixef(m)$cond; V <- vcov(m)$cond
  i <- grep("^grp.+:kt", names(b)); nm <- names(b)[i]
  k <- data.table(grp = sub("^grp(.+):kt.*$", "\\1", nm), term = TERMS[sub("^grp.+:(kt.*)$", "\\1", nm)],
                  est = unname(b[i]), se = unname(sqrt(diag(V)[i])), coef = nm)
  wald <- rbind(wald_equal(b, V, k, TERMS)[, test := "alle Typen"],
                rbindlist(lapply(TERMS, function(t) wald_equal(b, V, k, t)[, test := t])))
  ic <- if (length(covs)) grep(paste0(":(", paste(covs, collapse = "|"), ")$"), names(b)) else integer(0)
  cc <- data.table(grp = sub("^grp(.+):.*$", "\\1", names(b)[ic]), var = sub("^grp.+:", "", names(b)[ic]),
                   est = unname(b[ic]), se = unname(sqrt(diag(V)[ic])))
  th <- unname(predict(m, type = "disp"))
  vk <- VarCorr(m)$cond$ags
  ll <- logLik(m)
  list(set = set, wave = w, covs = covs, conv = m$fit$convergence, msg = m$fit$message, pdHess = isTRUE(m$sdr$pdHess),
       max_grad = max_grad(m), theta_fix = attr(m, "theta_fix"), free = attr(m, "free"),
       logLik = as.numeric(ll), npar = attr(ll, "df"), aic = AIC(m), n_fixef = length(b),
       kt = k[, coef := NULL][], V_kt = V[i, i], wald = wald, cov_coef = cc,
       theta = setNames(tapply(th, d$grp, `[`, 1), levels(d$grp)),
       sd_kreis = setNames(sqrt(diag(vk)), sub("^grp", "", rownames(vk))), secs = secs)
}

# ---- 4. Anpassen (parallel ueber Satz x Welle, fortsetzbar) ----------------------------------
jobs <- CJ(set = names(SETS), wave = WAVES, sorted = FALSE)
jobs[, file := file.path(OUT_DIR, sprintf("fit_%s_%s.rds", set, wave))]
jobs[, n_cov := lengths(SETS[set])]
setorder(jobs, -n_cov, wave)                              # grosse Modelle zuerst (Lastverteilung)
todo <- if (REFIT) jobs else jobs[!file.exists(file)]
cat(sprintf("%d Anpassungen (%d bereits vorhanden), %d Kerne\n", nrow(todo), nrow(jobs) - nrow(todo), CORES))

run_job <- function(j) {
  s <- todo$set[j]; w <- todo$wave[j]; covs <- SETS[[s]]
  t0 <- Sys.time()
  res <- tryCatch({
    d <- wave_data(w)
    m <- fit_main(a1_formula(covs), d)
    extract(m, d, s, w, covs, as.numeric(difftime(Sys.time(), t0, units = "secs")))
  }, error = function(e) list(set = s, wave = w, covs = covs, error = conditionMessage(e)))
  saveRDS(res, todo$file[j])
  sprintf("%s %s: %s (%.0f s)", s, w, if (is.null(res$error)) sprintf("conv %d, pdHess %s, theta_fix [%s]",
          res$conv, res$pdHess, res$theta_fix) else paste("FEHLER", res$error),
          as.numeric(difftime(Sys.time(), t0, units = "secs")))
}
if (nrow(todo)) {
  t_all <- Sys.time()
  log <- mclapply(seq_len(nrow(todo)), run_job, mc.cores = CORES, mc.preschedule = FALSE)
  cat(unlist(log), sep = "\n")
  cat(sprintf("Gesamtlaufzeit: %.1f min\n", as.numeric(difftime(Sys.time(), t_all, units = "mins"))))
}
