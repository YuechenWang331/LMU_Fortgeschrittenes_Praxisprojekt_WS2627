# Load A1's input assembly, formula and dispersion boundary rule without running its pipeline.
source("Scripts/modellauswahl/00_setup.R")
suppressPackageStartupMessages(library(glmmTMB))
options(contrasts = c("contr.treatment", "contr.poly"), glmmTMB.cores = 1)
setDTthreads(1)

a1_code <- parse("Scripts/modellauswahl/22_main_model_tmb.R")
a1_names <- c("WAVES", "cv", "kw", "CTRL", "THETA_MAX", "F_MAIN", "fit_tmb", "fit_main")
assignments <- Filter(function(e) is.call(e) && identical(e[[1]], quote(`<-`)) &&
                        is.symbol(e[[2]]) && as.character(e[[2]]) %in% a1_names, as.list(a1_code))
stopifnot(identical(vapply(assignments, function(e) as.character(e[[2]]), ""), a1_names))
for (e in assignments) eval(e)

out <- "results/Modellvergleich"
comparison <- file.path(out, "comparison")
dir.create(comparison, recursive = TRUE, showWarnings = FALSE)
joint_fixed <- reformulas::nobars(F_MAIN)
model_names <- c("LMM1", "LMM2", "LMM3", "LMM4", "A1")
offset_model <- function(d) model.matrix(joint_fixed, d)
wave_sample <- function(w) {
  d <- as.data.frame(kw[phase == w])
  d$grp <- factor(d$grp, GR_COARSE)
  d$state <- factor(d$state)
  d$ags <- factor(d$ags)
  d$lpop <- log(d$pop_rki)
  rownames(d) <- paste(w, d$ags, d$grp, sep = "/")
  d
}
district_cov <- function(m) {
  v <- VarCorr(m)$cond$ags
  if (nrow(v) == 1L) return(matrix(v[1, 1], length(GR_COARSE), length(GR_COARSE)))
  groups <- paste0("grp", GR_COARSE)
  v[groups, groups]
}
converged <- function(m) m$fit$convergence == 0 && isTRUE(m$sdr$pdHess)

run_a1 <- function(d) {
  m <- fit_main(d)
  if (!converged(m)) {
    # Restart the same likelihood and retain any mapped dispersion.
    pars <- m$obj$env$parList(m$fit$par)
    start <- pars[c("beta", "betadisp", "theta")]
    map <- m$modelInfo$map
    ctrl <- glmmTMBControl(optimizer = optim, optArgs = list(method = "BFGS"),
                           optCtrl = list(maxit = 5000), rank_check = "stop")
    retry <- suppressWarnings(glmmTMB(F_MAIN, data = d, family = nbinom2(),
                                     dispformula = ~ 0 + grp, start = start,
                                     map = map, control = ctrl, na.action = na.fail))
    if (converged(retry) && retry$fit$objective <= m$fit$objective + 1e-5) {
      attr(retry, "theta_fix") <- attr(m, "theta_fix")
      m <- retry
    }
  }
  stopifnot(converged(m))
  m$call$data <- d
  m$call$formula <- F_MAIN
  m$call$family <- quote(nbinom2())
  m$call$dispformula <- ~ 0 + grp
  m
}

workers <- as.integer(Sys.getenv("MODELLVERGLEICH_CORES", "4"))
stopifnot(length(workers) == 1L, is.finite(workers), workers >= 1L)
