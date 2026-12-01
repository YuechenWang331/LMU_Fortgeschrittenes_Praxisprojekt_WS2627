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
| 4 | ⑤ Kreis-Faktor + ⑥ θ je Altersgruppe = Modell A1 | `02_Modellaufbau.qmd` | ≈ 45 s |
| 5 | Ergebnis: Haupttest je Welle + IRR dünn besiedelt ÷ Großstadt | `03_Ergebnisse.qmd` | ≈ 55 s |
| 6 | Fazit | `03_Ergebnisse.qmd` | ≈ 30 s |

Summe ≈ 4:25. `Sprechtext.md` hat 527 Wörter, bei 130 Wörtern pro Minute 4,1 min.

Die Folien 2–4 bauen das Modell schrittweise auf: oben die Schrittleiste ①–⑥, unten die Gleichung,
die von Folie zu Folie wächst (neuer Teil orange). Folie 1 zeigt das vollständige Modell A1 als Überblick, Folie 4 kommt wieder dort an.

## Notation

Angelehnt an die Vorlesung (Rückmeldung aus der Gruppe, 30.11.2026): Variablen stehen als Wörter in der Formel,
$\beta$ sind feste Effekte, $\gamma_i$ ist der Random Effect.

| Symbol | Bedeutung |
|---|---|
| $i$, $j$ | Kreis (400), Altersgruppe (7) |
| $\text{Fälle}_{ij}$, $\text{Einwohner}_{ij}$ | Zielgröße, Offset |
| $\beta_{0j}$ | Grundniveau je Altersgruppe |
| $\beta_{1j}$ | Kreistyp-Effekt je Altersgruppe (3 Einträge T2–T4, Referenz Großstadt); IRR $= \exp(\beta_{1j})$ |
| $\beta_{2j}$, $\beta_{3j}$ | Bundesland (dummy-kodiert), drei Strukturmerkmale |
| $\lambda_j \gamma_i$ | Kreis-Faktor: $\gamma_i \sim \mathcal{N}(0,1)$ je Kreis, Gewicht $\lambda_j$ je Altersgruppe |
| $\theta_j$ | Dispersion je Altersgruppe |

Haupttest: $H_0: \beta_{11} = \dots = \beta_{17}$. Frühere Fassung: $Y_{ka}$, $N_{ka}$, $\alpha_a$, $\beta_{a,T(k)}$,
$\gamma_{a,B(k)}$ (Bundesland), $\delta_a$, $\lambda_a u_k$, $\theta_a$ (dieselben Größen in derselben Reihenfolge).

## Backup (nur bei Rückfragen)

| Folie | Datei | Wofür |
|---|---|---|
| Kreistyp-Effekte aller drei Kreistypen (fig27) | `B1_Alle_Kreistypen.qmd` | „Und T2, T3?“ – die Ergebnisfolie zeigt nur T4 |
| Modelldiagnostik (Dispersion, Residualkorrelation, Moran's I) | `B2_Modelldiagnostik.qmd` | Fragen zu Restkorrelation, Dispersion 40–59, räumlicher Abhängigkeit |
| Kovariatenwahl (A1 mit sieben Kovariatensätzen) | `B3_Kovariaten.qmd` | Fragen zur Kovariatenwahl und zur Robustheit des Haupttests |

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

Aus dem Wurzelordner des Repos ausführen. Das Skript liest nur fertige Tabellen aus `results/modellauswahl/archiv/tables/`
(`a1faktor_kt_coef.csv`, `a1faktor_tests.csv`) und schreibt `abb/ergebnis_heatmap_T4.png` (Folie 5).
Übernommen aus dem Modellteil: `archiv/figures/fig27_a1faktor_kreistyp_alter.png` (Backup B1; frühere fig27).

## Woher die Zahlen kommen

| Aussage | Quelle |
|---|---|
| IRR, 95-%-Intervalle (W5-Tabelle, Heatmap) | `results/modellauswahl/archiv/tables/a1faktor_kt_coef.csv` |
| Haupttest, Holm-p, Moran's I | `results/modellauswahl/archiv/tables/a1faktor_tests.csv` |
| Ladungen, Pearson-Dispersion A1 | `results/modellauswahl/archiv/tables/a1faktor_dispersion.csv` |
| Poisson gegen NB2 (28,04 → 1,10) | `poisson_nb2_m1_dispersion_summary.csv` |
| 80+ ÷ 0–5 (Rückfragen) | `rank2_alt_jung.csv` (Zeilen A1) |
| Bootstrap-Referenz 40–59, Residualkorrelation 0,71 | `a1diag_boot_dispersion.csv`, `a1diag_boot_residkorrelation.csv` |
| Kovariatensätze K0–K5 (B3) | `a1kov_vergleich.csv`, `a1kov_zerlegung.csv`, `a1kov_tests_holm.csv`; Bericht `reports/modellauswahl/A1_Kovariatensaetze.md` |
| Lehrbeispiel Adjustierung (+18 → +15 → +8 %) | `reports/modellauswahl/Modellauswahl_Gesamtbericht.md`, Abschnitt 9, Schritt 4 (nicht in den Projekttabellen) |

## Ins Gruppen-Deck übernehmen

In `../Zwischenpräsentation.qmd` (Folie „Modellwahl“):

1. Im YAML-Kopf die CSS-Datei ergänzen: `css: [Modellierung/modellierung.css]` (bei mehreren Dateien als Liste).
2. Die Folien mit Pfad einbinden, z. B. `{{< include Modellierung/01_Variablen.qmd >}}` usw.
   Die Backup-Folien (`B1`–`B3`) ans Ende des Gruppen-Decks setzen, nicht direkt hinter den Modellteil.
   Die Bildpfade in den Folien sind relativ zu diesem Ordner (`abb/…`, `../../modellauswahl/figures/…`) und
   müssen im Gruppen-Deck um `Modellierung/` ergänzt werden.
