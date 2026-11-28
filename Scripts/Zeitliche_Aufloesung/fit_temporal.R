# Fit each wave independently. Cache each accepted fit and all optimization attempts.
source("Scripts/Zeitliche_Aufloesung/temporal_inputs.R")
number_workers <- as.integer(Sys.getenv("TEMPORAL_CORES", "4"))
stopifnot(is.finite(number_workers), number_workers > 0)
jobs <- CJ(model = c("B1", "C1"), wave = WAVES)
jobs[, workload := wave_info$weeks[match(wave, wave_info$id)] / ifelse(model == "B1", 1, 4)]
setorder(jobs, -workload)
args <- commandArgs(TRUE)
if (length(args)) {
  stopifnot(all(args %in% paste(jobs$model, jobs$wave, sep = "/")))
  jobs <- jobs[paste(model, wave, sep = "/") %in% args]
}

fit_job <- function(j) {
  w <- jobs$wave[j]
  name <- jobs$model[j]
  prefix <- file.path(model_out, paste(name, w, sep = "_"))
  if (file.exists(paste0(prefix, ".rds"))) return(TRUE)
  d <- temporal_sample(w, name)
  a1 <- readRDS(file.path(comparison, paste0(w, "_A1.rds")))
  original <- wave_sample(w)
  x <- Matrix::sparse.model.matrix(fixed_temporal, d)
  cols <- names(fixef(a1)$cond)
  index <- match(paste(d$ags, d$grp), paste(original$ags, original$grp))
  stopifnot(all(cols %in% colnames(x)), ncol(x) == 154L + 7L * (nlevels(d$time_bin) - 1L),
            all(x[, cols] == offset_model(original)[index, , drop = FALSE]))
  rates <- as.data.table(d)[, .(rate = (sum(cases) + 0.5) / sum(exposure)), by = .(grp, time_bin)]
  baseline <- rates[time_bin == "1", rate][match(GR_COARSE, rates[time_bin == "1", grp])]
  overall <- as.data.table(d)[, .(rate = sum(cases) / sum(exposure)), by = grp]
  overall <- overall$rate[match(GR_COARSE, overall$grp)]
  beta <- setNames(numeric(ncol(x)), colnames(x))
  beta[cols] <- fixef(a1)$cond
  age_shift <- log(baseline / overall) - log(max(original$n_weeks))
  beta["(Intercept)"] <- beta["(Intercept)"] + age_shift[1L]
  age_terms <- paste0("grp", GR_COARSE[-1L])
  beta[age_terms] <- beta[age_terms] + age_shift[-1L] - age_shift[1L]
  shift <- rates[time_bin != "1"]
  beta[paste0("grp", shift$grp, ":time_bin", shift$time_bin)] <- log(shift$rate / baseline[match(shift$grp, GR_COARSE)])
  stopifnot(length(beta) == ncol(x), all(is.finite(beta)))
  start <- list(beta = unname(beta), theta = unname(a1$fit$par[names(a1$fit$par) == "theta"]),
                betadisp = pmin(log(100), as.vector(fixef(a1)$disp) - log(nlevels(d$time_bin))))
  limits <- list(iter.max = 1000, eval.max = 1800)
  ctrl <- glmmTMBControl(profile = TRUE, rank_check = "stop", eigval_check = FALSE, optCtrl = limits)
  attempted <- list()

  attempt <- function(label, initial, fixed, control = ctrl) {
    started <- proc.time()[["elapsed"]]
    warning_text <- character()
    fit <- tryCatch(withCallingHandlers(
      do.call("glmmTMB", list(formula = temporal_formula, data = d, family = nbinom2(),
        dispformula = ~ 0 + grp, na.action = na.fail, sparseX = c(cond = TRUE),
        control = control, start = initial,
        map = if (any(fixed)) list(betadisp = factor(ifelse(fixed, NA, seq_along(fixed)))) else NULL)),
      warning = function(warning) {
        warning_text <<- c(warning_text, conditionMessage(warning))
        invokeRestart("muffleWarning")
      }), error = identity)
    ok <- inherits(fit, "glmmTMB")
    gradient <- if (ok) fit$sdr$gradient.fixed else numeric()
    attempted[[label]] <<- data.table(model = name, wave = w, attempt = label,
      rows = nrow(d), periods = nlevels(d$time_bin), fixed_columns = ncol(x),
      fixed_dispersion_ages = paste(GR_COARSE[fixed], collapse = "|"),
      code = if (ok) fit$fit$convergence else NA_integer_,
      positive_hessian = ok && isTRUE(fit$sdr$pdHess),
      max_abs_gradient = if (length(gradient)) max(abs(gradient)) else NA_real_,
      max_theta = if (ok) max(exp(fixef(fit)$disp)) else NA_real_,
      log_likelihood = if (ok) -fit$fit$objective else NA_real_,
      seconds = proc.time()[["elapsed"]] - started,
      message = if (ok) fit$fit$message else conditionMessage(fit),
      warnings = paste(unique(warning_text[!grepl("non-integer counts", warning_text)]), collapse = " | "))
    fwrite(rbindlist(attempted), paste0(prefix, "_attempts.csv"))
    if (ok) fit else NULL
  }

  fixed <- rep(FALSE, length(GR_COARSE))
  m <- attempt("free", start, fixed)
  if (is.null(m)) {
    # Retry the original likelihood with a different profiled optimizer.
    ctrl <- glmmTMBControl(profile = TRUE, rank_check = "stop", eigval_check = FALSE,
                          optimizer = optim, optArgs = list(method = "BFGS"), optCtrl = list(maxit = 1000))
    m <- attempt("free_bfgs", start, fixed, ctrl)
  }
  if (is.null(m)) return(FALSE)
  next_start <- list(beta = unname(fixef(m)$cond), betadisp = as.vector(fixef(m)$disp),
                     theta = unname(m$fit$par[names(m$fit$par) == "theta"]))
  fixed <- next_start$betadisp > log(THETA_MAX)
  if (!isTRUE(m$sdr$pdHess) && !any(fixed)) fixed <- next_start$betadisp == max(next_start$betadisp)
  if (any(fixed)) {
    next_start$betadisp[fixed] <- log(THETA_MAX)
    m <- attempt("a1_dispersion_rule", next_start, fixed)
  }
  if (!is.null(m) && !converged(m)) {
    next_start$beta <- unname(fixef(m)$cond)
    next_start$theta <- unname(m$fit$par[names(m$fit$par) == "theta"])
    next_start$betadisp <- as.vector(fixef(m)$disp)
    alternative <- glmmTMBControl(profile = TRUE, rank_check = "stop", eigval_check = FALSE,
                                  optimizer = optim, optArgs = list(method = "BFGS"), optCtrl = list(maxit = 1000))
    m <- attempt("bfgs_restart", next_start, fixed, alternative)
  }
  if (is.null(m) || !converged(m)) return(FALSE)
  stopifnot(nobs(m) == nrow(d), identical(rownames(model.frame(m)), rownames(d)),
            identical(names(fixef(m)$cond), colnames(x)),
            identical(as.vector(model.offset(model.frame(m))), d$lpop))
  attr(m, "theta_fix") <- paste(GR_COARSE[fixed], collapse = "|")
  saveRDS(m, paste0(prefix, ".rds"))
  cat(name, w, "converged\n")
  TRUE
}

safe_fit <- function(j) tryCatch(fit_job(j), error = function(error) {
  label <- paste(jobs$model[j], jobs$wave[j], sep = "_")
  writeLines(conditionMessage(error), file.path(model_out, paste0(label, "_error.txt")))
  message(label, " ", conditionMessage(error))
  FALSE
})
done <- parallel::mclapply(seq_len(nrow(jobs)), safe_fit, mc.cores = number_workers,
                           mc.preschedule = FALSE, mc.set.seed = FALSE)
status <- vapply(done, isTRUE, logical(1))
if (any(!status)) message("Unsuccessful jobs\n", paste(jobs[!status, paste(model, wave)], collapse = ", "))
if (!any(status)) stop("No model completed successfully.")
