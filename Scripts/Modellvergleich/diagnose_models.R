# Run after fit_models.R from the repository root.
source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages(library(glmmTMB))

out <- "results/Modellvergleich"
sample <- readRDS(file.path(out, "a1_sample.rds"))
verification <- fread(file.path(out, "sample_verification.csv"))
conv <- fread(file.path(out, "convergence.csv"))

# Use A1's row-standardized adjacency and permutation seed.
nb <- readRDS(file.path(DIR_CLEAN, "kreis_nb.rds"))
degree <- lengths(nb$nb)
adj <- Matrix::sparseMatrix(i = rep(seq_along(degree), degree), j = unlist(nb$nb),
                            x = rep(1 / degree, degree))
set.seed(20261121)
perm <- replicate(999, sample.int(length(degree)))

age_checks <- list()
model_checks <- list()
pdf(file.path(out, "residual_plots.pdf"), width = 11, height = 8)
tryCatch({
  for (w in unique(sample$phase)) {
    d <- sample[phase == w]
    fits <- readRDS(file.path(out, paste0(w, "_models.rds")))
    district <- match(d$ags, nb$ags)
    age <- match(d$grp, GR_COARSE)
    cell <- cbind(district, age)
    stopifnot(!anyNA(cell), all(table(district, age) == 1L))

    for (model in names(fits)) {
      m <- fits[[model]]
      frame <- model.frame(m)
      stopifnot(identical(rownames(frame), paste(w, d$ags, d$grp, sep = "/")),
                identical(frame$grp, d$grp))
      y <- model.response(frame)
      mu <- fitted(m)
      sigma_e <- predict(m, type = "disp")
      r <- (y - mu) / sigma_e

      # Whiten marginal residuals using the fitted covariance within each district.
      within <- VarCorr(m)$cond$ags
      if (model != "LMM4") {
        within <- matrix(within[1, 1], length(GR_COARSE), length(GR_COARSE))
      } else {
        groups <- paste0("grp", GR_COARSE)
        within <- within[groups, groups]
      }
      sigma_by_age <- sigma_e[match(GR_COARSE, d$grp)]
      root <- chol(within + diag(sigma_by_age^2))
      marginal <- matrix(NA_real_, length(degree), length(GR_COARSE))
      marginal[cell] <- y - predict(m, re.form = NA)
      white <- t(forwardsolve(t(root), t(marginal)))
      exact_loglik <- sum(dnorm(white, log = TRUE)) - nrow(white) * sum(log(diag(root)))
      loglik_difference <- as.numeric(logLik(m)) - exact_loglik

      district_r <- as.vector(rowsum(r, district)) / length(GR_COARSE)
      z <- district_r - mean(district_r)
      denom <- sum(z^2)
      moran <- sum(z * (adj %*% z)) / denom
      z_perm <- matrix(z[perm], nrow = length(degree))
      perm_moran <- colSums(z_perm * as.matrix(adj %*% z_perm)) / denom

      key <- paste(w, model, sep = "/")
      age_checks[[key]] <- data.table(age_group = d$grp, r, sigma_e, mu, pop = d$pop_rki)[
        , .(residual_sd = sigma_e[1], conditional_residual_mean = mean(r),
            conditional_residual_sd = sd(r), absolute_residual_over_3 = sum(abs(r) > 3),
            spearman_abs_residual_fitted = cor(abs(r), mu, method = "spearman"),
            spearman_abs_residual_population = cor(abs(r), pop, method = "spearman")),
        by = age_group][, `:=`(wave = w, model = model)]
      model_checks[[key]] <- data.table(
        wave = w, model = model, negative_fitted = sum(mu < 0),
        loglik_minus_exact_gaussian = loglik_difference,
        whitened_skewness = mean((white - mean(white))^3) / sd(as.vector(white))^3,
        whitened_outside_3sd = mean(abs(white) > 3),
        max_abs_whitened_age_correlation = max(abs(cor(white)[lower.tri(within)])),
        moran_i = moran, moran_p_positive = (1 + sum(perm_moran >= moran)) / (1 + ncol(perm))
      )

      par(mfrow = c(2, 2), oma = c(0, 0, 2, 0), mar = c(4, 4, 2, 1))
      qqnorm(as.vector(white), main = "Whitened marginal residuals", pch = 16, cex = 0.35)
      abline(0, 1, col = "firebrick")
      plot(mu, r, xlab = "Conditional fitted value", ylab = "Standardized residual",
           main = "Residuals vs fitted", pch = 16, cex = 0.35)
      abline(h = 0, col = "firebrick")
      boxplot(r ~ d$grp, xlab = "Age group", ylab = "Standardized residual",
              main = "Residuals by age")
      abline(h = 0, col = "firebrick")
      plot(log10(d$pop_rki), r, xlab = "log10(RKI population)", ylab = "Standardized residual",
           main = "Residuals vs population", pch = 16, cex = 0.35)
      abline(h = 0, col = "firebrick")
      scale <- if (model %in% c("LMM1", "LMM2")) "Incidence per 100,000" else "log1p(incidence per 100,000)"
      mtext(paste(w, model, scale, sep = " | "), outer = TRUE, font = 2)
    }
  }
}, finally = invisible(dev.off()))

fwrite(rbindlist(age_checks), file.path(out, "residuals_by_age.csv"))
fwrite(rbindlist(model_checks), file.path(out, "residual_diagnostics.csv"))

stopifnot(nrow(verification) == 32L, all(verification$same_rows & verification$same_design),
          all(verification$missing_rows == 0), nrow(conv) == 32L,
          all(abs(rbindlist(model_checks)$loglik_minus_exact_gaussian) < 1e-5))
nested <- dcast(conv, wave ~ model, value.var = "logLik")
stopifnot(all(nested$LMM2 >= nested$LMM1 - 1e-6), all(nested$LMM4 >= nested$LMM3 - 1e-6))
