# Archiv Modellauswahl (seit 01.12.2026)

Am 01.12.2026 wurde das Projekt auf das Niveau der Kurse zurückgeführt (Lineare Modelle, Konzepte der statistischen Modellierung, Inferenz). Hauptmodell ist seitdem **A1** mit zufälligem Achsenabschnitt je Kreis ([`../22_main_model_tmb.R`](../22_main_model_tmb.R)).

In den `archiv/`-Ordnern liegen die Analysen über diesem Niveau. Alle sind mit dem früheren Hauptmodell gerechnet, das bis 30.11.2026 „A1“ hieß und jetzt **A1_Faktor** heißt. A1_Faktor ist ein Kreis-Faktor mit eigener Ladung je Altersgruppe, `rr(0 + grp | ags, d = 1)`. Gegenüber A1 ändert es die Kreistyp-Effekte kaum (r = 0,999) und führt zu denselben Testentscheidungen.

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

Die Ergebnisse liegen hier:

- **Tabellen:** `results/modellauswahl/archiv/tables/`.
- **Abbildungen:** `results/modellauswahl/archiv/figures/`, darunter `fig27_a1faktor_kreistyp_alter.png`, die frühere fig27 (A1_Faktor).
- **Modellobjekte:** `data_processed/modellauswahl/archiv/`.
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
- **Andere Teile des Repos:** `Scripts/Modellvergleich/` und die Folien der Zwischenpräsentation lesen die A1_Faktor-Tabellen direkt aus `results/modellauswahl/archiv/tables/` (`DIR_TAB_ARCHIV` in `00_setup.R`).
