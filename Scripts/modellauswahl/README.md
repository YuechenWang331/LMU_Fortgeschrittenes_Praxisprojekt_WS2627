# Skripte Modellauswahl

**Notation (seit 02.12.2026, gemeinsam mit der Gruppe):** i = Kreis (400), a = Altersgruppe (7), k = Kreistyp mit k₀ = Großstadt (Referenz), k₁ = städtisch, k₂ = ländlich mit Verdichtung, k₃ = dünn besiedelt. In den Skripten und Tabellen heißen die Typen weiter T1–T4 (T1 = k₀, T4 = k₃); sie wurden nicht umbenannt.


Pipeline von den Rohdaten bis zum **Modellvorschlag A1** (negativ-binomiales GLMM je Welle mit zufälligem Achsenabschnitt je Kreis und θ je Altersgruppe). Das Modell ist in der Gruppe noch nicht entschieden.
**Gesamtbericht (kurz):** [`reports/modellauswahl/Modellauswahl_Gesamtbericht.md`](../../reports/modellauswahl/Modellauswahl_Gesamtbericht.md). Die ausführliche Fassung mit Abbildungen, gelösten und offenen Problemen liegt im Archiv: [`Modellauswahl_Gesamtbericht_langfassung_2026-12-02.md`](../../reports/modellauswahl/archiv/Modellauswahl_Gesamtbericht_langfassung_2026-12-02.md).

Alle Skripte werden aus dem **Wurzelordner des Gruppen-Repos** ausgeführt:

```bash
Rscript Scripts/modellauswahl/run_all.R                 # gesamte Pipeline (ca. 15 min)
Rscript Scripts/modellauswahl/run_all.R 22              # A1, danach alle Abbildungen
Rscript Scripts/modellauswahl/run_all.R 11              # nur die Abbildungen
Rscript Scripts/modellauswahl/22_main_model_tmb.R       # nur A1 (ca. 2 min mit 8 Kernen; Abbildungen danach mit run_all.R 11)
Rscript Scripts/modellauswahl/27_poisson_nb2_m1.R       # Poisson gegen NB2 in allen 56 m1-Zellen (einzeln)
Rscript Scripts/modellauswahl/32_a1_ohne_strukturmerkmale.R  # Sensitivität: A1 ohne SGB-II, 65+, Tourismus (ca. 1 min, einzeln)
Rscript Scripts/modellauswahl/33_a1_kovariaten_zerlegung.R   # W6, 0–5, Typ 4: alle 8 Merkmalskombinationen und Zerlegung (ca. 1 min, einzeln)
Rscript Scripts/modellauswahl/34_a1_nur_kreistyp.R           # Aufbau für die Folien: A1 nur mit Kreistyp, ohne Bundesland und Strukturmerkmale (ca. 40 s, einzeln)
Rscript Scripts/modellauswahl/run_all.R --release       # Abgabelauf: alles ab 01
```

- `13_gam_age.R` (GAM mit Einzelalter) rechnet seit 02.12.2026 ohne Kreis-Bootstrap; die Bänder in fig13/fig14 sind modellbasiert und eher zu schmal. Die Fassung mit Bootstrap liegt in `archiv/13_gam_age_bootstrap.R`.
- `22_main_model_tmb.R`: Zahl der parallelen Prozesse über `MAIN_CORES` (Standard 8).
- Protokoll des letzten Laufs (Modus, Git-Stand, Skripte, Paketversionen): `results/modellauswahl/session_info.txt`.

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
| `32_a1_ohne_strukturmerkmale.R` | Sensitivität: A1 ohne die drei Strukturmerkmale (nur Bundesland), gleiche Spezifikation, Haupttest und Holm wie in 22; schreibt `a1_ohne_strukturmerkmale_*.csv`, `main_*.csv` bleiben unverändert (einzeln auszuführen) |
| `33_a1_kovariaten_zerlegung.R` | Beispiel W6, 0–5 Jahre, Typ 4: IRR in allen 8 Kombinationen von SGB-II-Quote, Anteil 65+ und Tourismus (A1-Spezifikation) und Zerlegung der Veränderung über die 6 Reihenfolgen; schreibt `a1_kovariaten_zerlegung_w6*.csv` (einzeln auszuführen) |
| `34_a1_nur_kreistyp.R` | Schrittweiser Aufbau von A1 für die Folien: Kreistyp-Koeffizienten im Modell nur mit Kreistyp (ohne Bundesland, ohne Strukturmerkmale), sonst gleiche Spezifikation wie 22; schreibt `a1_aufbau_nur_kreistyp_kt_coef.csv` (einzeln auszuführen) |

Pfade, Altersgruppen, Kovariaten und Formeln stehen zentral in `00_setup.R`, der Abbildungsstil in `00_theme.R`; Abbildungen entstehen nur in `11_figures.R` (läuft zuletzt). Pakete: data.table, ggplot2, scales, ragg, MASS, sandwich, mgcv, sf, glmmTMB. `run_all.R --release` rendert hier keine Quarto-Folien; die liegen nur im Arbeitsordner.
