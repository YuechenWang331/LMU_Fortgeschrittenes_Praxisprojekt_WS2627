# Archiv Modellauswahl (seit 01.12.2026, ergänzt 02.12.2026)

Am 01.12.2026 wurde das Projekt auf das Niveau der Kurse zurückgeführt (Lineare Modelle, Konzepte der statistischen Modellierung, Inferenz). Hauptmodell ist seitdem **A1** mit zufälligem Achsenabschnitt je Kreis ([`../22_main_model_tmb.R`](../22_main_model_tmb.R)).

In den `archiv/`-Ordnern liegen die Analysen über diesem Niveau. Am 02.12.2026 kamen die Skripte 18–21 und die Bootstrap-Fassung von 13 dazu. Alle sind mit dem früheren Hauptmodell gerechnet, das bis 30.11.2026 „A1“ hieß und jetzt **A1_Faktor** heißt. A1_Faktor ist ein Kreis-Faktor mit eigener Ladung je Altersgruppe, `rr(0 + grp | ags, d = 1)`. Gegenüber A1 ändert es die Kreistyp-Effekte kaum (r = 0,999) und führt zu denselben Testentscheidungen.

| Skript | Inhalt | Bericht (`reports/modellauswahl/archiv/`) |
|---|---|---|
| `22_a1faktor_model_tmb.R` | A1_Faktor; Skript 22 in der Fassung vom 30.11.2026, Ausgaben heißen jetzt `a1faktor_*` | ausführlicher Gesamtbericht, Abschnitt 9–10 |
| `23_cross_wave_tmb.R` | Option D: ein Modell über alle Wellen | Gesamtbericht 11.4 |
| `24_spatial_theta_inla.R` | Option III: A1_Faktor mit räumlichem Kreis-Faktor (BYM2, INLA) | Gesamtbericht 11.3 |
| `25_rank2_tmb.R` | Rang 2: zwei Kreis-Faktoren | Gesamtbericht 11.5 |
| `26_a1_diag_00` … `05` | simulationsbasierte Residualdiagnostik, parametrischer Bootstrap | `A1_Simulationsbasierte_Residualdiagnostik.md` |
| `28_a1_kovsets_01`, `02` | A1_Faktor mit sieben Kovariatensätzen | `A1_Kovariatensaetze.md` |
| `29_kalib_00` … `02` | Kalibrierung des Haupttests (Simulation) | `A1_Kalibrierung_Haupttest.md` |
| `30_rang2_ref_01`, `02` | Simulationsreferenz für Rang 2 | `Rang2_Simulationsreferenz.md` |
| `31_ausreisser_01`, `02` | Sensitivität ohne auffällige Kreise | `A1_Sensitivitaet_auffaellige_Kreise.md` |
| `18_gam_age_density.R` | Bevölkerungsdichte × Alter als glatte Fläche (Tensorprodukt, mgcv); fig20, fig21 | Gesamtbericht (ausführlich) |
| `19_covariates_pca_cv.R` | PCA der 26 Strukturmerkmale, 10-fache Kreuzvalidierung der Kovariatensätze S0–S3; fig22, fig23 | Gesamtbericht (ausführlich), Abschnitt 12 |
| `20_wave_arrival.R` | Ankunftszeit der Wellen je Kreis (Kaplan-Meier, Cox mit Strata und Cluster); fig24, fig25 | Gesamtbericht (ausführlich), 5.3 |
| `21_cluster_typology.R` | datengetriebene Clustertypologie statt BBSR-Kreistyp (verworfen); fig26 | Gesamtbericht (ausführlich), 7.5 |
| `13_gam_age_bootstrap.R` | `13_gam_age.R` mit Kreis-Bootstrap (`BOOT_B`), Stand 01.12.2026; die laufende Fassung rechnet ohne Bootstrap | Gesamtbericht (ausführlich) |
| `11_figures_archiviert.R` | Abbildungscode für fig20–fig26 (aus `11_figures.R` herausgelöst) | – |

Die Ergebnisse liegen hier:

- **Tabellen:** `results/modellauswahl/archiv/tables/`.
- **Abbildungen:** `results/modellauswahl/archiv/figures/`, darunter `fig27_a1faktor_kreistyp_alter.png`, die frühere fig27 (A1_Faktor).
- **Modellobjekte:** `data_processed/modellauswahl/archiv/`.
- **Langfassung des Gesamtberichts vom 02.12.2026 (Kursniveau, ersetzt durch die Kurzfassung):** [`reports/modellauswahl/archiv/Modellauswahl_Gesamtbericht_langfassung_2026-12-02.md`](../../../reports/modellauswahl/archiv/Modellauswahl_Gesamtbericht_langfassung_2026-12-02.md).
- **Ausführliche Fassung des Gesamtberichts vom 01.12.2026:** [`reports/modellauswahl/archiv/Modellauswahl_Gesamtbericht_ausfuehrlich_2026-12-01.md`](../../../reports/modellauswahl/archiv/Modellauswahl_Gesamtbericht_ausfuehrlich_2026-12-01.md).

## Hinweise zum Ausführen

Die Skripte werden **nicht gepflegt** und laufen nicht in `run_all.R`.

- **Pfade:** Sie lesen und schreiben weiter in den Hauptordnern (`DIR_TAB`, `DIR_FIG`, `DIR_CLEAN` aus `00_setup.R`). Nur die `source()`-Aufrufe zwischen den Archivskripten zeigen auf `archiv/`.
- **Erneut rechnen:**
  1. Die benötigten Eingaben aus den Archivordnern zurück in die Hauptordner kopieren, z. B. `a1faktor_*.csv` und `a1diag_*.csv`.
  2. `22_a1faktor_model_tmb.R` laufen lassen.
  3. Danach die übrigen Skripte in der Reihenfolge 23–25, 26, 28–31.
  4. Die Ausgaben wieder ins Archiv verschieben.
- **Abbildungen:** fig28 (Option D) und fig29 (Option III) zeichnet `11_figures.R`, sobald die Tabellen `crosswave_*` bzw. `inla_*` in `results/modellauswahl/tables/` liegen.
- **Skripte 18–21:** Ihre Ausgaben liegen in `results/modellauswahl/archiv/tables/` (`gam_surface_*`, `pca_*`, `cv_*`, `arrival_*`, `cluster_*`), `…/archiv/figures/` (fig20–fig26) und `data_processed/modellauswahl/archiv/kreis_cluster.rds`. Zum erneuten Rechnen Skript und benötigte Eingaben zurück in die Hauptordner kopieren. `28_a1_kovsets_01_fit.R` und `28_a1_kovsets_02_auswertung.R` brauchen dafür `pca_loadings.csv` und `cv_kt_sensitivity.csv` im Ordner `results/modellauswahl/tables/`.
- **Andere Teile des Repos:** `Scripts/Modellvergleich/` und die Folien der Zwischenpräsentation lesen die A1_Faktor-Tabellen direkt aus `results/modellauswahl/archiv/tables/` (`DIR_TAB_ARCHIV` in `00_setup.R`).
