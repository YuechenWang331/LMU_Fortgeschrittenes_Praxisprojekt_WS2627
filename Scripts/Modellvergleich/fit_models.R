# Run from the repository root after the A1 data preparation.
source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages(library(glmmTMB))
options(contrasts = c("contr.treatment", "contr.poly"))

out <- "results/Modellvergleich"
dir.create(out, recursive = TRUE, showWarnings = FALSE)

phases <- readRDS(file.path(DIR_CLEAN, "waves.rds"))$phases[type == "Welle"]
waves <- phases$id
kreis <- readRDS(file.path(DIR_CLEAN, "kreis_key.rds"))
wave_data <- readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))[phase %in% waves]
cv <- model_covariates()
stopifnot(identical(waves, paste0("W", 1:8)), !anyDuplicated(cv$ags))
kw <- merge(wave_data, cv[, .(ags, kt, z_sgb2, z_p65, z_ltour)], by = "ags")

fixed <- ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour)
a1_formula <- update(fixed, cases ~ . + offset(lpop))
formulas <- list(
  LMM1 = update(fixed, cuminc ~ . + (1 | ags)),
  LMM2 = update(fixed, cuminc ~ . + (1 | ags)),
  LMM3 = update(fixed, log1p(cuminc) ~ . + (1 | ags)),
  LMM4 = update(fixed, log1p(cuminc) ~ . + rr(0 + grp | ags, d = 1))
)
ctrl <- glmmTMBControl(optCtrl = list(iter.max = 5000, eval.max = 10000),
                       rank_check = "stop")

manifest <- list()
verification <- list()
convergence <- list()

for (w in waves) {
  d <- as.data.frame(kw[phase == w])
  d$grp <- factor(d$grp, GR_COARSE)
  d$state <- factor(d$state)
  d$ags <- factor(d$ags)
  d$lpop <- log(d$pop_rki)
  rownames(d) <- paste(w, d$ags, d$grp, sep = "/")

  # Preserve A1's prepared rows, including its allocation of unknown-age cases.
  a1_rows <- model.frame(a1_formula, d, na.action = na.fail)
  expected <- wave_data[phase == w]
  stopifnot(
    nrow(d) == nrow(expected), nrow(d) == 2800L,
    identical(sort(levels(d$ags)), sort(kreis$ags)),
    all(table(d$ags, d$grp) == 1L), identical(levels(d$state), names(STATES)),
    identical(d$state, factor(kreis$state[match(d$ags, kreis$ags)])),
    levels(d$kt)[1L] == "T1_Grossstadt",
    all(is.finite(d$cases) & d$cases >= 0),
    all(is.finite(d$pop_rki) & d$pop_rki > 0),
    all(is.finite(d$cuminc) & d$cuminc >= 0),
    isTRUE(all.equal(d$cuminc, 1e5 * d$cases / d$pop_rki)),
    all(d$n_weeks == phases[id == w, weeks])
  )
  x <- model.matrix(a1_formula, a1_rows)
  stopifnot(ncol(x) == 154L, qr(x)$rank == ncol(x), all(is.finite(x)))

  manifest[[w]] <- d[c("phase", "ags", "grp", "state", "kt", "cases", "pop_rki",
                       "cuminc", "z_sgb2", "z_p65", "z_ltour")]
  fits <- list()
  for (model in names(formulas)) {
    f <- formulas[[model]]
    disp <- if (model == "LMM1") ~ 1 else ~ 0 + grp
    y <- if (model %in% c("LMM1", "LMM2")) d$cuminc else log1p(d$cuminc)

    # Start on the response scale using the fixed-effects fit.
    initial <- lm.fit(x, y)
    sd_by_age <- tapply(initial$residuals, d$grp, sd)
    start <- list(beta = unname(initial$coefficients),
                  betadisp = log(if (model == "LMM1") var(initial$residuals)
                                 else unname(sd_by_age^2)),
                  theta = log(sd(initial$residuals) / 2))
    if (model == "LMM4") {
      # Equal loadings reproduce the LMM3 covariance at initialization.
      start <- list(beta = unname(fixef(fits$LMM3)$cond),
                    betadisp = unname(fixef(fits$LMM3)$disp),
                    theta = rep(sqrt(VarCorr(fits$LMM3)$cond$ags[1, 1]),
                                length(GR_COARSE)))
    }

    warnings <- character()
    # Store the call arguments so predictions also work in a fresh R session.
    m <- withCallingHandlers(
      do.call("glmmTMB", list(formula = f, data = d, family = gaussian(),
                            dispformula = disp, REML = FALSE, na.action = na.fail,
                            start = start, control = ctrl)),
      warning = function(cnd) {
        warnings <<- c(warnings, conditionMessage(cnd))
        invokeRestart("muffleWarning")
      }
    )
    frame <- model.frame(m)
    same_rows <- identical(rownames(frame), rownames(a1_rows)) && nobs(m) == nrow(d)
    same_design <- identical(model.matrix(m), x)
    stopifnot(same_rows, same_design, identical(unname(model.response(frame)), y),
              is.null(model.offset(frame)), is.null(model.weights(frame)))

    v <- VarCorr(m)$cond$ags
    residual_sd <- predict(m, type = "disp")
    sd_groups <- if (model == "LMM1") rep("all", nrow(d)) else d$grp
    stopifnot(all(is.finite(residual_sd) & residual_sd > 0),
              all(tapply(residual_sd, sd_groups, function(s) length(unique(s))) == 1L),
              qr(v)$rank == 1L)
    key <- paste(w, model, sep = "/")
    verification[[key]] <- data.table(
      wave = w, model = model, start = phases[id == w, start], end = phases[id == w, end],
      weeks = phases[id == w, weeks], a1_rows = nrow(a1_rows), fitted_rows = nobs(m),
      districts = nlevels(d$ags), age_groups = nlevels(d$grp), fixed_columns = ncol(x),
      missing_rows = nrow(expected) - nobs(m), same_rows = same_rows, same_design = same_design
    )
    gradient <- m$sdr$gradient.fixed
    convergence[[key]] <- data.table(
      wave = w, model = model, code = m$fit$convergence, message = m$fit$message,
      positive_hessian = isTRUE(m$sdr$pdHess),
      max_abs_gradient = max(abs(gradient)),
      max_abs_se_scaled_gradient = if (isTRUE(m$sdr$pdHess))
        max(abs(gradient * sqrt(diag(m$sdr$cov.fixed)))) else NA_real_,
      iterations = m$fit$iterations, logLik = as.numeric(logLik(m)),
      warnings = paste(unique(warnings), collapse = " | ")
    )
    fits[[model]] <- m
  }
  saveRDS(fits, file.path(out, paste0(w, "_models.rds")))
  cat(w, "\n", sep = "")
}

saveRDS(rbindlist(manifest), file.path(out, "a1_sample.rds"))
fwrite(rbindlist(verification), file.path(out, "sample_verification.csv"))
fwrite(rbindlist(convergence), file.path(out, "convergence.csv"))
writeLines(capture.output(sessionInfo()), file.path(out, "session_info.txt"))
