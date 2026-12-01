# Skripte Modellauswahl

Pipeline von den Rohdaten bis zum **Modellvorschlag A1** (negativ-binomiales GLMM je Welle mit zufälligem Achsenabschnitt je Kreis und θ je Altersgruppe). Das Modell ist in der Gruppe noch nicht entschieden.
**Arbeitsstand mit Abbildungen, gelösten und offenen Problemen:** [`reports/modellauswahl/Modellauswahl_Gesamtbericht.md`](../../reports/modellauswahl/Modellauswahl_Gesamtbericht.md).

Alle Skripte werden aus dem **Wurzelordner des Gruppen-Repos** ausgeführt:

```bash
BOOT_B=0   Rscript Scripts/modellauswahl/run_all.R      # gesamte Pipeline, GAM ohne Bootstrap
BOOT_B=100 Rscript Scripts/modellauswahl/run_all.R      # gesamte Pipeline mit Kreis-Bootstrap wie in den Abbildungen (+ ca. 20 min)
Rscript Scripts/modellauswahl/run_all.R 22              # A1, danach alle Abbildungen
Rscript Scripts/modellauswahl/run_all.R 11              # nur die Abbildungen
Rscript Scripts/modellauswahl/22_main_model_tmb.R       # nur A1 (ca. 2 min mit 8 Kernen; Abbildungen danach mit run_all.R 11)
Rscript Scripts/modellauswahl/27_poisson_nb2_m1.R       # Poisson gegen NB2 in allen 56 m1-Zellen (einzeln)
Rscript Scripts/modellauswahl/run_all.R --release       # Abgabelauf: alles ab 01, BOOT_B = 100
```

- `BOOT_B` ist Pflicht, sobald `13_gam_age.R` mitläuft (sonst bricht `run_all.R` ab): `BOOT_B=0` ersetzt die gespeicherten Bootstrap-Bänder durch modellbasierte, `BOOT_B=100` reproduziert die veröffentlichten.
- `22_main_model_tmb.R`: Zahl der parallelen Prozesse über `MAIN_CORES` (Standard 8).
- Protokoll des letzten Laufs (Modus, Git-Stand, Skripte, Bootstrap, Paketversionen): `results/modellauswahl/session_info.txt`.

| Ordner | Rolle |
|---|---|
| `data_raw/`, `data_geo/` | Eingabe (Rohdaten, Kreisgrenzen) – gemeinsam mit den anderen Teilprojekten |
| `data_processed/modellauswahl/` | bereinigte Daten und gespeicherte Modelle |
| `results/modellauswahl/figures/`, `results/modellauswahl/tables/` | Abbildungen und Tabellen |
| `…/modellauswahl/archiv/` (in `Scripts`, `reports`, `results`, `data_processed`) | Analysen über dem Kursniveau, seit 01.12.2026 nicht mehr Teil der Pipeline ([`archiv/README.md`](archiv/README.md)) |

| Skript | Rolle |
|---|---|
| `22_main_model_tmb.R` | **Hauptmodell A1**: NB-GLMM je Welle mit zufälligem Achsenabschnitt je Kreis und θ je Altersgruppe; LR-Test Kreistyp × Alter (df 18), Holm; Kontrast 80+ gegen 0–5 (`main_*.csv`) |
| `17_joint_age_models.R` | Vorgängermodell (gemeinsames θ + MRF), jetzt Sensitivität für den räumlichen Effekt und GEE |
| `12_models_wave_age.R` | Ausgangsmodell m1 (56 getrennte NB-Modelle) |
| `27_poisson_nb2_m1.R` | Poisson gegen NB2 in allen 56 m1-Zellen (einzeln auszuführen) |

Pfade, Altersgruppen, Kovariaten und Formeln stehen zentral in `00_setup.R`, der Abbildungsstil in `00_theme.R`; Abbildungen entstehen nur in `11_figures.R` (läuft zuletzt). Pakete: data.table, ggplot2, scales, ragg, MASS, sandwich, mgcv, sf, survival, cluster, glmmTMB. `run_all.R --release` rendert hier keine Quarto-Folien; die liegen nur im Arbeitsordner.
