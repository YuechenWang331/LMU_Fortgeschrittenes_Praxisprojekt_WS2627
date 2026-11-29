# Einführung (Zwischenpräsentation): Kreistyp × Altersgruppe × Welle

Einführungsteil der Zwischenpräsentation bis zur Übergabe an den Modellteil
(`../Modell_Methodische_Roadmap.qmd`). 13 Folien (Titel + Forschungsfrage + Schritte 1–12), Deutsch.

Datengrundlage: bereinigte Daten der Modellauswahl-Pipeline (`Scripts/modellauswahl/`):
**400 Kreise** (Berlin zusammengefasst), **Wellen W1–W8** (132 Wochen), RKI-Bevölkerung, Fälle ohne Altersangabe verteilt.
**Einheit aller Inzidenzen:** gemeldete Fälle je 100.000 Einwohner **und Woche**, Mittel über die 132 Wellenwochen.

---

## 1. Wo liegt der Ordner?

Der Ordner `Einführung` gehört **genau hierhin** (sonst finden die Skripte ihre Pfade nicht):

```
LMU_Fortgeschrittenes_Praxisprojekt_WS2627/          <- Projektwurzel (.Rproj, Arbeitsverzeichnis in RStudio)
├── Scripts/modellauswahl/                           <- Pipeline des Modellteils (00_setup.R, 00_theme.R, run_all.R, …)
├── data_processed/ …                                <- bereinigte .rds-Dateien (von run_all.R erzeugt, nicht in Git)
└── results/
    ├── modellauswahl/figures/fig08_rki_phasen.png   <- einzige Abbildung, die aus dem Modellteil übernommen wird
    └── Zwischenpräsentation/
        └── Einführung/                              <- DIESER ORDNER
            ├── Einfuehrung.qmd                      <- Präsentation MIT Textkästen rechts
            ├── Einfuehrung_nur_Bilder.qmd           <- Präsentation OHNE Textkästen (nur Abbildungen)
            ├── _einfuehrung_folien.qmd              <- der Inhalt aller Folien (beide Versionen nutzen ihn)
            ├── einfuehrung.css                      <- Aussehen (Farben, Schrift, Kästen)
            ├── einfuehrung_nur_bilder.css           <- blendet die Textkästen aus (nur für die Bilder-Version)
            ├── R/E_alles.R                          <- EIN Befehl für alles (Daten, Zahlen, Bilder, Rendern)
            ├── R/E00_daten.R                        <- Code: alle Zahlen   -> tabellen/
            ├── R/E01_abbildungen.R                  <- Code: alle Bilder   -> abbildungen/
            ├── tabellen/                            <- wird von E00 gefüllt
            └── abbildungen/                         <- wird von E01 gefüllt
```

Wer das ZIP bekommt: entpacken und den Ordner `Einführung` nach
`results/Zwischenpräsentation/` legen (bzw. den vorhandenen ersetzen).

## 2. Schritt für Schritt in RStudio

### Kurz: ein Befehl

1. Projekt öffnen: `LMU_Fortgeschrittenes_Praxisprojekt_WS2627.Rproj` (prüfen: `getwd()` = Projektwurzel).
2. In der **Konsole**:
   ```r
   source("results/Zwischenpräsentation/Einführung/R/E_alles.R")
   ```
3. Fertig: `Einführung/Einfuehrung.html` und `Einführung/Einfuehrung_nur_Bilder.html` im Browser öffnen
   (← → blättern, **S** Sprechernotizen, **F** Vollbild).

`E_alles.R` macht der Reihe nach:

| Schritt | Was | Ergebnis |
|---|---|---|
| 1 | nur falls die bereinigten Daten fehlen: Pipeline-Skripte **01, 02, 04, 06, 07, 08, 09** aus `Scripts/modellauswahl/` | `data_processed/modellauswahl/*.rds` |
| 2 | `R/E00_daten.R` | `tabellen/` (alle Zahlen) |
| 3 | `R/E01_abbildungen.R` | `abbildungen/` (E01–E10) |
| 4 | `quarto render` für beide `.qmd` | `Einfuehrung.html`, `Einfuehrung_nur_Bilder.html` |

> **Nicht** `run_all.R` verwenden: Das rechnet alle Modelle (über eine Stunde) und bricht ohne `BOOT_B` ab
> („13_gam_age laeuft mit: bitte BOOT_B setzen“). Für die Einführung wird nichts davon gebraucht.
> `fig08_rki_phasen.png` (Folie 1) liegt schon im Repo unter `results/modellauswahl/figures/`;
> die Kreisgrenzen kommen direkt aus `data_geo/landkreise_simplify200.geojson`.

### Einzeln (falls man nur einen Teil neu machen will)

```r
source("results/Zwischenpräsentation/Einführung/R/E00_daten.R")        # nur Zahlen neu
source("results/Zwischenpräsentation/Einführung/R/E01_abbildungen.R")  # nur Bilder neu
```
Danach `Einfuehrung.qmd` öffnen → **Render**.

Pakete: `data.table`, `ggplot2`, `scales`, für die Karten `sf`, optional `ragg` und `systemfonts`.

> In der `.qmd` die Code-Chunks **nicht** einzeln mit „Run“ ausführen – die Präsentation entsteht nur über **Render**,
> und Render funktioniert erst, wenn `tabellen/` und `abbildungen/` gefüllt sind.

### Typische Fehler

| Meldung | Ursache / Lösung |
|---|---|
| `13_gam_age laeuft mit: bitte BOOT_B setzen` | `run_all.R` gestartet. Stattdessen `E_alles.R` (oben). |
| `Bitte zuerst das Projekt öffnen …` / `cannot open file 'Scripts/…'` | Arbeitsverzeichnis ist nicht die Projektwurzel → `.Rproj` öffnen. |
| `cannot open file '…/tabellen/einfuehrung_zahlen.csv'` beim Rendern | E00 noch nicht gelaufen. |
| Bild fehlt auf einer Folie | E01 noch nicht gelaufen oder Paket `sf` fehlt (`install.packages("sf")`). |
| `there is no package called …` | `install.packages("…")`, dann erneut. |

## 3. Zwei Versionen

| Datei | Aussehen | Wofür |
|---|---|---|
| `Einfuehrung.qmd` | links Abbildung, rechts drei Kästen **Frage / So lesen / Ergebnis** | zum Lesen, zum Verschicken, zum Üben |
| `Einfuehrung_nur_Bilder.qmd` | nur die Abbildung, groß; Folien „Forschungsfrage“, 11 und 12 bleiben mit Text | zum Vortragen: das, was rechts stand, wird gesprochen (Stichworte in den Sprechernotizen, Taste **S**) |

Beide Versionen nutzen **dieselbe** Folien-Datei `_einfuehrung_folien.qmd`. Textänderungen also nur dort machen.
Der Unterschied ist allein die zusätzliche CSS-Datei `einfuehrung_nur_bilder.css`.

## 4. Welche Folie – welches Bild – welcher Code

Spalte „Zeile“ = Stelle in `_einfuehrung_folien.qmd` (Überschrift der Folie, `## …`).
Spalte „Code“ = Abschnitt in `R/E01_abbildungen.R` (Kommentarzeile `# ---- E0x …`).

| Folie | Titel | Abbildung(en) in `abbildungen/` | Code | Daten | Zahlen im Text (`einfuehrung_zahlen.csv`) |
|---|---|---|---|---|---|
| Titel | Stadt oder Land? … | – | YAML-Kopf der `.qmd` | – | – |
| 0 | Forschungsfrage | `E01_karte_kreistyp.png` | Abschnitt **E04b** (darin E01-Karte) | `data_geo/landkreise_simplify200.geojson`, `struct_kreis_const.rds` | `n_kreise`, `n_wochen_wellen` |
| 1 | Acht Wellen | `../../modellauswahl/figures/fig08_rki_phasen.png` | **nicht hier**: `Scripts/modellauswahl/11_figures.R` (fig08) | `covid_agegrp.rds`, `waves.rds` | – |
| 2 | Das Alter macht einen großen Unterschied | `E02_inzidenz_alter.png` | **E02** | `tabellen/E_inzidenz_alter.csv` | `faktor_alter` |
| 3 | Insgesamt melden Großstädte am wenigsten | `E01_karte_kreistyp.png`, `E03_inzidenz_kreistyp.png` | **E04b** (Karte), **E03** | `tabellen/E_kreistyp_gesamt.csv` | `tats_t1`, `tats_t4`, `ratio_tats` |
| 4 | Städte sind jünger | `E04b_karte_anteil_1839.png`, `E01_karte_kreistyp.png`, `E04a_anteil_1839_kreistyp.png` | **E04b**, **E04a** | `struct_kreis_const.rds`, `tabellen/E_kreistyp_alter.csv` | `anteil_1839_t1`, `anteil_1839_t4` |
| 5 | Das Alter ist ein Confounder | `E05_dag_einfach.png` | **E05/E06** (`dag_plot`, `n5`/`e5`) | – | – |
| 6 | Gleiche Altersstruktur | `E07_standardisierung.png` | **E07** | `tabellen/E_kreistyp_gesamt.csv` | `ratio_std`, `ratio_tats` |
| 7 | Gleichaltrige + Altersstruktur | `E08_zerlegung.png` | **E08** | `tabellen/E_kreistyp_gesamt.csv` | `diff_std`, `diff_alter`, `diff_tats` |
| 8 | Gleichaltrige | `E09_gleichaltrige.png` | **E09** | `tabellen/E_kreistyp_alter.csv` | `ratio_1839`, `ratio_7079`, `ratio_ratio` |
| 9 | Jede Welle anders | `E10_heatmap_welle_alter.png` | **E10** | `tabellen/E_kreistyp_welle_alter.csv` | – |
| 10 | Weitere Confounder | `E06_dag_vollstaendig.png` | **E05/E06** (`n6`/`e6`) | – | `ost_t4` |
| 11 | Von der Beschreibung zum Modell | Tabelle (Text in der `.qmd`) | – | – | `ratio_tats`, `ratio_std`, `ratio_1839`, `ratio_7079` |
| 12 | Fazit und Übergabe | – (Text) | – | – | `ratio_tats`, `ratio_std` |

Woher jede Zahl kommt: `R/E00_daten.R`, Abschnitt 5 – jede Zeile von `einfuehrung_zahlen.csv` hat eine Spalte `beschreibung`.
Die Zahlen sind im Folientext **nicht fest eingetippt**, sondern werden beim Rendern eingesetzt (z. B. `` `r z("ratio_std", 3)` ``).
Ändern sich die Daten: `E_alles.R` erneut ausführen, fertig.

### Etwas ändern – wo?

| Ich will … | Datei / Stelle |
|---|---|
| einen Folientext ändern | `_einfuehrung_folien.qmd`, Folie über die Überschrift `## [Nr]{.no} …` suchen |
| eine Abbildung ändern (Farben, Beschriftung) | `R/E01_abbildungen.R`, Abschnitt `# ---- E0x`, danach `E_alles.R` |
| eine Zahl anders berechnen | `R/E00_daten.R`, danach `E_alles.R` |
| Farben / Schrift / Kästen der Folien | `einfuehrung.css` (Farben oben unter `:root`) |
| Sprechernotizen | in `_einfuehrung_folien.qmd` im Block `::: {.notes}` unter der jeweiligen Folie |

## 5. Ins Gruppen-Deck übernehmen (Quarto)

Im gemeinsamen Deck, z. B. `results/Zwischenpräsentation/Zwischenpräsentation.qmd`:

1. Im YAML-Kopf die CSS-Datei(en) ergänzen:
   ```yaml
   format:
     revealjs:
       width: 1600
       height: 900
       css:
         - Einführung/einfuehrung.css
         # - Einführung/einfuehrung_nur_bilder.css   # nur wenn die Version ohne Textkästen gewünscht ist
   ```
2. An der Stelle der Einführung den Pfad setzen und die Folien einbinden:
   ````markdown
   ```{r}
   #| include: false
   E_DIR <- "Einführung"   # Ordner der Einführung relativ zum Gruppen-Deck
   ```

   {{< include Einführung/_einfuehrung_folien.qmd >}}
   ````
Mehr ist nicht anzupassen: Alle Bilder und Zahlen werden über `E_DIR` gefunden, und der Stil greift nur in Folien mit
der Klasse `{.e-slide}` – die Folien des Modellteils bleiben unverändert.

## 6. Definitionen

- **Inzidenz je Welle**: Fälle der Welle ÷ mittlere Bevölkerung der Welle × 100.000 (wie `08_waves.R`, `09_urban_rural.R`).
- **Inzidenz (Einheit der Folien)**: Summe der acht Wellen-Inzidenzen ÷ 132 Wellenwochen = Fälle je 100.000 und Woche.
- **gepoolt**: Fälle und Bevölkerung aller Kreise eines Typs zusammengezählt (bevölkerungsgewichtet, wie `agg_ratio()` in `09_urban_rural.R`).
- **altersstandardisiert**: Σ Inzidenz der Altersgruppe × Standardgewicht; Standardgewicht = Anteil der Altersgruppe an der Bevölkerung aller 400 Kreise.
- **Verhältnis**: Großstadt ÷ dünn besiedelt (< 1 = Großstadt niedriger). Das Modell nutzt die Großstadt als Referenz („Land ÷ Großstadt“).

## 7. Stand und Prüfung

- R-Skripte und Quarto-Dateien sind beim Erstellen **nicht ausgeführt** worden (keine R-Umgebung). Bitte einmal `E_alles.R` laufen lassen.
- Zum Abgleich, Näherung aus den CSV-Tabellen des Modellteils (je 100.000 und Woche):
  6–17 ≈ 447, 70–79 ≈ 165 (Faktor 2,7); tatsächlich Großstadt ≈ 326 vs. dünn besiedelt ≈ 352 (0,929);
  standardisiert ≈ 319 vs. 360 (0,884); Anteil 18–39: 31,4 % vs. 22,8 %; Verhältnis 18–39: 0,857, 70–79: 0,955.
  Die R-Werte sollten sehr nahe daran liegen.

## 8. Änderungen gegenüber dem früheren Entwurf

- 400 statt 383 Kreise; Wellen W1–W8 statt aller 209 Wochen; gepoolt statt Kreis-gleichgewichtet. Einheit wie vorher: je 100.000 und Woche.
- Aussehen wie die HTML-Version v4. Kreistyp-Farben: Großstadt #C4512E, städtisch #E5A43A, verdichtet #9CC77E, dünn besiedelt #2E7D4F
  (abweichend von `KT_COL` des Modellteils); eigene Kreistyp-Karte `E01` statt fig16, damit die Farben auf allen Folien gleich sind.
- Zusätzlich eine Version ohne Textkästen (`Einfuehrung_nur_Bilder.qmd`).

## 9. Offene Punkte

- Kreistyp-Farben mit dem Modellteil vereinheitlichen (eine der beiden Paletten für das ganze Deck).
- Richtung der Verhältnisse abstimmen (Großstadt ÷ Land vs. Land ÷ Großstadt).
- Folie 9 ist nicht adjustiert; nach Adjustierung für das Bundesland (A1) kann sich die Richtung einzelner Felder ändern.
