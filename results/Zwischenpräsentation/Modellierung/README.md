# Modellierung (Zwischenpräsentation): Modellvorschlag A1

Modellteil der Zwischenpräsentation, direkt nach der Einführung (`../Einführung/`).
Hauptteil: **6 Folien, ca. 4:20 Minuten**. Danach 3 Backup-Folien für Rückfragen. Sprache: Deutsch.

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
| 1 | Modell A1 im Überblick + Variablen (mit Schritt ①–⑥ je Variable) | `01_Variablen.qmd` | ≈ 40 s |
| 2 | ① Offset + ② NB2 | `02_Modellaufbau.qmd` | ≈ 40 s |
| 3 | ③ Kreistyp × Altersgruppe + ④ Adjustierung | `02_Modellaufbau.qmd` | ≈ 45 s |
| 4 | ⑤ Kreis-Faktor + ⑥ θ je Altersgruppe = Modell A1 | `02_Modellaufbau.qmd` | ≈ 40 s |
| 5 | Ergebnis: Haupttest je Welle + IRR dünn besiedelt ÷ Großstadt | `03_Ergebnisse.qmd` | ≈ 55 s |
| 6 | Fazit (mit den offenen Punkten) | `03_Ergebnisse.qmd` | ≈ 40 s |

Summe ≈ 4:20. `Sprechtext.md` hat 520 Wörter, bei 130 Wörtern pro Minute 4,0 min.

Die Folien 2–4 bauen das Modell schrittweise auf: oben die Schrittleiste ①–⑥, unten die Gleichung,
die von Folie zu Folie wächst (neuer Teil orange). Folie 1 zeigt das vollständige Modell A1 als Überblick, Folie 4 kommt wieder dort an.

## Backup (nur bei Rückfragen)

| Folie | Datei | Wofür |
|---|---|---|
| Kreistyp-Effekte aller drei Kreistypen (fig27) | `B1_Alle_Kreistypen.qmd` | „Und T2, T3?“ – die Ergebnisfolie zeigt nur T4 |
| Modelldiagnostik (Dispersion, Residualkorrelation, Moran's I) | `B2_Modelldiagnostik.qmd` | Fragen zu Restkorrelation, Dispersion 40–59, räumlicher Abhängigkeit |
| Kovariatenwahl (Kreuzvalidierung m1) | `B3_Kovariaten.qmd` | Fragen zur Kovariatenwahl |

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

Aus dem Wurzelordner des Repos ausführen. Das Skript liest nur fertige Tabellen aus `results/modellauswahl/tables/`
(`main_kt_coef.csv`, `main_tests.csv`) und schreibt `abb/ergebnis_heatmap_T4.png` (Folie 5).
Übernommen aus dem Modellteil: `fig27_hauptmodell_kreistyp_alter.png` (Backup B1).

## Woher die Zahlen kommen

| Aussage | Quelle |
|---|---|
| IRR, 95-%-Intervalle (W5-Tabelle, Heatmap) | `results/modellauswahl/tables/main_kt_coef.csv` |
| Haupttest, Holm-p, Moran's I | `main_tests.csv` |
| Ladungen, Pearson-Dispersion A1 | `main_dispersion.csv` |
| Poisson gegen NB2 (28,04 → 1,10) | `poisson_nb2_m1_dispersion_summary.csv` |
| 80+ ÷ 0–5 (Rückfragen) | `rank2_alt_jung.csv` (Zeilen A1) |
| Bootstrap-Referenz 40–59, Residualkorrelation 0,71 | `a1diag_boot_dispersion.csv`, `a1diag_boot_residkorrelation.csv` |
| Lehrbeispiel Adjustierung (+18 → +15 → +8 %) | `reports/modellauswahl/Modellauswahl_Gesamtbericht.md`, Abschnitt 9, Schritt 4 (nicht in den Projekttabellen) |

## Ins Gruppen-Deck übernehmen

In `../Zwischenpräsentation.qmd` (Folie „Modellwahl“):

1. Im YAML-Kopf die CSS-Datei ergänzen: `css: [Modellierung/modellierung.css]` (bei mehreren Dateien als Liste).
2. Die Folien mit Pfad einbinden, z. B. `{{< include Modellierung/01_Variablen.qmd >}}` usw.
   Die Backup-Folien (`B1`–`B3`) ans Ende des Gruppen-Decks setzen, nicht direkt hinter den Modellteil.
   Die Bildpfade in den Folien sind relativ zu diesem Ordner (`abb/…`, `../../modellauswahl/figures/…`) und
   müssen im Gruppen-Deck um `Modellierung/` ergänzt werden.
