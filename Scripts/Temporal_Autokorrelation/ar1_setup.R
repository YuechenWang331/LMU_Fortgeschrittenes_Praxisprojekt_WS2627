# Load the original B1 design and saved temporal diagnostics without fitting.
source("Scripts/Zeitliche_Aufloesung/temporal_inputs.R")
ar_out <- "results/Temporal_Autokorrelation"
dir.create(ar_out, recursive = TRUE, showWarnings = FALSE)
selected <- c("W1", "W5", "W8")
ar_formula <- update(temporal_formula, . ~ . + ar1(0 + ar_week | kreis_age))
baseline_acf <- fread(file.path(model_out, "calendar_acf.csv"))

read_b1 <- function(w) readRDS(file.path(model_out, paste0("B1_", w, ".rds")))

check_b1_frame <- function(m, d) {
  frame <- model.frame(m)
  covariates <- c("grp", "ags", "state", "kt", "z_sgb2", "z_p65", "z_ltour", "time_bin")
  stopifnot(identical(rownames(frame), rownames(d)), nrow(frame) == nrow(d),
    identical(as.vector(model.response(frame)), d$cases),
    identical(as.vector(model.offset(frame)), d$lpop),
    all(vapply(covariates, function(v) identical(frame[[v]], d[[v]]), logical(1L))),
    is.null(model.weights(frame)), family(m)$family == "nbinom2", family(m)$link == "log",
    isFALSE(m$modelInfo$REML), length(fixef(m)$zi) == 0L)
}

ar_sample <- function(w, b1) {
  d <- temporal_sample(w, "B1")
  dates <- seq(wave_info[id == w, start], wave_info[id == w, end], by = "7 days")
  d$ar_week <- factor(d$start, levels = dates)
  d$kreis_age <- interaction(d$ags, d$grp, drop = TRUE)
  stopifnot(!anyNA(d$ar_week), identical(sort(unique(d$start)), dates),
    all(d$duration == 1L), nlevels(d$kreis_age) == 2800L, all(table(d$kreis_age, d$ar_week) == 1L))
  check_b1_frame(b1, d)
  d
}

ar_spec <- function(d, control, start = NULL, fixed = rep(FALSE, length(GR_COARSE)), do_fit = TRUE) {
  # Skip the dense rank check after verifying the fixed design against the accepted B1 fit.
  do.call("glmmTMB", list(formula = ar_formula, data = d, family = nbinom2(),
    dispformula = ~ 0 + grp, na.action = na.fail, sparseX = c(cond = TRUE),
    REML = FALSE, doFit = do_fit, start = start, control = control,
    map = if (any(fixed)) list(betadisp = factor(ifelse(fixed, NA, seq_along(fixed)))) else NULL))
}
ar_control <- glmmTMBControl(profile = TRUE, rank_check = "skip", eigval_check = FALSE,
                            optCtrl = list(iter.max = 1000, eval.max = 1800))

verify_design <- function(spec, b1, d) {
  x <- spec$data.tmb$XS
  original_x <- getME(b1, "X")
  structures <- spec$condReStruc
  blocks <- trimws(sub("^.*[|]", "", names(structures)))
  stopifnot(identical(dim(x), dim(original_x)), identical(colnames(x), colnames(original_x)),
    Matrix::nnzero(x - original_x) == 0L, identical(colnames(x), names(fixef(b1)$cond)),
    identical(spec$data.tmb$Xdisp, getME(b1, "Xdisp")),
    identical(sort(blocks), c("ags", "kreis_age")))
  counts <- setNames(vapply(structures, function(s) as.integer(s$blockNumTheta), 0L), blocks)
  offset <- c(0L, cumsum(counts))
  parameter_index <- setNames(lapply(seq_along(counts), function(i) seq.int(offset[i] + 1L, offset[i + 1L])),
                              blocks)
  ar <- structures[[match("kreis_age", blocks)]]
  rank1 <- structures[[match("ags", blocks)]]
  stopifnot(rank1$blockName == "rr", ar$blockName == "ar1",
    counts[["ags"]] == 7L, counts[["kreis_age"]] == 2L, rank1$blockReps == 400L,
    ar$blockReps == 2800L, ar$blockSize == nlevels(d$ar_week))
  parameter_index
}
