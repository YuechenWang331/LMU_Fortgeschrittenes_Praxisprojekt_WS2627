# Rückfragen · Modellteil A1

Vorbereitung auf Fragen nach dem Vortrag. Oben die wahrscheinlichsten Fragen mit Kurzantwort und der Folie, die man zeigen kann; darunter alle Hintergrundzahlen nach Folien und die drei Backup-Folien (B1–B3 in `Modellierung.html` nach der Folie „Backup“).

## Wahrscheinliche Fragen

| Frage | Kurzantwort | Zeigen |
|---|---|---|
| Warum negativ-binomial und nicht Poisson? | Pearson-Dispersion bei Poisson im Median 28,04, in allen 56 Modellen über 2; bei NB2 1,10. Mit Poisson wären die Standardfehler etwa 5-mal zu klein. | Folie 2, B2 |
| Und die Kreistypen T2 und T3? | Meist dieselbe Richtung wie T4 (47 von 56 Zellen auf derselben Seite der Großstadt), strikt geordnet aber nur 17 von 56: kein durchgängiger Gradient. | B1 |
| Welche Altersgruppen unterscheiden sich genau? | Der Haupttest sagt das nicht. Einzelkontrast 80+ ÷ 0–5 (T4): W2 1,36, W5 1,28, W6 1,40, in 6 von 8 Wellen Intervall ohne 1; nachträglich gewählt und unkorrigiert. | Folie 5 |
| Ist der Haupttest verlässlich? | Offen: Benachbarte Altersgruppen im selben Kreis sind stärker korreliert als unter A1 (W2, 0–5 mit 6–17: 0,71 bei einer Referenz von −0,12 bis 0,09). Ob das den Wald-Test verzerrt, ist noch zu prüfen; Kandidat Rang 2. | B2 |
| Ist W8 signifikant? | Spezifikationsabhängig: Holm-p 0,040 in A1, 0,13 mit räumlichem Effekt (BYM2), 0,024 mit zwei Kreis-Faktoren. | Folie 5 |
| Warum gerade diese drei Kovariaten? | Vorläufig. Mehr Kovariaten verbessern die Vorhersage kaum, verändern aber die Kreistyp-Effekte (r = 0,68 mit allen 26 Merkmalen). Die Auswahl soll inhaltlich begründet werden (DAG). | B3 |
| Räumliche Abhängigkeit? | Moran's I der Kreis-Residuen 0,08–0,24, in W2–W8 nominal signifikant. BYM2 als Sensitivitätsanalyse; die Restautokorrelation bleibt in mehreren Wellen. | B2 |
| Warum ist die Dispersion bei 40–59 so niedrig? | Bedingte Residuen: 40–59 liefert viel Information über den Kreis-Faktor und wird von ihm „miterklärt“. Alle acht Werte (0,31–0,56) liegen im Bootstrap-Referenzintervall von A1. | B2 |
| Ändert sich das Altersmuster formal über die Wellen? | Ja. Option D, ein Modell über alle acht Wellen, bestätigt die Dreifach-Interaktion Typ × Alter × Welle (p ≈ 10⁻¹⁶). | Folie 5 |
| Warum Wellen statt Wochen? | Mit Wochen haben 20,8 % der Zellen weniger als 5 Fälle, mit Wellen 2,2 %. Auf Wellenebene ähnliche IRR, aber die Dynamik innerhalb einer Welle geht verloren. | – |
| Ist das kausal? | Nein. Beschreibende Zusammenhänge zwischen Kreistyp und gemeldeten Fällen; die Meldungen hängen auch vom Testen ab. | – |

## Hintergrund zu den Vortragsfolien

### Folie 1 · Modell A1 erklärt die Fälle je Kreis und Altersgruppe – ein Modell je Welle

Fälle ohne Altersangabe (0,085 %) wurden innerhalb von Kreis und Woche proportional verteilt, deshalb sind die Fallzahlen nicht ganzzahlig. Alle Effekte außer dem Offset sind altersspezifisch. SGB-II: Empfänger je 1.000 Einwohner; Tourismus: log(Übernachtungen je Einwohner); Mittelwerte 2020–2023. Der Kreistyp ist für 2020 fest zugeordnet. Sensitivität (m1): RKI- statt GENESIS-Nenner ändert die log-IRR um höchstens 0,016, die Verteilung der Fälle ohne Alter um höchstens 0,0088. 29 fehlende Bevölkerungszellen (alle ohne Fälle) aus Nachbarjahren interpoliert.

### Folie 2 · Fallzahlen als Inzidenz modellieren und Überdispersion zulassen

Poisson 2,78–158,25, NB2 1,00–1,45; NB2-Standardfehler im Median 4,88-mal so groß (168 Kreistyp-Koeffizienten). α_a ist das Grundniveau je Altersgruppe. NB2: θ groß ≈ Poisson, θ klein = starke Zusatzstreuung. Details: Backup „Modelldiagnostik“.

### Folie 3 · Jede Altersgruppe bekommt ihren eigenen Kreistyp-Effekt

48 % der 75 östlichen, aber nur 20 % der 325 westlichen Kreise sind dünn besiedelt. Hamburg, Bremen, Berlin (nur T1) und das Saarland (nur T2) tragen nichts zum Kreistyp-Kontrast bei. Bundesland und Kovariaten wirken je Altersgruppe, sonst würde z. B. eine landesweite Schulteststrategie in die Interaktion durchsickern. Das Lehrbeispiel wurde eigens gerechnet und steht nicht in den Projekttabellen. Kovariatenwahl: Backup.

$\exp(\beta_{a,t})$ ist das adjustierte Inzidenzverhältnis von Kreistyp $t$ gegenüber T1 in derselben Altersgruppe und Welle, bei gleichem Bundesland, gleichen Kovariaten und gleichem Kreis-Faktor.

### Folie 4 · Kreis-Faktor und eigene Dispersion machen die Unsicherheit verlässlich

Reduzierter Rang 1: rr(0 + grp | ags, d = 1). Ein unabhängiger Kreis-Effekt je Altersgruppe ist nicht identifizierbar (eine Zeile je Kreis × Altersgruppe). Gegenüber (1 | Kreis) besseres AIC (W2 −27, W5 −167), Kreistyp-Koeffizienten ändern sich um höchstens 0,002. Ladungen im Bild aus W5; W1: 0,34–0,63. LR-Test θ_a gegen gemeinsames θ: 403–1.584. 40–59 liegt bei 0,31–0,56, aber in allen acht Wellen im Bootstrap-Referenzbereich von A1 (Backup „Modelldiagnostik“). Rang 2: Diskussion.

### Folie 5 · In den Wellen 2 bis 6 hängt der Stadt–Land-Unterschied deutlich vom Alter ab

Rohe p-Werte: W1 0,72 · W2 0,0020 · W3 3,5·10⁻⁸ · W4 7,1·10⁻⁶ · W5 4,1·10⁻⁴ · W6 4,6·10⁻¹² · W7 0,053 · W8 0,013; Bonferroni: nur W2–W6. W3–W6 sind in allen geprüften Varianten signifikant; W2 ist mit zwei Kreis-Faktoren nicht signifikant (0,12). Der Test sagt nicht, welche Altersgruppen sich unterscheiden: Verhältnis 80+ ÷ 0–5 für T4 (einzelner, nachträglich gewählter Kontrast): W2 1,36, W5 1,28, W6 1,40, in 6 von 8 Wellen mit Intervall ohne 1. T2 und T3 zeigen meist dieselbe Richtung (Backup, Abbildung aller Kreistypen). Option D (alle Wellen in einem Modell) bestätigt Typ × Alter × Welle (p ≈ 10⁻¹⁶). W1: wenige Fälle, große Unsicherheit.

Aufbau des Haupttests: Für jeden der drei Kreistypen werden die sechs Altersgruppen ab 6 Jahren mit 0–5 verglichen, 3 × 6 = 18 Kontraste und 18 Freiheitsgrade je Welle; zusätzlich je Kreistyp ein Test mit 6 Freiheitsgraden. Verhältnis 80+ ÷ 0–5 für T4 mit 95-%-Intervall: W1 1,08 [0,67; 1,76], W2 1,36 [1,12; 1,64], W3 1,30 [1,08; 1,56], W4 1,13 [0,98; 1,30], W5 1,28 [1,16; 1,41], W6 1,40 [1,24; 1,57], W7 1,22 [1,08; 1,39], W8 1,20 [1,02; 1,40] (rank2_alt_jung.csv, Zeilen A1).

### Folie 6 · Fazit: Der Kreistyp-Zusammenhang ist moderat und hängt von Alter und Welle ab

T2–T4 liegen in 47 von 56 Zellen auf derselben Seite der Großstadt, strikt geordnet (T1 < T2 < T3 < T4 oder umgekehrt) aber nur in 17 von 56. 54 von 168 Kreistyp-Koeffizienten haben ein 95-%-Intervall ohne 1 (unkorrigiert). Deutungen (Kita/Schule, Testen in Pflegeheimen, Kontaktmuster) sind mit diesen Daten nicht prüfbar.

### Offene methodische Punkte (Rang 2, Diagnostik, Kovariaten)

- Rang 2 verbessert den AIC deutlich. Die Kreistyp-Koeffizienten bleiben weitgehend ähnlich (r = 0,998). Allerdings treten lokale Optima auf, insbesondere in W2.
- A1 ist derzeit ein Modellvorschlag und keine abschließend festgelegte Hauptanalyse.
- Die niedrige bedingte Pearson-Dispersion bei 40–59 (0,31–0,56) liegt in allen acht Wellen im 95-%-Bootstrap-Referenzintervall von A1. Offen ist dagegen die Restkorrelation benachbarter Altersgruppen im selben Kreis: 126 von 168 Paaren × Wellen liegen außerhalb der A1-Referenz, z. B. W2, 0–5 mit 6–17: 0,71 bei einer Referenz von etwa −0,12 bis 0,09. Das Muster ist mit einem zweiten Kreis-Faktor (Rang 2) vereinbar.
- Die räumliche Modellalternative mit BYM2 wurde bereits untersucht. Die verbleibende räumliche Autokorrelation wird dadurch nicht durchgängig beseitigt.
- Die Ergebnisse in W2 und W8 sind teilweise spezifikationsabhängig und sollten entsprechend vorsichtig interpretiert werden.
- Die bisherigen Kovariatenvergleiche beruhen auf m1. Eine Sensitivitätsanalyse mit inhaltlich begründeten Kovariatensätzen direkt in A1 ist noch offen.
- Eine DAG-basierte Diskussion kann die Auswahl von Kovariaten unterstützen. Sie ersetzt keine begründeten kausalen Annahmen.
- Zeitliche Modellierung ist kein offener Punkt mehr: Option D (ein Modell über alle Wellen) bestätigt formal, dass sich das Altersmuster über die Wellen verändert (Typ × Alter × Welle, p ≈ 10⁻¹⁶). A1 beantwortet die Frage nach Altersunterschieden innerhalb einer Welle, Option D die nach der Veränderung über die Wellen.
- Die Entscheidung über die Hauptanalyse und die Sensitivitätsanalysen soll gemeinsam getroffen werden.

## Backup-Folien

### B1 · Kreistyp-Effekte je Altersgruppe und Welle, alle Kreistypen

**Wenn die Folie gezeigt wird:**

Für die Frage „Und die anderen Kreistypen?“. Je Welle ein Feld, je Altersgruppe die IRR gegenüber der Großstadt für T2 (städtisch), T3 (ländlich verdichtet) und T4 (dünn besiedelt), mit 95-%-Intervall (unkorrigiert). In der Überschrift jedes Feldes steht der Haupttest mit Holm-p.

T2 und T3 zeigen meist dieselbe Richtung wie T4: In 47 von 56 Zellen (Welle × Altersgruppe) liegen T2–T4 auf derselben Seite der Großstadt. Eine strikt geordnete Abstufung T1 < T2 < T3 < T4 oder umgekehrt gibt es nur in 17 von 56 Zellen, deshalb sprechen wir nicht von einem Stadt–Land-Gradienten.

### B2 · A1 verbessert die Dispersionsmodellierung – offene Diagnosefragen bleiben

**Wenn die Folie gezeigt wird:**

Bei der Modellwahl haben wir zunächst Poisson und NB2 systematisch miteinander verglichen. Dazu wurden für alle 56 Kombinationen aus Wellen und Altersgruppen Modelle mit identischer Datenbasis und identischen Prädiktoren geschätzt. Die mediane Pearson-Dispersion beträgt bei Poisson 28,04 und bei NB2 1,10. Alle 56 Poisson-Modelle zeigen eine Pearson-Dispersion über 2.

Auch ein gemeinsamer Dispersionsparameter für alle Altersgruppen erwies sich als problematisch. Besonders bei den jüngsten und ältesten Altersgruppen war die Streuung im Vorgängermodell zu hoch.

Für 40–59 liegen die Werte von 0,31 bis 0,56 in allen acht wellenspezifischen 95-%-Bootstrap-Referenzintervallen von A1. Die Farben um 1 beschreiben die beobachteten Werte. Für die Beurteilung der Dispersion verwenden wir die A1-Referenzintervalle.

In W2 beträgt die Korrelation der gepaarten Residuen von 0–5 und 6–17 innerhalb derselben Kreise 0,71. Das 95-%-Simulationsreferenzintervall von A1 reicht ungefähr von minus 0,12 bis 0,09.

Moran's I misst die räumliche Restautokorrelation zwischen benachbarten Kreisen. Ob die Residualkorrelation zwischen Altersgruppen im selben Kreis den Wald-Test Kreistyp × Alter beeinflusst, bleibt zu prüfen.

**Details:**

- Die Pearson-Dispersion liegt bei Poisson zwischen 2,78 und 158,25 mit Median 28,04. Bei NB2 liegt sie gerundet zwischen 1,00 und 1,45 mit Median 1,10.
- Die Pearson-Dispersion liegt in 56 von 56 Poisson-Modellen und in 0 von 56 NB2-Modellen über 2. Die Schwelle 2 dient der rein deskriptiven Zusammenfassung.
- Der Vergleich variiert die Verteilungsfamilie innerhalb der getrennten GLMs mit identischer m1-Spezifikation, identischer Designmatrix und identischem Offset. Alle 112 Modelle sind konvergiert und haben je 378 Residualfreiheitsgrade.
- Für die 168 Kreistyp-Koeffizienten sind die NB2-Standardfehler im Median 4,88-mal so groß wie die modellbasierten Poisson-Standardfehler.
- Wegen der nicht ganzzahligen Fallzahlen ist der AIC-Vergleich über die Gamma-Fortsetzung auf eine deskriptive Gegenüberstellung begrenzt.
- Bei den 0- bis 5-Jährigen in W5 gehören 3,41 zum Vorgängermodell mit gemeinsamem $\theta$ und MRF und 0,99 zu A1. Mit A1 ändert sich auch die Zufallseffektstruktur.
- Die A1-Heatmap zeigt den Mittelwert der quadrierten bedingten Pearson-Residuen je Altersgruppe und Welle ohne Freiheitsgradkorrektur. Ihre Farbskala um 1 ist deskriptiv. Maßgeblich für die Dispersionsdiagnose sind die jeweiligen 95-%-Bootstrap-Referenzintervalle von A1.
- Bei gleicher Zufallseffektstruktur ergeben sich für den Vergleich von gemeinsamem und altersspezifischem $\theta$ LR-Werte von 403 bis 1.584. In W4–W6 wurde $\theta$ für 40–59 an der numerischen Obergrenze $10^4$ festgehalten. Wegen dieser Randregel gilt die übliche Chi-Quadrat-Approximation in diesen Wellen nur eingeschränkt.
- Die Referenzintervalle beruhen auf 500 simulierten Datensätzen je Welle mit erneuter Anpassung von A1. Die Altersgruppe 40–59 liefert viel Information über den Kreis-Faktor. Ihre bedingten Residuen fallen dadurch unter A1 erwartbar klein aus.
- Das Muster der altersgruppenübergreifenden Residualkorrelationen ist mit der Hypothese eines zweiten Kreis-Faktors vereinbar. Ob Rang 2 die Korrelationen besser reproduziert, muss anhand einer eigenen Simulationsreferenz mit Neuanpassung unter Rang 2 geprüft werden.
- Bei der Residualkorrelation werden die bedingten Pearson-Residuen zweier Altersgruppen je Kreis gepaart. Moran's I bezieht sich auf die über Altersgruppen gemittelten Residuen benachbarter Kreise. Die räumliche Restautokorrelation ist positiv und in W2–W8 auf dem nominalen 5-%-Niveau signifikant. Auch in der BYM2-Variante bleibt sie in mehreren Wellen bestehen.
- Die GEE-Standardfehler liegen für die fünf Altersgruppen von 6 bis 79 Jahren etwa 9–13 % über denen aus A1. Für 0–5 und 80+ sind sie ungefähr gleich.
- Offen bleibt, ob und in welchem Ausmaß die Abhängigkeit zwischen Altersgruppen desselben Kreises die Standardfehler und die Kalibrierung des Wald-Tests Kreistyp × Alter beeinflusst.

### B3 · Die Kovariatenwahl beeinflusst die geschätzten Kreistyp-Effekte

**Wenn die Folie gezeigt wird:**

Derzeit verwenden wir drei standardisierte Strukturmerkmale für die soziale Lage, die Altersstruktur und die Tourismusintensität.

Um diese vorläufige Auswahl zu beurteilen, haben wir im Ausgangsmodell m1 vier verschiedene Kovariatensätze verglichen.

Die Kreuzvalidierung zeigt, dass sechs Hauptkomponenten oder alle 26 Strukturmerkmale die mittlere Vorhersagegüte gegenüber der bisherigen Auswahl nur geringfügig verbessern.

Gleichzeitig verändern sich die geschätzten Kreistyp-Effekte. Bei Verwendung aller 26 Merkmale beträgt die Korrelation mit den bisherigen Koeffizienten nur 0,68.

Für unsere Frage nach den Zusammenhängen sollten wir die Kovariaten inhaltlich begründen und anschließend die Robustheit der Ergebnisse in A1 untersuchen.

**Details:**

- Alle vier Sätze enthalten Kreistyp, Bundesland und den Bevölkerungs-Offset. S0 ist das Grundmodell aus diesen Termen. S2 enthält sechs Hauptkomponenten aus 26 Strukturmerkmalen. Die Vergleiche beziehen sich auf m1.
- SGB-II und Arbeitslosenquote korrelieren mit Spearman-$\rho = 0{,}94$.
- Anteil 65+ und Anteil 18–39 korrelieren mit Spearman-$\rho = -0{,}83$.
- Die sechs Hauptkomponenten wurden nach dem Kaiser-Kriterium ausgewählt und erklären ungefähr 75 Prozent der Varianz der Strukturmerkmale.
- Die CV-Folds wurden innerhalb der Bundesländer auf Kreise verteilt und für alle Modelle gleich gehalten. Hamburg und Berlin bleiben im Training.
- PCA, Imputation und Standardisierung erfolgten vor der Fold-Aufteilung. Der CV-Vergleich ist daher explorativ. Eine unabhängige Validierung der gesamten Vorverarbeitung würde diese Schritte jeweils allein auf den Trainingskreisen bestimmen.
- S2 verbessert die Test-Log-Likelihood gegenüber S1 in 29 von 56 Zellen, S3 in 30 von 56 Zellen. Die kleinen CV-Unterschiede sind deskriptiv. Statistische Gleichwertigkeit würde einen eigenen Nachweis erfordern.
- Die mittlere absolute Änderung der log-IRR gegenüber S1 beträgt bei S0 0,094, bei S2 0,045 und bei S3 0,075. Die Korrelation bezieht sich auf die geschätzten log-IRR der 168 Kreistyp-Koeffizienten. Auch bei hoher Korrelation können einzelne Effektschätzungen voneinander abweichen.
- Die Summe der zellweisen AIC-Werte ist für S3 am kleinsten. Die beobachtete Verbesserung der CV-Test-Log-Likelihood bleibt gering. Die Auswahl erfolgt unabhängig von der Anzahl signifikanter Koeffizienten.
- Eine DAG-basierte Diskussion kann mögliche Confounder und Mediatoren unterscheiden und das Risiko einer Überadjustierung sichtbar machen. Dabei werden inhaltliche Hypothesen festgehalten. Kausale Identifikation würde zusätzliche begründete Annahmen erfordern.
- Als nächster Schritt sollten zwei bis drei inhaltlich begründete Kovariatensätze direkt in A1 verglichen werden.
