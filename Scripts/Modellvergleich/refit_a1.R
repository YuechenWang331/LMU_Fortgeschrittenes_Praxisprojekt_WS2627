# A1 archives summaries, so reconstruct fitted objects with its original fitting code.
source("Scripts/Modellvergleich/comparison_setup.R")
archived <- fread(file.path(DIR_TAB_ARCHIV, "a1faktor_kt_coef.csv"))

results <- parallel::mclapply(WAVES, function(w) {
  d <- wave_sample(w)
  m <- run_a1(d)
  reported <- archived[wave == w]
  published_terms <- c("T2" = "T2_staedtisch", "T3" = "T3_laendl_Verdichtung",
                       "T4" = "T4_duenn_besiedelt")
  terms <- paste0("grp", reported$grp, ":kt", published_terms[reported$term])
  beta_error <- max(abs(fixef(m)$cond[terms] - reported$est))
  se_error <- max(abs(sqrt(diag(vcov(m)$cond))[terms] - reported$se))
  stopifnot(is.finite(beta_error), beta_error < 0.002, se_error < 0.002)
  saveRDS(m, file.path(comparison, paste0(w, "_A1.rds")))
  cat(w, "A1\n")
  data.table(wave = w, theta_fixed = attr(m, "theta_fix"),
             max_archived_coefficient_difference = beta_error,
             max_archived_se_difference = se_error)
}, mc.cores = workers, mc.preschedule = FALSE, mc.set.seed = FALSE)
stopifnot(all(vapply(results, is.data.table, logical(1))))
fwrite(rbindlist(results), file.path(comparison, "a1_reproduction.csv"))
