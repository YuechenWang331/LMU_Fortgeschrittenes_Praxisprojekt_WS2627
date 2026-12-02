# Folien: Einführung und Modell A1 (Zwischenpräsentation)

| Datei | Inhalt |
|---|---|
| `A1_Zwischenpraesentation.qmd` | Folien (Quarto revealjs, 1600 × 900): Titel, Einführung 1–6, Modell A1 (Variablen, sechs Schritte, Adjustierung, Ergebnis, Fazit), Backup B1–B4 |
| `A1_Zwischenpraesentation.html` | gerenderte Folien (eigenständige Datei) |
| `praesentation.css` | Stil; Basis ist `results/Zwischenpräsentation/Modellierung/modellierung.css`, ergänzt um die Einführungsfolien |
| `R/abbildungen.R` | erzeugt `abb/*.png` und `tabellen/kennzahlen.csv` |
| `Sprechtext.md`, `Rueckfragen.md` | Sprechtext je Folie und mögliche Rückfragen (getrennt von den Folien) |

Die Einführung ist an die Einführungsfolien eines Gruppenmitglieds angelehnt (Aufbau, Frage / So lesen / Ergebnis). Die Zahlen sind aber mit denselben 400 Kreisen wie das Modell gerechnet und durchgehend als **Land ÷ Großstadt** angegeben. Modellzahlen: A1 aus `results/modellauswahl/tables/main_*.csv` (Skript 22).

Aus dem Wurzelordner des Repos:

```bash
LANG=de_DE.UTF-8 Rscript reports/modellauswahl/ppt/R/abbildungen.R
```

```bash
quarto render reports/modellauswahl/ppt/A1_Zwischenpraesentation.qmd
```
