# Modellierung (Zwischenpräsentation): Modellvorschlag A1

Modellteil der Zwischenpräsentation, direkt nach der Einführung (`../Einführung/`).
Hauptteil: **6 Folien, ca. 4:25 Minuten**. Danach 3 Backup-Folien für Rückfragen. Sprache: Deutsch.

## Dateien

| Datei | Inhalt |
|---|---|
| `Modellierung.html` | fertige Folien (im Browser öffnen, ← → blättern, **F** Vollbild) |
| `Sprechtext.md` | **was gesagt wird**, Folie für Folie mit Sprechzeit |
| `Rueckfragen.md` | **Vorbereitung auf Fragen**: wahrscheinliche Fragen mit Kurzantwort, Hintergrundzahlen je Folie, Text zu den Backup-Folien |
| `Modellierung.qmd` | bindet die Folien ein (Reihenfolge unten) |
| `01_…` bis `03_…`, `B1_…` bis `B3_…` | Folieninhalt, nur was für die HTML nötig ist (keine Sprechernotizen) |
| `04_Diskussion.qmd` | Diskussionsfolie, **derzeit nicht eingebunden** (wieder aufnehmen: `{{< include 04_Diskussion.qmd >}}` nach `03_Ergebnisse.qmd` in `Modellierung.qmd`) |
| `modellierung.css` | Aussehen |
| `R/abbildungen.R`, `abb/` | Abbildung der Ergebnisfolie |

Sprechtext und Rückfragen stehen nicht in den qmd-Dateien. Wer eine Folie ändert, passt die beiden `.md`-Dateien mit an.

## Ablauf und Sprechzeit

| # | Folie | Datei | Sprechzeit |
|---|---|---|---|
| 1 | Modell A1 im Überblick + Variablen (mit Schritt ①–⑥ je Variable) | `01_Variablen.qmd` | ≈ 45 s |
| 2 | ① Offset + ② NB2 | `02_Modellaufbau.qmd` | ≈ 40 s |
| 3 | ③ Kreistyp × Altersgruppe + ④ Adjustierung | `02_Modellaufbau.qmd` | ≈ 50 s |
| 4 | ⑤ Kreis-Intercept + ⑥ θ je Altersgruppe = Modell A1 | `02_Modellaufbau.qmd` | ≈ 45 s |
| 5 | Ergebnis: Haupttest je Welle + IRR dünn besiedelt ÷ Großstadt | `03_Ergebnisse.qmd` | ≈ 55 s |
| 6 | Fazit | `03_Ergebnisse.qmd` | ≈ 30 s |

Summe ≈ 4:25. Der Vortragstext steht in `Sprechtext.md`.

Die Folien 2–4 bauen das Modell schrittweise auf: oben die Schrittleiste ①–⑥, unten die Gleichung,
die von Folie zu Folie wächst (neuer Teil orange). Folie 1 zeigt das vollständige Modell A1 als Überblick, Folie 4 kommt wieder dort an.

## Notation

Die Folien verwenden die Notation des [Gesamtberichts (Langfassung im Archiv)](../../../reports/modellauswahl/archiv/Modellauswahl_Gesamtbericht_langfassung_2026-12-02.md). Die feste Komponente enthält $\beta_{0a}$ und drei altersgruppenspezifische Koeffizientenvektoren.

| Symbol | Bedeutung |
|---|---|
| $k$, $a$ | Kreis (400), Altersgruppe (7) |
| $Y_{ka}$ | Gemeldete Fälle je Kreis und Altersgruppe in der Welle |
| $\log(\text{Bevölkerung}_ {ka})$ | Offset mit festem Koeffizienten 1 |
| $\beta_{0a}$ | Achsenabschnitt je Altersgruppe |
| $\boldsymbol{\beta}_ {1a}$ | Kreistyp-Koeffizienten für T2–T4 gegenüber T1. Für Typ $t$ gilt $\mathrm{IRR}_ {a,t}=\exp(\beta_{1a,t})$. |
| $\boldsymbol{\beta}_ {2a}$ | Koeffizienten der 15 Bundesland-Dummys je Altersgruppe |
| $\boldsymbol{\beta}_ {3a}$ | Koeffizienten der drei weiteren Strukturmerkmale je Altersgruppe |
| $\gamma_k$ | Gemeinsamer zufälliger Achsenabschnitt eines Kreises mit $\gamma_k\sim\mathcal N(0,\sigma_\gamma^2)$ |
| $\theta_a$ | Dispersionsparameter je Altersgruppe |

Unter $H_0$ gilt $\boldsymbol{\beta}_ {1a}=\boldsymbol{\beta}_ 1$ für alle sieben Altersgruppen. Der LR-Test hat 18 Freiheitsgrade je Welle. Die acht p-Werte werden nach Holm korrigiert.

## Backup (nur bei Rückfragen)

| Folie | Datei | Wofür |
|---|---|---|
| Kreistyp-Effekte aller drei Kreistypen (fig27) | `B1_Alle_Kreistypen.qmd` | „Und T2, T3?“ – die Ergebnisfolie zeigt nur T4 |
| Modelldiagnostik (Dispersion, Residualkorrelation, Moran's I) | `B2_Modelldiagnostik.qmd` | Fragen zu Restkorrelation, Dispersion 40–59, räumlicher Abhängigkeit |
| Kovariatenwahl (Sensitivitätsanalyse aus A1_Faktor) | `B3_Kovariaten.qmd` | Fragen zur Kovariatenwahl und zum Einfluss auf die Kreistyp-Kontraste |

Was zu jeder Backup-Folie gesagt wird, steht in `Rueckfragen.md`.

## Abstimmung mit der Einführung

- **Richtung der Verhältnisse:** Die Einführung rechnet Großstadt ÷ Land, das Modell Land ÷ Großstadt (Kehrwert). Steht auf Folie 3 und im Ergebnis.
- **Farben:** wie Einführung E10: **orange = Großstadt höher, blau = ländlicher Kreis höher**.
- **Inzidenz:** Die Einführung zeigt Fälle je 100.000 und Woche; das Modellbeispiel auf Folie 2 ist die kumulative Inzidenz der Welle.

## Rendern

```bash
quarto render "results/Zwischenpräsentation/Modellierung/Modellierung.qmd"
```

Stil: `modellierung.css`. Die Regeln für die Folien 1–6 und B1 beginnen mit `.hm-` und greifen nur in Folien
mit der Klasse `.hm-slide`.

## Abbildung

```bash
Rscript "results/Zwischenpräsentation/Modellierung/R/abbildungen.R"
```

Aus dem Wurzelordner des Repos ausführen. Das Skript liest `main_kt_coef.csv` und `main_tests.csv` aus `results/modellauswahl/tables/` und schreibt `abb/ergebnis_heatmap_T4.png` für Folie 5. Backup B1 verwendet `results/modellauswahl/figures/fig27_hauptmodell_kreistyp_alter.png`.

## Woher die Zahlen kommen

| Aussage | Quelle |
|---|---|
| IRR, 95-%-Intervalle (W5-Tabelle, Heatmap) | `results/modellauswahl/tables/main_kt_coef.csv` |
| LR-Haupttest, Holm-p, Moran's I | `results/modellauswahl/tables/main_tests.csv` (Holm-p in `p_holm_LR`) |
| Standardabweichung $\sigma_\gamma$ und bedingte Pearson-Dispersion von A1 | `results/modellauswahl/tables/main_dispersion.csv` |
| Poisson gegen NB2 (28,04 → 1,10) | `poisson_nb2_m1_dispersion_summary.csv` |
| 80+ ÷ 0–5 (Rückfragen) | `results/modellauswahl/tables/main_alt_jung.csv` |
| Residualkorrelation 0,71 in der früheren Variante A1_Faktor | `results/modellauswahl/archiv/tables/a1diag_boot_residkorrelation.csv` |
| Kovariatensätze K0–K5 (B3, frühere Variante A1_Faktor) | `results/modellauswahl/archiv/tables/a1kov_*.csv`, [Sensitivitätsbericht](../../../reports/modellauswahl/archiv/A1_Kovariatensaetze.md) |
| Lehrbeispiel Adjustierung (+18 → +15 → +8 %) | `reports/modellauswahl/archiv/Modellauswahl_Gesamtbericht_langfassung_2026-12-02.md`, Abschnitt 9, Schritt 4 (nicht in den Projekttabellen) |

## Gruppen-Deck

`../Zwischenpräsentation_final.qmd` bindet dieselben Modellfolien ein und enthält die Backup-Folien am Ende.

```bash
quarto render "results/Zwischenpräsentation/Zwischenpräsentation_final.qmd"
```
