# Calibrate calendar-lag Pearson ACFs under saved models. The modes option reconditions latent effects.
source("Scripts/Temporal_Autokorrelation/validation_setup.R")
args <- commandArgs(TRUE)
if (length(args) != 3L || !args[1L] %in% c("quick", "modes") || !args[2L] %in% validation_waves)
  stop("Usage: Rscript simulate_residual_acf.R quick|modes W8|W1|W5 replicates")
method <- args[1L]
w <- args[2L]
B <- as.integer(args[3L])
stopifnot(is.finite(B), B >= 2L)
m <- read_ar(w)
d <- ar_sample(w, read_b1(w))
check_b1_frame(m, d)
parameters <- m$obj$env$parList(m$fit$par, par = m$fit$parfull)
parameters$beta <- as.vector(fixef(m)$cond)
parameters$betadisp <- as.vector(fixef(m)$disp)
parameters$theta <- as.vector(getME(m, "theta"))
ind <- attr(m, "ar1_parameter_index")
load <- getME(m, "theta")[ind$ags]
ar <- VarCorr(m)$cond$kreis_age
sigma <- unname(attr(ar, "stddev")[1L])
rho <- unname(attr(ar, "correlation")[1L, 2L])
theta_nb <- exp(as.vector(fixef(m)$disp))[as.integer(d$grp)]
eta <- as.vector(getME(m, "X") %*% fixef(m)$cond) + d$lpop
rank_scores <- ranef(m, condVar = FALSE)$cond$ags
rank_term <- rank_scores[[1L]][match(d$ags, rownames(rank_scores))] * load[as.integer(d$grp)]
mu_fit <- as.vector(fitted(m))
mu_marginal <- exp(eta + rank_term + sigma^2 / 2)
var_marginal <- mu_marginal + mu_marginal^2 * ((1 + 1 / theta_nb) * exp(sigma^2) - 1)
pearson <- function(y, mu) (y - mu) / sqrt(mu + mu^2 / theta_nb)
series <- as.integer(d$kreis_age)
week <- as.integer(d$ar_week)
D <- nlevels(d$ags)
T <- nlevels(d$ar_week)
age_tables <- lapply(split(seq_len(nrow(d)), d$grp), function(i) {
  x <- matrix(NA_integer_, D, T)
  x[cbind(as.integer(d$ags[i]), week[i])] <- i
  stopifnot(!anyNA(x))
  x
})
lags <- c(7L, 14L, 28L)
calendar <- as.numeric(as.Date(levels(d$ar_week)))
pairs <- outer(calendar, calendar, function(a, b) b - a)
time_pairs <- lapply(lags, function(lag) which(pairs == lag, arr.ind = TRUE))
acf <- function(r) {
  per_age <- rbindlist(lapply(names(age_tables), function(age) {
    i <- age_tables[[age]]
    x <- sweep(matrix(r[i], D, T), 2L, colMeans(matrix(r[i], D, T)))
    data.table(grp = age, lag_days = lags, rho = vapply(time_pairs, function(pair) {
      a <- x[, pair[, 1L], drop = FALSE]
      b <- x[, pair[, 2L], drop = FALSE]
      sum(a * b) / sqrt(sum(a^2) * sum(b^2))
    }, 0.0))
  }))
  rbind(per_age, per_age[, .(grp = "Age median", rho = median(rho)), by = lag_days])
}
ar_path <- function() {
  z <- matrix(0, nlevels(d$kreis_age), T)
  z[, 1L] <- rnorm(nrow(z), sd = sigma)
  for (j in 2:T) z[, j] <- rho * z[, j - 1L] + rnorm(nrow(z), sd = sigma * sqrt(1 - rho^2))
  z[cbind(series, week)]
}

if (method == "modes") {
  # Keep one beta coordinate available to TMB and evaluate it at its saved value.
  # The inner optimization re-estimates all Kreis and AR modes. There is no outer parameter optimization.
  data_tmb <- m$obj$env$data
  data_tmb$whichPredict <- as.numeric(seq_len(nrow(d)))
  mapped <- list(beta = factor(c(1L, rep(NA_integer_, length(parameters$beta) - 1L))),
    betadisp = factor(rep(NA_integer_, length(parameters$betadisp))),
    theta = factor(rep(NA_integer_, length(parameters$theta))))
  refit_modes <- function(y, use_saved_modes = FALSE) {
    data_tmb$yobs <- as.numeric(y)
    start <- parameters
    if (!use_saved_modes) start$b[] <- 0
    obj <- TMB::MakeADFun(data_tmb, start, map = mapped, random = "b",
      DLL = "glmmTMB", silent = TRUE, inner.control = list(maxit = 1000))
    value <- obj$fn(obj$par)
    mu <- obj$report(obj$env$last.par.best)$mu_predict
    stopifnot(is.finite(value), length(mu) == length(y), all(is.finite(mu) & mu > 0))
    mu
  }
  replay <- refit_modes(d$cases, use_saved_modes = TRUE)
  stopifnot(max(abs(log(replay) - log(mu_fit))) < 1e-4)
}

prefix <- paste("simulation", method, w, sep = "_")
progress <- file.path(validation_out, paste0(prefix, "_checkpoint.rds"))
stored <- if (file.exists(progress)) readRDS(progress) else list()
for (i in seq_len(B)) {
  previous <- stored[[as.character(i)]]
  if (!is.null(previous) && all(previous$status == "ok")) next
  set.seed(20261128L + 10000L * match(w, validation_waves) + i)
  elapsed <- proc.time()[["elapsed"]]
  result <- tryCatch({
    if (method == "quick") {
      y_fixed <- rnbinom(nrow(d), size = theta_nb, mu = mu_fit)
      y_ar <- rnbinom(nrow(d), size = theta_nb, mu = exp(eta + rank_term + ar_path()))
      rbind(acf(pearson(y_fixed, mu_fit))[, reference := "Frozen fitted modes"],
            acf((y_ar - mu_marginal) / sqrt(var_marginal))[, reference := "Marginal AR, fixed Kreis modes"])
    } else {
      u <- rnorm(D)
      mu_draw <- exp(eta + u[as.integer(d$ags)] * load[as.integer(d$grp)] + ar_path())
      y <- rnbinom(nrow(d), size = theta_nb, mu = mu_draw)
      acf(pearson(y, refit_modes(y)))[, reference := "Re-estimated modes, fixed coefficients"]
    }
  }, error = identity)
  stored[[as.character(i)]] <- if (inherits(result, "error")) {
    data.table(replicate = i, status = conditionMessage(result), seconds = proc.time()[["elapsed"]] - elapsed)
  } else {
    result[, `:=`(replicate = i, status = "ok", seconds = proc.time()[["elapsed"]] - elapsed)]
  }
  if (method == "modes" || i %% 10L == 0L || i == B) checkpoint(stored, progress)
  if (method == "modes") invisible(gc())
}
out <- rbindlist(stored[as.character(seq_len(B))], fill = TRUE)
write_validation(unique(out[, .(replicate, status, seconds)]), paste0(prefix, "_runs"))
stopifnot(any(out$status == "ok"))
observed <- if (method == "quick") rbind(
  acf(pearson(d$cases, mu_fit))[, reference := "Frozen fitted modes"],
  acf((d$cases - mu_marginal) / sqrt(var_marginal))[, reference := "Marginal AR, fixed Kreis modes"]) else
  acf(pearson(d$cases, replay))[, reference := "Re-estimated modes, fixed coefficients"]
setnames(observed, "rho", "observed")
result <- merge(out[status == "ok"], observed, by = c("reference", "grp", "lag_days"))
summary <- result[, .(observed = observed[1L], sim_median = median(rho),
  sim_lower95 = quantile(rho, .025), sim_upper95 = quantile(rho, .975), replicates = .N,
  lower_tail = (1 + sum(rho <= observed)) / (.N + 1),
  upper_tail = (1 + sum(rho >= observed)) / (.N + 1)),
  by = .(reference, grp, lag_days)]
summary[, `:=`(wave = w, fractional_count_share = mean(abs(d$cases - round(d$cases)) > 1e-8))]
write_validation(summary, paste0(prefix, "_envelope"))
cat(w, method, "simulation envelopes saved.\n")
