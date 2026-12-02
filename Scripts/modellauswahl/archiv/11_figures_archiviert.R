# Abbildungscode der am 02.12.2026 archivierten Skripte 18-21 (aus 11_figures.R herausgeloest).
# Nicht gepflegt: zum Wiederverwenden die Tabellen aus results/modellauswahl/archiv/tables/ zurueck nach
# results/modellauswahl/tables/ (und kreis_cluster.rds nach data_processed/modellauswahl/) kopieren und die
# Bloecke wieder in 11_figures.R einsetzen (Block 1 in joint_figures(), Block 2 als eigene Funktion extra_figures()).

# ---- Block 1: fig20 und fig21 (aus 18_gam_age_density.R), gehoerte in joint_figures() ----
  f <- file.path(DIR_TAB, "gam_surface_grid.csv")
  if (file.exists(f)) {
    gr <- fread(f)[, wave_lab := factor(wl[wave], wl[W$id])]
    # y-Achse auf der Modellskala (z = standardisierte log-Dichte, gleichabstaendiges Raster), beschriftet in Einw./km²
    mu <- mean(log(const$dichte_mean)); sg <- sd(log(const$dichte_mean)); db <- c(50, 100, 200, 500, 1000, 2000)
    u <- sort(unique(gr$z_ld)); gr[, z_ld := seq(min(u), max(u), length.out = length(u))[match(z_ld, u)]]  # CSV-Rundung ausgleichen
    p20 <- ggplot(gr, aes(age, z_ld)) + geom_raster(aes(fill = irr), interpolate = TRUE) +
      geom_hline(yintercept = (log(203) - mu) / sg, colour = "grey35", linewidth = .25, linetype = "dotted") +
      facet_wrap(~wave_lab, ncol = 4) +
      scale_y_continuous(breaks = (log(db) - mu) / sg, labels = lab_de(db), expand = c(0, 0)) +
      scale_x_continuous(breaks = c(0, 20, 40, 60, 79), expand = c(0, 0)) +
      scale_fill_gradient2(low = "#0072B2", mid = "white", high = "#D55E00", midpoint = 0, trans = "log2",
                           limits = c(.6, 1.67), oob = squish, breaks = c(.6, .8, 1, 1.25, 1.6),
                           labels = c("0,6", "0,8", "1", "1,25", "1,6"), name = "Inzidenzverhältnis\nzum Kreis mittlerer\nDichte (203/km²)") +
      labs(x = "Alter (Jahre)", y = "Bevölkerungsdichte (Einwohner/km², log)",
           title = "Bevölkerungsdichte × Alter: geschätzte Fläche des Inzidenzverhältnisses",
           subtitle = "NB-GAM je Welle mit ti(Alter, Dichte), adjustiert wie fig13; Referenz (gepunktet): Kreis mit Median-Dichte; Dichtebereich 5.–95. Perzentil der Kreise") +
      theme_proj() + theme(legend.position = "right", panel.grid = element_blank(), plot.subtitle = element_text(size = 9, colour = "grey30"))
    save_fig(p20, "fig20_gam_dichte_alter_flaeche.png", 14, 7.4)

    ct <- fread(file.path(DIR_TAB, "gam_surface_contrast.csv"))[, wave_lab := factor(wl[wave], wl[W$id])]
    ct[, spec_lab := factor(spec, c("surf", "dens"), c("Fläche ti(Alter, Dichte)", "linear in log-Dichte (fig14)"))]
    cols <- setNames(c("#D55E00", "#0072B2"), levels(ct$spec_lab))
    p21 <- ggplot(ct, aes(age, irr, colour = spec_lab, fill = spec_lab)) +
      geom_hline(yintercept = 1, linetype = "dashed", colour = "grey40", linewidth = .4) +
      geom_ribbon(aes(ymin = lo, ymax = hi), alpha = .15, colour = NA) + geom_line(linewidth = .75) +
      facet_wrap(~wave_lab, ncol = 4) +
      scale_y_log10(breaks = c(.6, .8, 1, 1.25, 1.6), labels = c("0,6", "0,8", "1", "1,25", "1,6")) +
      coord_cartesian(ylim = c(.55, 1.8)) + scale_x_continuous(breaks = c(0, 20, 40, 60, 79)) +
      scale_colour_manual(values = cols, name = NULL) + scale_fill_manual(values = cols, guide = "none") +
      labs(x = "Alter (Jahre)", y = "IRR dichter (1.518/km²) vs. dünner Kreis (85/km²) (log)",
           title = "Dicht vs. dünn besiedelt: 90. gegenüber 10. Perzentil der Bevölkerungsdichte",
           subtitle = "Inzidenzverhältnis je Altersjahr aus der Fläche (fig20) und aus dem linearen Dichtemodell; Band: 95 %-KI") +
      guides(colour = guide_legend(nrow = 1, override.aes = list(linewidth = 1.6))) +
      theme_proj() + theme(plot.subtitle = element_text(size = 9.5, colour = "grey30"))
    save_fig(p21, "fig21_gam_dichte_kontrast.png", 14, 7)
  }

# ---- Block 2: extra_figures(): fig22-fig23 (19), fig24-fig25 (20), fig26 (21) ----
# ============================================================================================
# H. Kovariaten (19): fig22 PCA-Ladungen, fig23 Kreuzvalidierung; Ankunftszeit (20): fig24 Kaplan-Meier,
#    fig25 Cox je Altersgruppe; Clusteranalyse (21): fig26 Karte der Cluster
# ============================================================================================
extra_figures <- function() {
  wl <- sprintf("%s  %s–%s", W$id, format(W$start, "%m/%Y"), format(W$end - 7, "%m/%Y")); names(wl) <- W$id
  f <- file.path(DIR_TAB, "pca_loadings.csv")
  if (file.exists(f)) {
    ld <- melt(fread(f), id.vars = "variable", variable.name = "pc", value.name = "ladung")
    va <- fread(file.path(DIR_TAB, "pca_variance.csv"))
    pcl <- setNames(sprintf("%s (%.0f %%)", va$pc, 100 * va$anteil), va$pc)
    ld[, `:=`(pc = factor(pcl[as.character(pc)], pcl[levels(pc)]),
              variable = factor(variable, rev(unique(variable))))]
    p22 <- ggplot(ld, aes(pc, variable, fill = ladung)) + geom_tile(colour = "white", linewidth = .6) +
      geom_text(aes(label = formatC(ladung, format = "f", digits = 2, decimal.mark = ","), fontface = fifelse(abs(ladung) >= .3, "bold", "plain")),
                size = 2.6, colour = "grey15") +
      scale_fill_gradient2(low = "#0072B2", mid = "white", high = "#D55E00", midpoint = 0, limits = c(-.7, .7), oob = squish,
                           breaks = c(-.6, -.3, 0, .3, .6), labels = c("−0,6", "−0,3", "0", "0,3", "0,6"), name = "Ladung") +
      labs(x = NULL, y = NULL, title = "Hauptkomponenten der 26 Strukturmerkmale (Kreise, Mittelwerte 2020–2023)",
           subtitle = "Komponenten mit Eigenwert > 1; in Klammern: Anteil erklärter Varianz; fett: |Ladung| ≥ 0,3") +
      theme_proj() + theme(legend.position = "right", panel.grid = element_blank(), axis.text.y = element_text(size = 8.5))
    save_fig(p22, "fig22_pca_ladungen.png", 10, 9)

    cvt <- fread(file.path(DIR_TAB, "cv_covariate_sets.csv"))[set != "S1_bisher"]
    cvt[, `:=`(wave = factor(wave, W$id),
               set = factor(set, c("S0_ohne", "S2_pca", "S3_alle"), c("ohne Kovariaten", "Hauptkomponenten", "alle 26 Merkmale")))]
    cols <- setNames(c("#8A97A3", "#009E73", "#CC79A7"), levels(cvt$set))
    p23 <- ggplot(cvt, aes(wave, d_cv_ll, colour = set)) +
      geom_hline(yintercept = 0, linetype = "dashed", colour = "grey40", linewidth = .4) +
      geom_point(position = position_jitterdodge(jitter.width = .15, dodge.width = .7, seed = 1), size = 1.3, alpha = .55) +
      stat_summary(fun = mean, geom = "point", position = position_dodge(width = .7), size = 3.2, shape = 18) +
      scale_colour_manual(values = cols, name = NULL) +
      scale_y_continuous(labels = function(x) formatC(x, format = "f", digits = 2, decimal.mark = ",")) +
      labs(x = "Welle", y = "Δ Test-Log-Likelihood je Kreis gegenüber bisheriger Auswahl",
           title = "Kreuzvalidierung der Kovariatensätze (10-fach über Kreise)",
           subtitle = "Referenz (0): SGB-II, 65+, Tourismus; Punkte: Altersgruppen, Raute: Mittel; > 0 = bessere Vorhersage") +
      theme_proj()
    save_fig(p23, "fig23_kv_kovariatensaetze.png", 11, 6)
  }
  f <- file.path(DIR_TAB, "arrival_km.csv")
  if (file.exists(f)) {
    km <- fread(f)
    km <- rbind(unique(km[, .(wave, kt)])[, `:=`(time = 0, surv = 1)], km)
    cx <- fread(file.path(DIR_TAB, "arrival_cox.csv"))[schwelle == .5 & term == "T4"]
    lab <- setNames(sprintf("%s\nHR Typ 4: %s [%s; %s]", wl[cx$wave], lab_de(round(cx$hr, 2)), lab_de(round(cx$lo, 2)), lab_de(round(cx$hi, 2))), cx$wave)
    km[, `:=`(wave_lab = factor(lab[wave], lab[intersect(W$id, cx$wave)]), kt = factor(kt, c("T1", "T2", "T3", "T4"), KT_LAB))]
    p24 <- ggplot(km[!is.na(wave_lab)], aes(time, surv, colour = kt)) + geom_step(linewidth = .7) +
      facet_wrap(~wave_lab, ncol = 4, scales = "free_x") +
      scale_x_continuous(breaks = function(l) { b <- pretty(l); b[b == round(b)] }) +
      scale_y_continuous(labels = function(x) paste0(round(100 * x), " %")) +
      scale_colour_manual(values = setNames(KT_COL, KT_LAB), name = NULL) +
      labs(x = "Woche der Welle", y = "Anteil Kreise, die noch nicht erreicht sind",
           title = "Wann erreicht eine Welle die Kreise? Kaplan-Meier nach Kreistyp",
           subtitle = "Ereignis: Wocheninzidenz (alle Altersgruppen) erstmals ≥ 50 % des bundesweiten Wellengipfels; HR aus Cox-Modell (strata Bundesland, Kovariaten), < 1 = später als Großstädte; W8 nicht auswertbar") +
      guides(colour = guide_legend(nrow = 2, override.aes = list(linewidth = 1.6))) +
      theme_proj() + theme(strip.text = element_text(size = 9.5), plot.subtitle = element_text(size = 9, colour = "grey30"))
    save_fig(p24, "fig24_ankunft_kaplan_meier.png", 14, 7.6)

    ca <- fread(file.path(DIR_TAB, "arrival_cox_age.csv"))
    wp <- unique(ca[, .(wave, wald_p)])
    lab2 <- setNames(sprintf("%s\nKreistyp × Alter: p %s", wl[wp$wave],
                             ifelse(wp$wald_p < .001, "< 0,001", paste("=", formatC(wp$wald_p, format = "f", digits = 3, decimal.mark = ",")))), wp$wave)
    ca[, `:=`(wave_lab = factor(lab2[wave], lab2[intersect(W$id, wp$wave)]), grp = factor(grp, GR_COARSE),
              tp = factor(term, c("T2", "T3", "T4"), KT_LAB[2:4]))]
    pd <- position_dodge(width = .6)
    p25 <- ggplot(ca, aes(grp, hr, colour = tp)) +
      geom_hline(yintercept = 1, linetype = "dashed", colour = "grey40", linewidth = .4) +
      geom_errorbar(aes(ymin = lo, ymax = hi), width = 0, linewidth = .5, position = pd) +
      geom_point(size = 1.7, position = pd) + facet_wrap(~wave_lab, ncol = 4) +
      scale_x_discrete(labels = function(x) sub("-", "–", x)) +
      scale_y_log10(breaks = c(.25, .5, 1, 2, 4), labels = c("0,25", "0,5", "1", "2", "4")) +
      coord_cartesian(ylim = c(.2, 5)) +
      scale_colour_manual(values = setNames(KT_COL[2:4], KT_LAB[2:4]), name = NULL) +
      labs(x = "Altersgruppe", y = "Hazard Ratio gegenüber Kreisfreier Großstadt (log)",
           title = "Ankunftszeit der Welle je Altersgruppe: Cox-Modell",
           subtitle = "Altersgruppen gestapelt, strata Bundesland × Altersgruppe, robuste SE (Cluster Kreis); HR < 1 = später erreicht; 95 %-KI; p: Wald-Test gleicher Effekte") +
      guides(colour = guide_legend(nrow = 1)) +
      theme_proj() + theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 8), strip.text = element_text(size = 9.5),
                           plot.subtitle = element_text(size = 9, colour = "grey30"))
    save_fig(p25, "fig25_ankunft_cox_alter.png", 14, 8)
  }
  f <- file.path(DIR_CLEAN, "kreis_cluster.rds")
  if (file.exists(f) && file.exists(file.path(DIR_CLEAN, "kreis_geo.rds")) && requireNamespace("sf", quietly = TRUE)) {
    suppressPackageStartupMessages(library(sf))
    g <- readRDS(file.path(DIR_CLEAN, "kreis_geo.rds"))
    pr <- fread(file.path(DIR_TAB, "cluster_profile.csv"))
    cl_lab <- setNames(sprintf("Cluster %d (n = %d, %s Einw./km²)", pr$cl4, pr$n, lab_de(pr$dichte)), pr$cl4)
    g26 <- merge(g, readRDS(f)[, .(ags, cl = factor(cl_lab[as.character(cl4)], cl_lab))], by = "ags")
    st <- st_buffer(aggregate(st_buffer(g["state"], 150), by = list(land = g$state), FUN = function(x) x[1]), -150)
    p26 <- ggplot(g26) + geom_sf(aes(fill = cl), colour = "white", linewidth = .08) +
      geom_sf(data = st, fill = NA, colour = "grey25", linewidth = .35) +
      scale_fill_manual(values = setNames(c("#D55E00", "#CC79A7", "#56B4E9", "#0072B2"), cl_lab), name = NULL) +
      labs(title = "Datengetriebene Kreistypologie (k-Means, 4 Cluster)",
           subtitle = "26 Strukturmerkmale + log-Dichte, standardisiert;\nCluster nach mittlerer Dichte sortiert (vgl. BBSR-Kreistyp in fig16)",
           caption = "Kreisgrenzen: © GeoBasis-DE / BKG (Daten verändert), vereinfacht") +
      guides(fill = guide_legend(ncol = 1)) +
      theme_proj() + theme(axis.text = element_blank(), panel.grid.major = element_blank(), plot.subtitle = element_text(size = 9.5))
    save_fig(p26, "fig26_karte_cluster.png", 7.5, 9.5)
  }
}

# Aufruf in 11_figures.R: extra_figures()
