# Run from the repository root. Each wave uses the same held-out districts.
source("Scripts/Modellvergleich/comparison_setup.R")
set.seed(20261128)
districts <- unique(kw[, .(ags, state, kt)])
setorder(districts, state, ags)
districts[, fold := rep(sample.int(5), length.out = .N)[sample.int(.N)], by = state]
# A singleton state's coefficient cannot be estimated when its district is held out.
districts[, scoreable := .N > 1L, by = state]
stopifnot(nrow(districts) == 400L, uniqueN(districts$ags) == 400L)
fwrite(districts, file.path(comparison, "cv_folds.csv"))

# Optimize the exact Gaussian likelihood after estimating the shared-design age means by OLS.
gaussian_covariances <- function(d, x) {
  raw <- lm.fit(x, d$cuminc)
  transformed <- lm.fit(x, log1p(d$cuminc))
  rows <- cbind(as.integer(d$ags), as.integer(d$grp))
  stopifnot(all(table(d$ags, d$grp) == 1L))
  fits <- list()
  for (model in model_names[model_names != "A1"]) {
    fit <- if (model %in% c("LMM1", "LMM2")) raw else transformed
    e <- matrix(0, nlevels(d$ags), length(GR_COARSE))
    e[rows] <- fit$residuals
    s <- crossprod(e) / nrow(e)
    p <- ncol(e)
    mean_variance <- sum(s) / p
    remaining <- (sum(diag(s)) - mean_variance) / (p - 1)
    tau <- max(0, (mean_variance - remaining) / p)
    if (model == "LMM1") {
      variance <- if (tau == 0) mean(diag(s)) else remaining
      load <- rep(sqrt(tau), p)
      code <- 0L
    } else {
      rank1 <- model == "LMM4"
      lambda <- if (rank1) fits$LMM3$load else max(sqrt(tau), sqrt(mean(diag(s))) / 100)
      initial_variance <- if (rank1) fits$LMM3$variance else pmax(diag(s) - tau, diag(s) / 10)
      objective <- function(par, gradient = FALSE) {
        variance <- exp(par[seq_len(p)])
        load <- if (rank1) par[-seq_len(p)] else rep(exp(par[p + 1]), p)
        root <- chol(diag(variance) + tcrossprod(load))
        inverse <- chol2inv(root)
        if (!gradient) return(sum(log(diag(root))) + sum(inverse * s) / 2)
        g <- inverse - inverse %*% s %*% inverse
        loading_gradient <- as.vector(g %*% load)
        c(diag(g) * variance / 2, if (rank1) loading_gradient else sum(loading_gradient * load))
      }
      start <- c(log(initial_variance), if (rank1) lambda else log(lambda))
      optimum <- optim(start, objective, function(z) objective(z, TRUE), method = "BFGS",
                       control = list(maxit = 3000, reltol = 1e-12))
      stopifnot(optimum$convergence == 0, max(abs(objective(optimum$par, TRUE))) < 0.001)
      variance <- exp(optimum$par[seq_len(p)])
      load <- if (rank1) optimum$par[-seq_len(p)] else rep(exp(optimum$par[p + 1]), p)
      code <- optimum$convergence
    }
    fits[[model]] <- list(beta = fit$coefficients, variance = rep_len(variance, p), load = load, code = code)
  }
  fits
}

# Integrate over a new district on a fine grid to resolve narrow NB distributions.
z <- seq(-8, 8, by = 0.04)
normal_weights <- dnorm(z) / sum(dnorm(z))
nb_interval <- function(eta, random_sd, theta) {
  mu <- exp(outer(random_sd, z) + eta)
  quantile <- function(prob) {
    lo <- rep(-1, length(eta))
    hi <- pmax(1, ceiling(exp(eta + 4 * random_sd) * 3))
    cdf <- function(k) as.vector(matrix(pnbinom(k, mu = mu, size = theta), nrow(mu)) %*% normal_weights)
    while (any(i <- cdf(hi) < prob)) hi[i] <- hi[i] * 2
    while (any(hi - lo > 1)) {
      mid <- floor((hi + lo) / 2)
      pass <- cdf(mid) >= prob
      hi[pass] <- mid[pass]
      lo[!pass] <- mid[!pass]
    }
    hi
  }
  cbind(quantile(0.025), quantile(0.975))
}

# Verify the profiled Gaussian coefficients and covariance against the existing full fits.
for (w in WAVES) {
  d <- wave_sample(w)
  fitted <- readRDS(file.path(out, paste0(w, "_models.rds")))
  profiled <- gaussian_covariances(d, offset_model(d))
  for (nm in names(fitted)) {
    m <- fitted[[nm]]
    p <- profiled[[nm]]
    residual <- predict(m, type = "disp")[match(GR_COARSE, d$grp)]^2
    v <- district_cov(m) + diag(residual)
    candidate <- tcrossprod(p$load) + diag(p$variance)
    stopifnot(max(abs(p$beta - fixef(m)$cond)) / sd(model.response(model.frame(m))) < 0.001,
              norm(candidate - v, "F") / norm(v, "F") < 0.001)
  }
}

jobs <- CJ(wave = WAVES, fold = 1:5)
parts <- parallel::mclapply(seq_len(nrow(jobs)), function(j) {
  w <- jobs$wave[j]
  fold_id <- jobs$fold[j]
  d <- wave_sample(w)
  fold_index <- match(d$ags, districts$ags)
  held <- districts$fold[fold_index] == fold_id
  train <- droplevels(d[!held, ])
  test <- d[held & districts$scoreable[fold_index], ]
  stopifnot(!any(test$ags %in% train$ags), all(test$state %in% train$state))
  test$state <- factor(test$state, levels(train$state))
  test$kt <- factor(test$kt, levels(train$kt))
  for (v in c("z_sgb2", "z_p65", "z_ltour")) {
    district_values <- train[[v]][!duplicated(train$ags)]
    center <- mean(district_values)
    spread <- sd(district_values)
    train[[v]] <- (train[[v]] - center) / spread
    test[[v]] <- (test[[v]] - center) / spread
  }
  x <- offset_model(train)
  xt <- offset_model(test)
  stopifnot(identical(colnames(xt), colnames(x)), qr(x)$rank == ncol(x))
  age <- match(test$grp, GR_COARSE)
  gaussian <- gaussian_covariances(train, x)
  a1 <- run_a1(train)
  stopifnot(identical(x, model.matrix(a1)), identical(rownames(train), rownames(model.frame(a1))),
            identical(unname(model.offset(model.frame(a1))), unname(train$lpop)))
  # Pointwise prediction intervals condition on fitted parameters.
  result <- rbindlist(lapply(model_names, function(nm) {
    if (nm == "A1") {
      eta <- as.vector(xt %*% fixef(a1)$cond) + test$lpop
      variance <- diag(district_cov(a1))[age]
      theta <- exp(unname(fixef(a1)$disp))[age]
      estimate <- exp(eta + variance / 2) / test$pop_rki * 1e5
      interval <- nb_interval(eta, sqrt(variance), theta) / test$pop_rki * 1e5
    } else {
      fit <- gaussian[[nm]]
      eta <- as.vector(xt %*% fit$beta)
      variance <- (fit$variance + fit$load^2)[age]
      interval <- cbind(eta + qnorm(0.025) * sqrt(variance), eta + qnorm(0.975) * sqrt(variance))
      estimate <- eta
      if (nm %in% c("LMM3", "LMM4")) {
        estimate <- expm1(eta + variance / 2)
        interval <- expm1(interval)
      }
    }
    data.table(wave = w, fold = fold_id, ags = as.character(test$ags), age_group = test$grp,
               model = nm, observed = test$cuminc, predicted = estimate,
               lower95 = interval[, 1], upper95 = interval[, 2])
  }))
  cat(w, "fold", fold_id, "\n")
  list(predictions = result, fit = data.table(wave = w, fold = fold_id, train_rows = nrow(train),
       held_rows = sum(held), scored_rows = nrow(test), fixed_columns = ncol(x),
       a1_optimizer_code = a1$fit$convergence, a1_theta_fixed = attr(a1, "theta_fix")))
}, mc.cores = workers, mc.preschedule = FALSE, mc.set.seed = FALSE)
stopifnot(all(vapply(parts, is.list, logical(1))))
pred <- rbindlist(lapply(parts, "[[", "predictions"))
stopifnot(!anyDuplicated(pred, by = c("wave", "ags", "age_group", "model")),
          all(is.finite(pred$predicted) & pred$lower95 <= pred$upper95),
          all(pred[, .N, by = .(wave, model)]$N == sum(districts$scoreable) * length(GR_COARSE)))
fwrite(rbindlist(lapply(parts, "[[", "fit")), file.path(comparison, "cv_fit_checks.csv"))
fwrite(pred, file.path(comparison, "cv_predictions.csv.gz"))
pred[, `:=`(error = predicted - observed, covered = observed >= lower95 & observed <= upper95)]
metrics <- function(groups) pred[, .(n = .N, mae = mean(abs(error)), rmse = sqrt(mean(error^2)),
  bias = mean(error), coverage95 = mean(covered), negative_predictions = sum(predicted < 0),
  negative_interval_lower = sum(lower95 < 0), mean_interval_width = mean(upper95 - lower95)), by = groups]
fwrite(metrics(c("model", "wave", "age_group")), file.path(comparison, "cv_by_wave_age.csv"))
fwrite(metrics(c("model", "wave")), file.path(comparison, "cv_by_wave.csv"))
fwrite(metrics("model"), file.path(comparison, "cv_overall.csv"))
