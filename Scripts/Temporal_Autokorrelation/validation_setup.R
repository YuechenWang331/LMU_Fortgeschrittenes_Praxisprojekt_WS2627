# Read the accepted fits and isolate the validation outputs.
source("Scripts/Temporal_Autokorrelation/ar1_setup.R")
validation_out <- file.path(ar_out, "validation")
dir.create(validation_out, showWarnings = FALSE)
validation_waves <- c("W8", "W1", "W5")

read_ar <- function(w) readRDS(file.path(ar_out, paste0(w, "_B1_AR1.rds")))
read_a1 <- function(w) readRDS(file.path(comparison, paste0(w, "_A1.rds")))
write_validation <- function(x, name) {
  fwrite(x, file.path(validation_out, paste0(name, ".csv")))
}
checkpoint <- function(x, path) {
  scratch <- tempfile(tmpdir = dirname(path))
  on.exit(unlink(scratch))
  saveRDS(x, scratch)
  if (!file.rename(scratch, path)) stop("Could not publish ", path)
}

dispersion_fixed <- function(m) {
  map <- m$modelInfo$map$betadisp
  if (is.null(map)) return(rep(FALSE, length(fixef(m)$disp)))
  is.na(map)
}

# Derive the effect and equality contrast matrices by differencing prediction rows.
design_contrasts <- function(m, wave_level = FALSE) {
  frame <- model.frame(m)
  base <- frame[rep(1L, 28L), , drop = FALSE]
  rownames(base) <- NULL
  types <- levels(frame$kt)
  base$grp <- factor(rep(GR_COARSE, length(types)), levels(frame$grp))
  base$kt <- factor(rep(types, each = length(GR_COARSE)), types)
  x <- model.matrix(if (wave_level) joint_fixed else fixed_temporal, base)
  stopifnot(identical(colnames(x), names(fixef(m)$cond)))
  ref <- seq_along(GR_COARSE)
  effects <- x[-ref, , drop = FALSE] - x[rep(ref, 3L), , drop = FALSE]
  effect_keys <- data.table(grp = rep(GR_COARSE, 3L), contrast = rep(paste0("T", 2:4, " vs T1"), each = 7L))
  old <- rep(seq(1L, 21L, by = 7L), each = 6L)
  others <- setdiff(seq_len(21L), unique(old))
  test <- effects[others, , drop = FALSE] - effects[old, , drop = FALSE]
  stopifnot(qr(test)$rank == 18L)
  list(effects = effects, effect_keys = effect_keys, test = test, test_keys = effect_keys[others])
}
chi_square <- function(t, v) sum(forwardsolve(t(chol(v)), t)^2)
joint_components <- function(m, wave_level = FALSE) {
  contrast <- design_contrasts(m, wave_level)
  b <- fixef(m)$cond
  vc <- vcov(m)$cond
  beta_index <- which(names(m$fit$par) == "beta")
  stopifnot(identical(names(m$fit$par), colnames(m$sdr$cov.fixed)),
    isTRUE(all.equal(unname(vc), unname(m$sdr$cov.fixed[beta_index, beta_index]))))
  list(contrast = contrast, b = b, vc = vc, delta = drop(contrast$test %*% b),
       covariance = contrast$test %*% vc %*% t(contrast$test))
}
