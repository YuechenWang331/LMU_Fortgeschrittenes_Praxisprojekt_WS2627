# Rückfragen · Modellteil A1

Vorbereitung auf Fragen nach dem Vortrag. Oben die wahrscheinlichsten Fragen mit Kurzantwort und der Folie, die man zeigen kann; darunter alle Hintergrundzahlen nach Folien und die drei Backup-Folien (B1–B3 in `Modellierung.html` nach der Folie „Backup“).

## Wahrscheinliche Fragen

| Frage | Kurzantwort | Zeigen |
|---|---|---|
| Warum negativ-binomial und nicht Poisson? | Pearson-Dispersion bei Poisson im Median 28,04, in allen 56 Modellen über 2; bei NB2 1,10. Mit Poisson wären die Standardfehler etwa 5-mal zu klein. | Folie 2, B2 |
| Was ist der zufällige Achsenabschnitt? | Die sieben Altersgruppen in Kreis $k$ teilen sich $\gamma_k\sim\mathcal N(0,\sigma_\gamma^2)$. Es verschiebt ihren linearen Prädiktor gemeinsam. | Folie 4 |
| Was genau ist die IRR? | $\exp(\beta_{1a,t})$ ist das adjustierte Inzidenzratenverhältnis von Typ $t$ gegenüber T1 in Altersgruppe $a$. 0,90 entspricht etwa 10 % niedrigerer, 1,15 etwa 15 % höherer Inzidenz. | Folie 3 |
| Und die Kreistypen T2 und T3? | In 48 von 56 Welle-Alter-Kombinationen liegen T2–T4 auf derselben Seite der Großstadt. Eine strikte Abstufung gibt es in 19 von 56 Kombinationen. | B1 |
| Welche Altersgruppen unterscheiden sich genau? | Der explorative Einzelkontrast für T4 vergleicht 80+ mit 0–5. Die IRR-Verhältnisse betragen 1,36 in W2, 1,28 in W5 und 1,39 in W6. In sechs Wellen schließt das unkorrigierte Intervall die 1 aus. | Folie 5 |
| Ist der Haupttest verlässlich? | W3–W6 zeigen die stabilste Evidenz. W2 und W8 reagieren empfindlicher auf Änderungen der Modellstruktur. Simulationsanalysen der früheren Variante A1_Faktor zeigen zusätzliche Restkorrelationen zwischen benachbarten Altersgruppen. | Folie 5, B2 |
| Ist W8 signifikant? | In A1 ist der Holm-korrigierte p-Wert 0,025 (LR-Test). Der Befund hängt von der Spezifikation und dem genauen Wellenende ab. | Folie 5 |
| Warum gerade diese drei Kovariaten? | Der vorläufige Satz K1 enthält SGB-II-Bezug, den Anteil 65+ und log Übernachtungen je Einwohner. Frühere Vergleiche der Kovariatensätze zeigen vor allem Änderungen in der Stärke der Kreistyp-Kontraste. Die endgültige Auswahl ist offen. | B3 |
| Räumliche Abhängigkeit? | Moran's I der Kreis-Residuen reicht in A1 von 0,05 bis 0,21. In W2–W8 liegt der nominale p-Wert unter 0,05. | B2 |
| Warum ist die Dispersion bei 40–59 so niedrig? | Diese Gruppe liefert viel Information für die Schätzung von $\gamma_k$. Dadurch fallen ihre bedingten Residuen kleiner aus. | B2 |
| Ändert sich das Altersmuster formal über die Wellen? | A1 prüft Altersunterschiede je Welle. Die Folien vergleichen die acht Modelle deskriptiv. Einen formalen Test über die Wellen enthält die separate archivierte Analyse Option D. | Folie 5 |
| Warum Wellen statt Wochen? | Mit Wochen haben 20,8 % der Zellen weniger als 5 Fälle, mit Wellen 2,2 %. Auf Wellenebene ähnliche IRR, aber die Dynamik innerhalb einer Welle geht verloren. | – |
| Ist das kausal? | Nein. Beschreibende Zusammenhänge zwischen Kreistyp und gemeldeten Fällen; die Meldungen hängen auch vom Testen ab. | – |

## Hintergrund zu den Vortragsfolien

### Folie 1 · Modell A1 erklärt die Fälle je Kreis und Altersgruppe – ein Modell je Welle

Der Index $k$ steht für den Kreis, $a$ für die Altersgruppe. $Y_{ka}$ sind die gemeldeten Fälle innerhalb einer Welle. Der Bevölkerungs-Offset hat den festen Koeffizienten 1. Kreistyp und Bundesland sind dummy-kodiert. $\boldsymbol{\beta}_ {1a}$ hat drei Einträge für T2–T4 gegenüber T1, $\boldsymbol{\beta}_ {2a}$ hat 15 für Bundesland und $\boldsymbol{\beta}_ {3a}$ drei für die weiteren Strukturmerkmale. Das ergibt 21 Kreistyp-Koeffizienten je Welle und 168 über acht Wellen.

Fälle ohne Altersangabe (0,085 %) wurden innerhalb von Kreis und Woche proportional verteilt, deshalb sind die Fallzahlen nicht ganzzahlig. Alle festen Koeffizienten werden je Altersgruppe geschätzt. Die drei Strukturmerkmale sind Mittelwerte für 2020–2023, darunter SGB-II-Bezug je 1.000 Einwohner und log Übernachtungen je Einwohner für Tourismus. Der Kreistyp ist für 2020 fest zugeordnet. Sensitivität (m1): RKI- statt GENESIS-Nenner ändert die log-IRR um höchstens 0,016, die Verteilung der Fälle ohne Alter um höchstens 0,0088. 29 fehlende Bevölkerungszellen (alle ohne Fälle) aus Nachbarjahren interpoliert.

### Folie 2 · Fallzahlen als Inzidenz modellieren und Überdispersion zulassen

Poisson 2,78–158,25, NB2 1,00–1,45; NB2-Standardfehler im Median 4,88-mal so groß (168 Kreistyp-Koeffizienten). $\beta_{0a}$ ist das Grundniveau in der Altersgruppe, wenn die Faktoren auf der jeweiligen Referenz liegen, die Strukturmerkmale ihre Mittelwerte haben und $\gamma_k=0$ gilt. Die NB2-Zusatzstreuung sinkt mit wachsendem $\theta_a$. Details: Backup „Modelldiagnostik“.

### Folie 3 · Jede Altersgruppe bekommt ihren eigenen Kreistyp-Effekt

48 % der 75 östlichen, aber nur 20 % der 325 westlichen Kreise sind dünn besiedelt. Hamburg, Bremen, Berlin (nur T1) und das Saarland (nur T2) tragen nichts zum Kreistyp-Kontrast bei. Bundesland und Kovariaten wirken je Altersgruppe, sonst würde z. B. eine landesweite Schulteststrategie in die Interaktion durchsickern. Das Lehrbeispiel wurde eigens gerechnet und steht nicht in den Projekttabellen. Kovariatenwahl: Backup.

$\exp(\beta_{1a,t})$ ist das adjustierte Inzidenzratenverhältnis (IRR) für Kreistyp $t$ gegenüber T1 in derselben Altersgruppe $a$ und Welle, bei gleichem Bundesland, gleichen Strukturmerkmalen und gleichem Wert des Kreis-Intercepts $\gamma_k$.

### Folie 4 · Ein Kreis-Intercept verbindet die Altersgruppen

Der gemeinsame Kreis-Intercept $\gamma_k$ entspricht `(1 | ags)` in R. Seine geschätzte Standardabweichung $\sigma_\gamma$ reicht von 0,08 in W5 bis 0,42 in W1. Der Vergleich eines gemeinsamen $\theta$ mit altersspezifischem $\theta_a$ ergibt LR-Statistiken von 621 bis 1.614. Die bedingte Pearson-Dispersion liegt für die Gruppe 40–59 in A1 zwischen 0,25 und 0,61. Die frühere Variante A1_Faktor verwendet eine altersspezifische Ladung für den Kreis-Effekt und ist im Archiv dokumentiert.

### Folie 5 · In W3–W6 hängt der Stadt–Land-Unterschied am deutlichsten vom Alter ab

Unter $H_0$ gilt $\boldsymbol{\beta}_ {1a}=\boldsymbol{\beta}_ 1$ für alle Altersgruppen. Der LR-Test vergleicht A1 (21 Kreistyp-Koeffizienten) mit einem Modell mit drei gemeinsamen Kreistyp-Koeffizienten. Das ergibt 18 Freiheitsgrade je Welle. W3–W6 zeigen die stabilste Evidenz, W2 und W8 sind spezifikationsabhängig.

| Welle | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| LR-Test, p | 0,62 | 0,0011 | 4,4·10⁻⁹ | 1,8·10⁻⁵ | 4,1·10⁻⁴ | 3,7·10⁻¹² | 0,049 | 0,0082 |
| Holm-p | 0,62 | 0,0044 | 3,1·10⁻⁸ | 1,1·10⁻⁴ | 0,0020 | 2,9·10⁻¹¹ | 0,097 | 0,025 |

Für T4 beträgt das IRR-Verhältnis 80+ ÷ 0–5 in W5 1,28 [1,16; 1,41]. Das ist ein explorativer Einzelkontrast mit unkorrigiertem 95-%-Intervall. [`main_alt_jung.csv`](../../modellauswahl/tables/main_alt_jung.csv)

### Folie 6 · Fazit: Der Kreistyp-Zusammenhang ist moderat und hängt von Alter und Welle ab

T2–T4 liegen in 48 von 56 Zellen auf derselben Seite der Großstadt. In 19 von 56 Zellen sind die Werte strikt geordnet (T1 < T2 < T3 < T4 oder umgekehrt). 56 von 168 Kreistyp-IRR haben ein unkorrigiertes 95-%-Intervall ohne 1. Die Ergebnisse beziehen sich auf Zusammenhänge der gemeldeten Inzidenz auf Kreisebene.

### Offene methodische Punkte (Rang 2, Diagnostik, Kovariaten)

- Rang 2 verbessert den AIC deutlich. Die Kreistyp-Koeffizienten bleiben weitgehend ähnlich (r = 0,998). Allerdings treten lokale Optima auf, insbesondere in W2.
- A1 ist derzeit ein Modellvorschlag und keine abschließend festgelegte Hauptanalyse.
- Bei 40–59 liegt die bedingte Pearson-Dispersion von A1 zwischen 0,25 und 0,61. In der früheren Variante A1_Faktor lag die Dispersion zwischen 0,31 und 0,56 und damit im jeweiligen Bootstrap-Referenzintervall dieser Variante. Dieselbe archivierte Diagnose zeigte zusätzliche Restkorrelationen benachbarter Altersgruppen.
- Die räumliche Modellalternative mit BYM2 wurde bereits untersucht. Die verbleibende räumliche Autokorrelation wird dadurch nicht durchgängig beseitigt.
- Die Ergebnisse in W2 und W8 sind teilweise spezifikationsabhängig und sollten entsprechend vorsichtig interpretiert werden.
- In A1_Faktor wurden sieben Kovariatensätze verglichen (B3). Mit K1–K3 liegt der Holm-korrigierte p-Wert des Wald-Tests in W2–W6 unter 0,05. Offen ist die inhaltliche Festlegung des Hauptsatzes für A1.
- Eine DAG-basierte Diskussion kann die Auswahl von Kovariaten unterstützen. Sie ersetzt keine begründeten kausalen Annahmen.
- A1 testet Altersunterschiede innerhalb einer Welle. Option D ist eine separate archivierte Analyse zur Veränderung über die Wellen (Typ × Alter × Welle, p ≈ 10⁻¹⁶).
- Die Entscheidung über die Hauptanalyse und die Sensitivitätsanalysen soll gemeinsam getroffen werden.

## Backup-Folien

### B1 · Kreistyp-Effekte je Altersgruppe und Welle, alle Kreistypen

**Wenn die Folie gezeigt wird:**

Für die Frage „Und die anderen Kreistypen?“. Je Welle ein Feld, je Altersgruppe die IRR gegenüber der Großstadt für T2 (städtisch), T3 (ländlich verdichtet) und T4 (dünn besiedelt), mit 95-%-Intervall (unkorrigiert). In der Überschrift jedes Feldes steht der Haupttest mit Holm-p.

In 48 von 56 Kombinationen aus Welle und Altersgruppe liegen T2–T4 auf derselben Seite der Großstadt. Eine strikt geordnete Abstufung T1 < T2 < T3 < T4 oder umgekehrt gibt es in 19 von 56 Kombinationen.

### B2 · A1 verbessert die Dispersionsmodellierung – offene Diagnosefragen bleiben

**Wenn die Folie gezeigt wird:**

Bei der Modellwahl haben wir zunächst Poisson und NB2 systematisch miteinander verglichen. Dazu wurden für alle 56 Kombinationen aus Wellen und Altersgruppen Modelle mit identischer Datenbasis und identischen Prädiktoren geschätzt. Die mediane Pearson-Dispersion beträgt bei Poisson 28,04 und bei NB2 1,10. Alle 56 Poisson-Modelle zeigen eine Pearson-Dispersion über 2.

Auch ein gemeinsamer Dispersionsparameter für alle Altersgruppen erwies sich als problematisch. Besonders bei den jüngsten und ältesten Altersgruppen war die Streuung im Vorgängermodell zu hoch.

Für 40–59 liegen die Werte in A1 zwischen 0,25 und 0,61. Die Gruppe prägt die Schätzung des Kreis-Intercepts $\gamma_k$, der in die bedingten Residuen eingeht. Die Farbskala beschreibt die beobachteten Werte.

In der früheren Variante A1_Faktor beträgt die Residualkorrelation der Gruppen 0–5 und 6–17 innerhalb derselben Kreise in W2 rund 0,71. Das 95-%-Simulationsreferenzintervall dieser Variante reicht ungefähr von −0,12 bis 0,09.

Moran's I misst die räumliche Restautokorrelation zwischen benachbarten Kreisen. Die verbleibende Abhängigkeit ist bei der Interpretation des Haupttests zu berücksichtigen.

**Details:**

- Die Pearson-Dispersion liegt bei Poisson zwischen 2,78 und 158,25 mit Median 28,04. Bei NB2 liegt sie gerundet zwischen 1,00 und 1,45 mit Median 1,10.
- Die Pearson-Dispersion liegt in 56 von 56 Poisson-Modellen und in 0 von 56 NB2-Modellen über 2. Die Schwelle 2 dient der rein deskriptiven Zusammenfassung.
- Der Vergleich variiert die Verteilungsfamilie innerhalb der getrennten GLMs mit identischer m1-Spezifikation, identischer Designmatrix und identischem Offset. Alle 112 Modelle sind konvergiert und haben je 378 Residualfreiheitsgrade.
- Für die 168 Kreistyp-Koeffizienten sind die NB2-Standardfehler im Median 4,88-mal so groß wie die modellbasierten Poisson-Standardfehler.
- Wegen der nicht ganzzahligen Fallzahlen ist der AIC-Vergleich über die Gamma-Fortsetzung auf eine deskriptive Gegenüberstellung begrenzt.
- Bei 0–5 in W5 gehören 3,41 zum Vorgängermodell mit gemeinsamem $\theta$ und MRF. Der Wert für A1 mit $\theta_a$ und gemeinsamem Kreis-Intercept ist 1,00.
- Die A1-Heatmap zeigt den Mittelwert der quadrierten bedingten Pearson-Residuen je Altersgruppe und Welle ohne Freiheitsgradkorrektur. Ihre Farbskala um 1 ist deskriptiv.
- Bei gleicher Zufallseffektstruktur ergeben sich für den Vergleich von gemeinsamem und altersspezifischem $\theta$ LR-Werte von 621 bis 1.614. In W4–W6 wurde $\theta$ für 40–59 an der numerischen Obergrenze $10^4$ festgehalten. Wegen dieser Randregel gilt die übliche Chi-Quadrat-Approximation für den Dispersionstest in diesen Wellen nur eingeschränkt.
- Die Bootstrap-Referenzintervalle des archivierten Diagnostikberichts beruhen auf 500 simulierten Datensätzen je Welle mit erneuter Anpassung von A1_Faktor.
- Das Muster der Residualkorrelationen benachbarter Altersgruppen zeigt, dass der gemeinsame Kreis-Intercept $\gamma_k$ die Abhängigkeit innerhalb eines Kreises nicht vollständig abbildet. Flexiblere Kreis-Strukturen liegen im Archiv. Eine eigene Ladung je Altersgruppe ändert weder die Kreistyp-Effekte (r = 0,999) noch die Testentscheidungen. Mit zwei Faktoren bleiben W3–W6 signifikant, W2 nicht, und die Korrelationen werden nur teilweise reproduziert. Deshalb berichten wir W2 und W8 vorsichtig.
- Bei der Residualkorrelation werden die bedingten Pearson-Residuen zweier Altersgruppen je Kreis gepaart. Moran's I bezieht sich auf die über Altersgruppen gemittelten Residuen benachbarter Kreise. Die räumliche Restautokorrelation ist positiv und in W2–W8 auf dem nominalen 5-%-Niveau signifikant. Auch in der BYM2-Variante bleibt sie in mehreren Wellen bestehen.
- Die verbleibende Abhängigkeit innerhalb eines Kreises kann die Unsicherheit der Altersvergleiche beeinflussen. Siehe Abschnitt 14 des Gesamtberichts.

### B3 · Die Kovariatenwahl verschiebt das Niveau der Kreistyp-Effekte, kaum das Altersmuster

**Wenn die Folie gezeigt wird:**

Der vorläufige Satz K1 enthält SGB-II-Bezug, den Anteil 65+ und den Logarithmus der Übernachtungen je Einwohner, jeweils standardisiert. Die Folie zeigt die archivierte Sensitivitätsanalyse mit sieben Kovariatensätzen in A1_Faktor.

Mit den Sätzen K1 bis K3 berücksichtigen wir soziale Lage und Altersstruktur als Einzelmerkmale oder Hauptkomponenten. In A1_Faktor ist der Wald-Test in W2 bis W6 mit diesen Sätzen signifikant. Das Altersmuster bleibt ähnlich.

Was sich verschiebt, ist das Niveau, also wie stark sich Stadt und Land insgesamt unterscheiden. Dieses Niveau berichten wir deshalb immer zusammen mit dem Kovariatensatz.

Starke Änderungen gibt es erst mit sechs Hauptkomponenten oder allen 26 Merkmalen. Darunter sind mögliche Mediatoren wie Pendler, deren Adjustierung einen Teil des gesuchten Effekts entfernen kann. Welche Merkmale Confounder sind, wollen wir über einen DAG festlegen.

**Details:**

- **Sätze:** K0 ohne Strukturmerkmale; K1 bisher (SGB-II je 1.000 Einwohner, Anteil 65+, log Übernachtungen je Einwohner); K2 SGB-II und Anteil 65+; K3 die ersten beiden Hauptkomponenten der 26 Strukturmerkmale (PC1 soziale Lage, 27 % der Varianz; PC2 Altersstruktur, 19 %); K4 sechs Hauptkomponenten (Kaiser-Kriterium, etwa 75 % der Varianz); K5 alle 26 Merkmale. Alle z-standardisiert, Mittelwerte 2020–2023, je Altersgruppe ein eigener Koeffizient.
- Die 56 Anpassungen (sieben Sätze × acht Wellen) verwenden die Zufallseffektstruktur von A1_Faktor. K1 reproduziert den archivierten Referenzfit dieser Variante.
- **r log-IRR:** Korrelation der 168 Kreistyp-Koeffizienten mit K1. **Altersmuster:** je Welle und Kreistyp die Abweichung jeder Altersgruppe vom ungewichteten Mittel über die sieben Altersgruppen; das Mittel selbst ist das Niveau. In K2 und K3 gehen 91 % bzw. 81 % der quadrierten Änderung auf das Niveau zurück.
- **Haupttest (Holm über 8 Wellen je Satz):** W3 und W6 in allen sieben Sätzen signifikant, W2, W4 und W5 in allen außer K5, W1 in keinem. W7 nur mit K0 und K3, W8 mit K0–K3 (0,014–0,040), nicht mit K4 (0,97) und K5 (1,0). Der Haupttest prüft nur Unterschiede zwischen den Altersgruppen und hängt daher nicht vom Niveau ab.
- **Niveau, Beispiel T4 (dünn besiedelt ÷ Großstadt, geometrisches Mittel über die Altersgruppen):** W1 0,78 mit K1, 0,90 mit K3; W3 1,13 mit K1, 0,93 mit K5.
- **95-%-Intervall ohne 1 (unkorrigiert):** K0 63, K1 54, K2 62, K3 41, K4 33, K5 22 von 168 Koeffizienten. Mit K5 sind die Standardfehler im Median 11 % größer (Kollinearität). Die Auswahl erfolgt unabhängig von der Anzahl signifikanter Koeffizienten.
- Mit allen 26 Merkmalen liegt die Korrelation der Kreistyp-Koeffizienten mit K1 bei 0,63 in A1_Faktor und 0,68 in m1. Mit sechs Hauptkomponenten beträgt sie jeweils 0,89.
- **Tourismus:** Ohne Tourismus (K2) korrelieren die Koeffizienten mit 0,99. Für 25 Kreise fehlt der Wert 2020; mit ergänztem Wert ändern sich die Koeffizienten um höchstens 0,0007 und die Holm-p-Werte um höchstens 0,0009.
- K5 enthält faktisch 25 Merkmale, weil der Pendlersaldo genau Einpendler minus Auspendler ist.
- PC1 lädt auch auf Auspendler (−0,33), also auf ein Mobilitätsmerkmal. K3 ist deshalb nicht rein ein Confounder-Satz.
- AIC-Summe gegenüber K1 (deskriptiv): K3 −83 mit weniger Parametern, K4 −544, K5 −1.087. Mehr Merkmale verbessern die Anpassung, ändern aber die Größe, die wir schätzen wollen.
- Aus m1 (10-fache Kreuzvalidierung über Kreise): Sechs Hauptkomponenten bzw. alle 26 Merkmale verbessern die mittlere Test-Log-Likelihood je Kreis nur um 0,005 bzw. 0,007.
- SGB-II und Arbeitslosenquote korrelieren mit Spearman-$\rho = 0{,}94$, Anteil 65+ und Anteil 18–39 mit $\rho = -0{,}83$; deshalb je ein Vertreter in K1.
- Eine DAG-basierte Diskussion kann mögliche Confounder und Mediatoren unterscheiden und das Risiko einer Überadjustierung sichtbar machen. Kausale Identifikation würde zusätzliche begründete Annahmen erfordern.
- Wird ein anderer Satz als K1 Hauptsatz, wären Option D, BYM2, Rang 2 und das Wochenmodell mit AR(1) neu zu rechnen; als Sensitivitätsanalyse nicht.
- Quelle: `reports/modellauswahl/archiv/A1_Kovariatensaetze.md`, Tabellen `results/modellauswahl/archiv/tables/a1kov_*.csv`.
