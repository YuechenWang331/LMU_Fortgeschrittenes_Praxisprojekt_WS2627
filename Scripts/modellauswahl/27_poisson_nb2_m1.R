# Deskriptive Diagnose zur Verteilungsfamilie in den 56 getrennten m1-GLMs.
# Aufruf aus dem Repo-Wurzelordner mit Rscript --vanilla Scripts/modellauswahl/27_poisson_nb2_m1.R

source("Scripts/modellauswahl/00_setup.R")
source("Scripts/modellauswahl/00_theme.R")

phases <- readRDS(file.path(DIR_CLEAN, "waves.rds"))
waves <- phases$phases[type == "Welle", id]
panel <- readRDS(file.path(DIR_CLEAN, "covid_wave_kreis.rds"))
panel <- merge(panel[phase %in% waves], model_covariates(), by = "ags")
panel[, state := factor(state)]
reference_m1 <- readRDS(file.path(DIR_CLEAN, "model_nb.rds"))

stopifnot(
  length(waves) == 8L, length(GR_COARSE) == 7L,
  setequal(as.character(panel$grp), GR_COARSE),
  nrow(panel) == 22400L, uniqueN(panel$ags) == 400L,
  !anyDuplicated(panel, by = c("phase", "grp", "ags")),
  levels(panel$kt)[1L] == "T1_Grossstadt",
  levels(panel$state)[1L] == "01"
)

control <- glm.control(maxit = 100)

fit_recorded <- function(expr) {
  warnings <- character()
  fit <- withCallingHandlers(
    quiet_nonint(expr),
    warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  list(fit = fit, warnings = paste(unique(warnings), collapse = " | "))
}

compare_cell <- function(w, age) {
  d <- panel[phase == w & grp == age]
  stopifnot(nrow(d) == 400L, all(is.finite(d$cases) & d$cases >= 0),
            all(is.finite(d$pop_rki) & d$pop_rki > 0))

  p <- fit_recorded(glm(F_M1, data = d, family = stats::poisson(link = "log"),
                        control = control, na.action = na.fail))
  nb <- fit_recorded(MASS::glm.nb(F_M1, data = d, link = log,
                                 control = control, na.action = na.fail))
  poisson <- p$fit
  nb2 <- nb$fit
  df <- df.residual(poisson)
  mu <- fitted(poisson)
  terms <- grep("^kt", names(coef(poisson)), value = TRUE)

  stopifnot(
    nobs(poisson) == nrow(d), nobs(nb2) == nrow(d),
    identical(model.matrix(poisson), model.matrix(nb2)),
    identical(model.offset(model.frame(poisson)), model.offset(model.frame(nb2))),
    df == df.residual(nb2), df > 0, length(terms) == 3L,
    all(is.finite(mu) & mu > 0), is.finite(nb2$theta), nb2$theta > 0
  )

  pearson_poisson <- residuals(poisson, type = "pearson")
  pearson_nb2 <- residuals(nb2, type = "pearson")
  se_poisson <- summary(poisson)$coefficients[terms, "Std. Error"]
  se_nb2 <- summary(nb2)$coefficients[terms, "Std. Error"]
  stopifnot(all(is.finite(c(pearson_poisson, pearson_nb2))),
            all(is.finite(c(se_poisson, se_nb2)) & c(se_poisson, se_nb2) > 0))

  # Die Reproduktion prüft auch, ob je m1-Zelle dieselben Kreise verwendet werden.
  m1_fit <- reference_m1$fits[spec == "m1" & wave == w & grp == age]
  m1_resid <- reference_m1$resid[wave == w & grp == age]
  m1_resid <- m1_resid[match(d$ags, m1_resid$ags)]
  m1_coef <- reference_m1$coefs[spec == "m1" & wave == w & grp == age & term %in% terms]
  m1_coef <- m1_coef[match(terms, m1_coef$term)]
  stopifnot(
    nrow(m1_fit) == 1L, m1_fit$n == nrow(d), identical(m1_resid$ags, d$ags),
    identical(m1_coef$term, terms),
    isTRUE(all.equal(unname(pearson_nb2), m1_resid$pearson, tolerance = 1e-8)),
    isTRUE(all.equal(unname(coef(nb2)[terms]), m1_coef$estimate, tolerance = 1e-8)),
    isTRUE(all.equal(unname(se_nb2), m1_coef$se, tolerance = 1e-8)),
    isTRUE(all.equal(c(nb2$theta, AIC(nb2)), c(m1_fit$theta, m1_fit$aic), tolerance = 1e-8))
  )

  # R bewertet nicht ganzzahlige Fälle unter der Poisson-Massenfunktion mit Null.
  # Die Gamma-Fortsetzung entspricht der stetigen Auswertung in MASS::glm.nb.
  loglik_poisson_gamma <- sum(d$cases * log(mu) - mu - lgamma(d$cases + 1))
  aic_poisson_gamma <- -2 * loglik_poisson_gamma + 2 * poisson$rank
  aic_nb2_gamma <- AIC(nb2)
  aic_poisson_regular <- AIC(poisson)
  if (is.finite(aic_poisson_regular)) {
    stopifnot(isTRUE(all.equal(aic_poisson_gamma, aic_poisson_regular, tolerance = 1e-8)))
  }

  diagnostics <- data.table(
    wave = w, grp = age, n = nrow(d), df_residual = df,
    n_fractional_cases = sum(abs(d$cases - round(d$cases)) > 1e-8),
    pearson_disp_poisson = sum(pearson_poisson^2) / df,
    pearson_disp_nb2 = sum(pearson_nb2^2) / df,
    theta_nb2 = nb2$theta,
    aic_poisson_regular_finite = is.finite(aic_poisson_regular),
    aic_poisson_gamma = aic_poisson_gamma, aic_nb2_gamma = aic_nb2_gamma,
    delta_aic_poisson_minus_nb2 = aic_poisson_gamma - aic_nb2_gamma,
    converged_poisson = poisson$converged, converged_nb2 = nb2$converged,
    boundary_poisson = poisson$boundary, boundary_nb2 = nb2$boundary,
    warning_poisson = p$warnings, warning_nb2 = nb$warnings,
    theta_warning_nb2 = if (is.null(nb2$th.warn)) "" else nb2$th.warn
  )
  coefficients <- data.table(
    wave = w, grp = age, term = terms,
    estimate_poisson = unname(coef(poisson)[terms]), estimate_nb2 = unname(coef(nb2)[terms]),
    se_poisson = unname(se_poisson), se_nb2 = unname(se_nb2),
    se_ratio_nb2_over_poisson = unname(se_nb2 / se_poisson)
  )
  list(diagnostics = diagnostics, coefficients = coefficients)
}

grid <- CJ(wave = waves, grp = GR_COARSE, sorted = FALSE)
results <- Map(compare_cell, grid$wave, grid$grp)
comparison <- rbindlist(lapply(results, `[[`, "diagnostics"))
coefficients <- rbindlist(lapply(results, `[[`, "coefficients"))

dispersion <- melt(comparison, id.vars = c("wave", "grp"),
                   measure.vars = c("pearson_disp_poisson", "pearson_disp_nb2"),
                   variable.name = "family", value.name = "pearson_disp")
dispersion[, family := factor(family, labels = c("Poisson", "NB2"))]
dispersion_summary <- dispersion[, .(
  n = .N, minimum = min(pearson_disp),
  q25 = quantile(pearson_disp, 0.25), median = median(pearson_disp),
  q75 = quantile(pearson_disp, 0.75), maximum = max(pearson_disp),
  n_gt_1 = sum(pearson_disp > 1), n_gt_2 = sum(pearson_disp > 2),
  n_gt_5 = sum(pearson_disp > 5), n_gt_10 = sum(pearson_disp > 10)
), by = family]

dir.create(DIR_TAB, recursive = TRUE, showWarnings = FALSE)
dir.create(DIR_FIG, recursive = TRUE, showWarnings = FALSE)
fwrite(comparison, file.path(DIR_TAB, "poisson_nb2_m1_comparison.csv"))
fwrite(dispersion_summary, file.path(DIR_TAB, "poisson_nb2_m1_dispersion_summary.csv"))
fwrite(coefficients, file.path(DIR_TAB, "poisson_nb2_m1_kreistyp_se.csv"))

dispersion[, `:=`(
  wave = factor(wave, levels = waves),
  grp = factor(grp, levels = rev(GR_COARSE), labels = rev(sub("-", "–", GR_COARSE, fixed = TRUE))),
  label = formatC(pearson_disp, format = "f", digits = 2, decimal.mark = ",")
)]
fill_limits <- c(min(0.8, dispersion$pearson_disp), max(50, dispersion$pearson_disp))
fill_breaks <- c(1, 2, 5, 10, 20, 50, 100, 200, 500)
heatmaps <- ggplot(dispersion, aes(wave, grp, fill = pearson_disp)) +
  geom_tile(colour = "white", linewidth = 0.7) +
  geom_text(aes(label = label), colour = "#13242e", size = 3.6) +
  facet_wrap(vars(family), nrow = 1) +
  scale_fill_gradientn(
    colours = c("#cbdfea", "#f5f9fa", "#f6e8d6", "#efc491", "#dd945f"),
    values = scales::rescale(log10(c(fill_limits[1], 1, 2, 10, fill_limits[2]))),
    limits = fill_limits, breaks = fill_breaks, labels = lab_de, transform = "log10"
  ) +
  labs(
    title = "Pearson-Dispersion in den m1-Modellen",
    subtitle = "Poisson und NB2 mit gleicher Datenbasis und Modellspezifikation je Welle und Altersgruppe",
    x = "Welle", y = "Altersgruppe", fill = "Pearson-Dispersion",
    caption = "Gemeinsamer logarithmischer Farbmaßstab mit Referenzwert 1."
  ) +
  theme_proj(base_size = 12) +
  theme(panel.grid = element_blank(), panel.spacing.x = grid::unit(1.4, "lines")) +
  guides(fill = guide_colourbar(barwidth = grid::unit(9, "cm")))
save_fig(heatmaps, "fig35_poisson_nb2_m1_dispersion.png", 15.5, 6)

print(dispersion_summary)
cat("Reproduzierte m1-Zellen:", nrow(comparison), "\n")
cat("Verglichene Kreistyp-Standardfehler:", nrow(coefficients), "\n")
