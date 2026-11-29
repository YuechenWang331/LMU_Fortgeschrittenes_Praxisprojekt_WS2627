# Hold only the previously constrained NB2 age dispersions fixed and retain the original B1 design.
source("Scripts/Temporal_Autokorrelation/validation_setup.R")
args <- commandArgs(TRUE)
if (!length(args) || !args[1L] %in% c("W1", "W5") ||
    (length(args) > 1L && !identical(args[2:length(args)], "--check")))
  stop("Usage: Rscript match_dispersion_b1.R W1|W5 [--check]")
w <- args[1L]
b1 <- read_b1(w)
ar <- read_ar(w)
d <- ar_sample(w, b1)
check_b1_frame(ar, d)
fixed <- dispersion_fixed(ar)
stopifnot(any(fixed), !any(dispersion_fixed(b1)), identical(getME(ar, "Xdisp"), getME(b1, "Xdisp")))
bd <- as.vector(fixef(ar)$disp)
start <- list(beta = unname(fixef(b1)$cond), betadisp = as.vector(fixef(b1)$disp),
              theta = getME(b1, "theta"))
start$betadisp[fixed] <- bd[fixed]
map <- list(betadisp = factor(ifelse(fixed, NA, seq_along(fixed))))
fit <- function(control, do_fit = TRUE) {
  do.call("glmmTMB", list(formula = temporal_formula, data = d, family = nbinom2(),
    dispformula = ~ 0 + grp, REML = FALSE, na.action = na.fail, sparseX = c(cond = TRUE),
    control = control, start = start, map = map, doFit = do_fit))
}
spec <- suppressWarnings(fit(ar_control, do_fit = FALSE))
stopifnot(Matrix::nnzero(spec$data.tmb$XS - getME(b1, "X")) == 0L,
  identical(spec$data.tmb$Xdisp, getME(b1, "Xdisp")),
  length(spec$condReStruc) == 1L, spec$condReStruc[[1L]]$blockName == "rr")
if (length(args) == 2L) {
  cat(w, "validated exact B1 design and AR1 dispersion constraints without fitting.\n")
  quit(status = 0L)
}

path <- file.path(validation_out, paste0(w, "_B1_matched.rds"))
verify_match <- function(m) {
  check_b1_frame(m, d)
  stopifnot(converged(m), identical(dispersion_fixed(m), fixed),
    all(as.vector(fixef(m)$disp)[fixed] == bd[fixed]))
}
if (file.exists(path)) {
  verify_match(readRDS(path))
  cat(w, "accepted matched fit already saved.\n")
} else {
  log_path <- file.path(validation_out, paste0(w, "_B1_matched_attempts.csv"))
  history <- if (file.exists(log_path)) fread(log_path) else data.table()
  attempt <- function(control, label) {
    start_time <- proc.time()[["elapsed"]]
    warnings <- character()
    m <- tryCatch(withCallingHandlers(fit(control), warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    }), error = identity)
    ok <- inherits(m, "glmmTMB")
    history <<- rbindlist(list(history, data.table(wave = w, attempt = label,
      fixed_ages = paste(GR_COARSE[fixed], collapse = "|"),
      code = if (ok) m$fit$convergence else NA_integer_, pd_hessian = ok && isTRUE(m$sdr$pdHess),
      seconds = proc.time()[["elapsed"]] - start_time,
      message = if (ok) m$fit$message else conditionMessage(m),
      warnings = paste(unique(warnings), collapse = " | "))), fill = TRUE)
    fwrite(history, log_path)
    if (ok) m else NULL
  }
  m <- attempt(ar_control, "nlminb")
  if (is.null(m) || !converged(m)) {
    if (!is.null(m)) {
      candidate <- list(beta = unname(fixef(m)$cond), betadisp = as.vector(fixef(m)$disp), theta = getME(m, "theta"))
      if (all(is.finite(unlist(candidate)))) start <- candidate
    }
    alternate <- glmmTMBControl(profile = TRUE, rank_check = "skip", eigval_check = FALSE,
      optimizer = optim, optArgs = list(method = "BFGS"), optCtrl = list(maxit = 1000))
    m <- attempt(alternate, "bfgs")
  }
  if (is.null(m) || !converged(m)) stop("No accepted matched fit. See ", log_path)
  verify_match(m)
  checkpoint(m, path)
  cat(w, "matched B1 fit saved.\n")
}
