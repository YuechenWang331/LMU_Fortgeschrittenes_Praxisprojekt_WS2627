# Fit one explicitly requested wave and preserve attempts and finite restart parameters.
source("Scripts/Temporal_Autokorrelation/ar1_setup.R")
args <- commandArgs(TRUE)
if (length(args) != 1L || !args %in% selected) stop("Usage: Rscript fit_ar1.R W1|W5|W8")
w <- args[[1L]]
path <- function(suffix) file.path(ar_out, paste0(w, suffix))
lock <- path("_fit.lock")
if (!dir.create(lock, showWarnings = FALSE)) stop("Fit already active or interrupted: ", lock)
writeLines(as.character(Sys.getpid()), file.path(lock, "pid"))

publish <- function(target, writer) {
  tmp <- tempfile(tmpdir = ar_out)
  on.exit(unlink(tmp))
  writer(tmp)
  if (!file.rename(tmp, target)) stop("Could not publish ", target)
}

run <- function() {
  on.exit(unlink(lock, recursive = TRUE))
  b1 <- read_b1(w)
  d <- ar_sample(w, b1)
  if (file.exists(path("_B1_AR1.rds"))) {
    m <- readRDS(path("_B1_AR1.rds"))
    check_b1_frame(m, d)
    stopifnot(converged(m))
    cat(w, "accepted fit already saved\n")
    return(invisible(NULL))
  }

  spec <- suppressWarnings(ar_spec(d, ar_control, do_fit = FALSE))
  index <- verify_design(spec, b1, d)
  theta <- numeric(sum(lengths(index)))
  theta[index$ags] <- getME(b1, "theta")
  rho <- baseline_acf[wave == w & model == "B1" & basis == "native" & lag_days == 7, median(rho)]
  theta[index$kreis_age] <- c(log(0.25), rho / sqrt(1 - rho^2))
  initial <- list(beta = unname(fixef(b1)$cond), theta = theta,
                  betadisp = as.vector(fixef(b1)$disp))
  fixed <- rep(FALSE, length(GR_COARSE))
  if (file.exists(path("_restart.rds"))) {
    resume <- readRDS(path("_restart.rds"))
    initial <- resume$start
    fixed <- resume$fixed
  }
  history <- if (file.exists(path("_attempts.csv"))) fread(path("_attempts.csv")) else data.table()
  save_history <- function() publish(path("_attempts.csv"), function(p) fwrite(history, p))
  bfgs <- glmmTMBControl(profile = TRUE, rank_check = "skip", eigval_check = FALSE,
    optimizer = optim, optArgs = list(method = "BFGS"), optCtrl = list(maxit = 1000))

  attempt <- function(label, control) {
    id <- nrow(history) + 1L
    start_time <- proc.time()[["elapsed"]]
    history <<- rbindlist(list(history, data.table(wave = w, id = id, attempt = label,
      started = format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), status = "started",
      fixed_dispersion_ages = paste(GR_COARSE[fixed], collapse = "|"),
      code = NA_integer_, positive_hessian = NA, max_abs_gradient = NA_real_,
      log_likelihood = NA_real_, seconds = NA_real_, message = "", warnings = "")), fill = TRUE)
    save_history()
    warning_text <- character()
    m <- tryCatch(withCallingHandlers(ar_spec(d, control, initial, fixed), warning = function(warning) {
      warning_text <<- c(warning_text, conditionMessage(warning))
      invokeRestart("muffleWarning")
    }), error = identity)
    elapsed <- proc.time()[["elapsed"]] - start_time
    ok <- inherits(m, "glmmTMB")
    g <- if (ok) m$sdr$gradient.fixed else numeric()
    history[id, `:=`(status = if (ok && converged(m)) "converged" else "failed",
      code = if (ok) m$fit$convergence else NA_integer_, positive_hessian = ok && isTRUE(m$sdr$pdHess),
      log_likelihood = if (ok) -m$fit$objective else NA_real_, seconds = elapsed,
      max_abs_gradient = if (length(g)) max(abs(g)) else NA_real_,
      message = if (ok) m$fit$message else conditionMessage(m),
      warnings = paste(unique(warning_text), collapse = " | "))]
    save_history()
    if (!ok) return(NULL)
    candidate <- list(beta = unname(fixef(m)$cond), theta = getME(m, "theta"),
                      betadisp = as.vector(fixef(m)$disp))
    if (all(is.finite(unlist(candidate)))) {
      initial <<- candidate
      publish(path("_restart.rds"), function(p) saveRDS(list(start = candidate, fixed = fixed), p))
    }
    attr(m, "fit_attempt_id") <- id
    m
  }
  m <- attempt("nlminb", ar_control)
  if (is.null(m)) m <- attempt("bfgs_retry", bfgs)
  if (!is.null(m) && !any(fixed)) {
    # Apply the same dispersion boundary rule as B1.
    bd <- as.vector(fixef(m)$disp)
    fixed <- bd > log(THETA_MAX)
    if (!isTRUE(m$sdr$pdHess) && !any(fixed)) fixed <- bd == max(bd)
    if (any(fixed)) {
      initial$betadisp[fixed] <- log(THETA_MAX)
      m <- attempt("a1_dispersion_rule", ar_control)
    }
  }
  if (is.null(m) || !converged(m)) m <- attempt("bfgs_restart", bfgs)
  if (is.null(m) || !converged(m)) stop(w, " has no accepted fit. See the attempt log.")
  check_b1_frame(m, d)
  stopifnot(identical(names(fixef(m)$cond), names(fixef(b1)$cond)))
  attr(m, "theta_fix") <- paste(GR_COARSE[fixed], collapse = "|")
  attr(m, "ar1_parameter_index") <- index
  publish(path("_B1_AR1.rds"), function(p) saveRDS(m, p))
  cat(w, "converged\n")
}
run()
