# Modellauswahl: Gesamtbericht (Modell A1)

Stand 02.12.2026. Kurzer Gesamtbericht des Teilprojekts Modellauswahl; er ersetzt die frühere Langfassung ([`archiv/Modellauswahl_Gesamtbericht_langfassung_2026-12-02.md`](archiv/Modellauswahl_Gesamtbericht_langfassung_2026-12-02.md)). Alle Zahlen stammen aus der Langfassung und den Tabellen in `results/modellauswahl/tables/`; neu gerechnet wurde nur die Sensitivität 3 in Abschnitt 6 (Skripte 32 und 33). Es kommen nur Methoden aus den Kursen vor (Lineare Modelle, Konzepte der statistischen Modellierung, Inferenz). Weitergehende Analysen liegen im [Archiv](../../Scripts/modellauswahl/archiv/README.md). **A1 ist ein Vorschlag**, das Modell ist in der Gruppe noch nicht entschieden.

## 0. Frage und Analyseeinheit

- **Frage:** Hängt der Urbanisierungsgrad (BBSR-Kreistyp) bei gleichem Bundesland und gleichen Strukturmerkmalen mit der gemeldeten COVID-19-Inzidenz zusammen, und ist dieser Zusammenhang in allen Altersgruppen gleich?
- **Einheit:** 400 Kreise × 7 Altersgruppen × 8 Wellen (W1–W8, März 2020 bis März 2023); je Welle 2.800 Zeilen.
- **Zielgröße:** gemeldete Fälle je Kreis × Altersgruppe × Welle, Offset log(Bevölkerung).

## 1. Datenaufbereitung (Skripte 01–08)

| Thema | Entscheidung | Wirkung auf die Ergebnisse |
|----|----|----|
| Kreise | Verknüpfung nur über den 5-stelligen AGS (44 Kreisnamen kommen doppelt vor); 12 Berliner Bezirke zu Kreis 11000, Eisenach im Wartburgkreis: **400 Kreise** | – |
| COVID-Daten | 209 Wochen (2020–2023), 400 Kreise × 81 Altersjahre; keine negativen Fallzahlen; Abgleich mit der RKI-Inzidenz | – |
| Fälle ohne Altersangabe | 33.042 Fälle (0,085 %), je Kreis-Woche proportional zur Altersverteilung verteilt; einzelne Kreise bis 16 % | log-IRR ändern sich um höchstens 0,009 |
| Bevölkerung | **RKI-Nenner** (ab 2022 rund 1,5 % höher als GENESIS) | log-IRR ändern sich um höchstens 0,016 |
| Strukturmerkmale | Kreistyp (BBSR, 4 Stufen $k_0$–$k_3$, Referenz Großstadt $k_0$); SGB-II je 1.000, Anteil 65+, log(Übernachtungen je Einwohner), Mittel 2020–2023, z-standardisiert | Tourismus 2020 fehlt für 25 Kreise; Ergänzung ändert die Koeffizienten um höchstens 0,0007 |
| Altersgruppen | 7 Gruppen: 0–5, 6–17, 18–39, 40–59, 60–69, 70–79, 80+ | grob statt fein: r = 0,996 |
| Wellen | W1–W8 nach RKI (Epidemiologisches Bulletin 38/2022), Ende W6 sowie W7 und W8 an den Minima der bundesweiten Inzidenz; 132 von 209 Wochen, **98 % der Fälle**; Fälle je Welle summiert, Bevölkerung = Mittel der Welle | Wechsel von einer rein datengetriebenen Einteilung zu den RKI-Grenzen: Rangkorrelationen mit den Strukturmerkmalen ändern sich im Median um 0,004 |

![Bundesweite Wocheninzidenz mit Wellen W1–W8](../../results/modellauswahl/figures/fig08_rki_phasen.png)

## 2. Deskriptive Analyse

![Kumulative Inzidenz nach Kreistyp relativ zum Bundeswert](../../results/modellauswahl/figures/fig06_verhaeltnis_kreistyp_welle_alter.png)

- Das **Altersprofil** ändert sich von Welle zu Welle stark (W1/W2: 80+ am höchsten; W3–W5: 6–17 deutlich darüber; W6/W7: 18–59 am höchsten). Deshalb darf die Altersgruppe mit allen anderen Termen wechselwirken.
- **Stadt–Land (roh):** Das Muster ist weder über die Wellen noch über die Altersgruppen stabil (W1: ländliche Kreise unter dem Bundeswert, W4: ländliche Kreise bei Erwachsenen 17–30 % darüber). Genau danach fragt die Fragestellung.
- **Bundesland:** Ost/West und Kreistyp hängen zusammen (48 % der östlichen, 20 % der westlichen Kreise sind dünn besiedelt), und die Inzidenz unterscheidet sich zwischen Ost und West je Welle stark (mit wechselndem Vorzeichen). Deshalb wird für das **Bundesland** (16 Stufen) adjustiert.

## 3. Modellaufbau (Schritt für Schritt)

Jede Zeile der Daten ist ein Kreis $i$ in einer Altersgruppe $a$ (eine Welle). Der Kreistyp $k$ (BBSR, 4 Stufen) hat die Stufen $k_0$ (Großstadt, Referenz), $k_1$ (städtischer Kreis), $k_2$ (ländlicher Kreis mit Verdichtungsansätzen) und $k_3$ (dünn besiedelter ländlicher Kreis); in den Tabellen und Skripten heißen sie T1–T4. Die Zahlen zu den Schritten ①–③ (192, 1,18 → 1,15 → 1,08) stammen aus einem Lehrbeispiel (nur W5, nur 18–39, einfache Modelle ohne Zufallseffekt).

| Schritt | Modellbaustein | Begründung (Zahlen) | Kurs |
|----|----|----|----|
| ① | Poisson-GLM mit Offset log(Bevölkerung); exp(β) = Inzidenzverhältnis (IRR) | Zähldaten, unterschiedlich große Kreise | Konzepte der stat. Modellierung |
| ② | **Negativ-binomial (NB2):** Var = μ + μ²/θ | Pearson-Dispersion Poisson: Median 28 (Lehrbeispiel 192), NB2: 1,10; SE im Median 4,9-mal größer als bei Poisson | Konzepte der stat. Modellierung |
| ③ | Kreistyp (3 Dummys, Referenz Großstadt), Bundesland, 3 Kovariaten | Effekt von Interesse plus Adjustierung; im Lehrbeispiel IRR $k_3$: 1,18 → 1,15 (+ Bundesland) → 1,08 (+ Kovariaten) | Lineare Modelle, Konzepte der stat. Modellierung |
| ④ | alles mit der Altersgruppe wechselwirkend | Altersprofil ändert sich stark; 154 feste Koeffizienten je Welle | Lineare Modelle (Interaktion) |
| ⑤ | **Zufälliger Achsenabschnitt je Kreis** $\gamma_i\sim N(0,\sigma^2)$ | die 7 Altersgruppen eines Kreises sind nicht unabhängig; erst dadurch lässt sich der Unterschied zwischen den Altersgruppen testen | Lineare Modelle (Kap. 9), Konzepte der stat. Modellierung (GLMM) |
| ⑥ | **eigenes θ je Altersgruppe** (`dispformula = ~ 0 + grp`) | mit einem θ: Pearson-Dispersion 0–5 bis 3,41, 80+ bis 2,59, 40–59 bis 0,26 → Intervalle bei 0–5 und 80+ zu schmal | NB-Verteilung, eigene Varianz je Gruppe |

$$
Y_{ia}\mid\gamma_i\sim\mathrm{NB2}(\mu_{ia},\theta_a),\qquad
\log\mu_{ia}=\log(\text{Bev}_{ia})+\beta_{0a}+\boldsymbol\beta_{1a}^{\top}\mathbf{Kreistyp}_i+\boldsymbol\beta_{2a}^{\top}\mathbf{Bundesland}_i+\boldsymbol\beta_{3a}^{\top}\mathbf{Strukturmerkmale}_i+\gamma_i
$$

``` r
glmmTMB(cases ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + (1 | ags) + offset(log(pop_rki)),
        dispformula = ~ 0 + grp, family = nbinom2, data = d)
```

**Notation:** $i$ = Kreis (400), $a$ = Altersgruppe (7), $k$ = Kreistyp ($k_0$ = Großstadt als Referenz). $\boldsymbol\beta_{1a}=(\beta_{1a,k_1},\beta_{1a,k_2},\beta_{1a,k_3})$ enthält die Effekte der drei Kreistypen gegenüber $k_0$, eigene Werte je Altersgruppe (3 × 7 = 21 Koeffizienten). Das Inzidenzverhältnis ist $\mathrm{IRR}_{a,k}=\exp(\beta_{1a,k})$: Inzidenz im Kreistyp $k$ geteilt durch Inzidenz in der Großstadt, in derselben Altersgruppe.

Schritt ⑥ geht etwas über den Kurs hinaus, ist aber eine Erweiterung der NB-Verteilung. Bei 40–59 läuft θ in W4–W6 gegen sehr große Werte; dann wird θ bei 10⁴ festgehalten (numerische Obergrenze), die Kreistyp-Koeffizienten ändern sich dadurch um höchstens 0,001.

## 4. Tests

- **Haupttest je Welle:** „Der Kreistyp-Effekt ist in allen Altersgruppen gleich.“ Likelihood-Quotienten-Test: Modell mit Kreistyp × Altersgruppe gegen Modell mit einem gemeinsamen Kreistyp-Effekt, **18 Freiheitsgrade**, **Holm-Korrektur** über die 8 Wellen.
- **Ergänzend:** Wald-Test derselben Hypothese; er führt zu denselben Entscheidungen.
- Der Test prüft nicht, ob der Kreistyp überhaupt wirkt, sondern ob der Effekt **zwischen den Altersgruppen verschieden** ist.

| Welle  |   W1 |     W2 |       W3 |       W4 |     W5 |        W6 |    W7 |    W8 |
|--------|-----:|-------:|---------:|---------:|-------:|----------:|------:|------:|
| Holm-p | 0,62 | 0,0044 | 3,1·10⁻⁸ | 1,1·10⁻⁴ | 0,0020 | 2,9·10⁻¹¹ | 0,097 | 0,025 |

## 5. Modelldiagnose

- **Pearson-Dispersion** in A1: in allen Altersgruppen außer 40–59 zwischen 0,80 und 1,08. Bei 40–59 liegt sie bei 0,25–0,61; die Gruppe hat die meisten Fälle und bestimmt den Kreis-Effekt mit, dadurch sind ihre bedingten Residuen klein.
- **θ je Altersgruppe nötig?** LR-Test (df 6): 621–1.614 je Welle. In W4–W6 (θ festgehalten) ist die χ²-Näherung nur grob.
- **Räumliche Autokorrelation:** Moran's I der Kreis-Residuen 0,05–0,21, signifikant in W2–W8. A1 modelliert keinen Raumeffekt (siehe Sensitivität 2).

## 6. Sensitivitätsanalysen

|   | Vergleich | Ergebnis |
|----|----|----|
| 1\. Nenner | RKI gegen GENESIS (Ausgangsmodell) | log-IRR ändern sich im Mittel um 0,002 (max. 0,016) |
| 2\. Raumeffekt | A1 gegen Vorgängermodell mit räumlichem Effekt (MRF) | r = 0,970; Kreistyp-Effekte kaum anders |
| 3\. Strukturmerkmale | A1 ohne SGB-II-Quote, Anteil 65+ und Tourismus (nur Bundesland) gegen A1 | r = 0,58 der 168 Kreistyp-Koeffizienten; signifikant 63 gegen 56; Haupttest in W2–W8 statt in W3–W6 deutlich (Details unten) |

Die Aussagen sind gegenüber Nenner und Raumeffekt stabil, die **Höhe** der Kreistyp-Effekte hängt aber von der Wahl der Strukturmerkmale ab. Welche Merkmale adjustiert werden sollen, ist noch offen; ein Vorschlag über einen DAG steht in [Kovariaten_DAG.md](Kovariaten_DAG.md).

### Sensitivität 3 im Detail: A1 ohne die drei Strukturmerkmale

Dasselbe Modell wie A1 (NB2, zufälliger Achsenabschnitt je Kreis, θ je Altersgruppe, gleiche Randregel für θ), aber ohne die Terme $\boldsymbol\beta_{3a}^{\top}\mathbf{Strukturmerkmale}_i$:

``` r
glmmTMB(cases ~ grp + grp:kt + grp:state + (1 | ags) + offset(log(pop_rki)),
        dispformula = ~ 0 + grp, family = nbinom2, data = d)
```

Skript `Scripts/modellauswahl/32_a1_ohne_strukturmerkmale.R`; Tabellen `results/modellauswahl/tables/a1_ohne_strukturmerkmale_*.csv`; Hauptmodell und `main_*.csv` bleiben unverändert. Alle acht Wellen konvergieren, θ bei 40–59 wird in W4–W6 wie in A1 bei 10⁴ festgehalten.

**Haupttest** (LR-Test, 18 Freiheitsgrade, Holm über 8 Wellen):

| Welle | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Holm-p, ohne Strukturmerkmale | 0,31 | 8,8·10⁻⁷ | 6,2·10⁻²⁹ | 1,9·10⁻²⁵ | 1,6·10⁻¹⁶ | 4,3·10⁻¹⁶ | 3,0·10⁻¹⁴ | 2,2·10⁻²¹ |
| Holm-p, A1 | 0,62 | 0,0044 | 3,1·10⁻⁸ | 1,1·10⁻⁴ | 0,0020 | 2,9·10⁻¹¹ | 0,097 | 0,025 |

Der Unterschied zwischen den Altersgruppen bleibt ohne die Strukturmerkmale bestehen und wird in W2, W7 und W8 deutlicher. Der Haupttest sagt nichts über die Höhe der Effekte.

**Höhe der Effekte:** Die 168 Kreistyp-Koeffizienten (log-IRR) korrelieren zwischen den beiden Modellen mit r = 0,58, die mittlere absolute Differenz beträgt 0,09. Signifikant (unkorrigiert) sind 63 statt 56. Die älteren Zahlen r = 0,49 und 60 gegen 54 stammen aus dem einfacheren Ausgangsmodell (getrennte Modelle je Welle × Altersgruppe, Tabelle im Archiv: `results/modellauswahl/archiv/tables/cv_kt_sensitivity.csv`) und gelten nicht für A1.

**IRR dünn besiedelt ($k_3$) gegen Großstadt ohne die Strukturmerkmale** (\* = 95 %-KI ohne 1, unkorrigiert; zum Vergleich Abschnitt 7):

| Altersgruppe | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 0–5 | 0,71\* | 0,87 | 0,92 | 0,93 | 0,99 | 0,84\* | 0,96 | 0,88\* |
| 6–17 | 0,93 | 0,82\* | 0,82\* | 0,90\* | 1,06\* | 1,01 | 1,16\* | 1,03 |
| 18–39 | 0,84\* | 1,00 | 1,05 | 1,10\* | 1,14\* | 1,02 | 1,13\* | 1,04 |
| 40–59 | 0,91 | 0,99 | 0,97 | 0,99 | 1,09\* | 1,06\* | 1,14\* | 1,01 |
| 60–69 | 0,86 | 1,01 | 1,02 | 1,04 | 1,08\* | 1,03 | 1,07\* | 0,90\* |
| 70–79 | 0,89 | 0,99 | 1,02 | 1,11\* | 1,05\* | 0,99 | 1,04 | 0,87\* |
| 80+ | 0,85 | 1,06 | 1,30\* | 1,07 | 1,09\* | 0,99 | 1,00 | 0,89\* |

**Welches Merkmal verändert wie viel?** Beispiel W6, 0–5 Jahre, $k_3$ (Skript `Scripts/modellauswahl/33_a1_kovariaten_zerlegung.R`, Tabellen `a1_kovariaten_zerlegung_w6*.csv`). Alle acht Kombinationen der drei Merkmale im Modell A1:

| Im Modell zusätzlich zu Bundesland | IRR $k_3$, 0–5 Jahre, W6 |
|---|---:|
| nichts (nur Bundesland) | 0,839 |
| SGB-II-Quote | 0,745 |
| Anteil 65+ | 0,818 |
| Tourismus | 0,849 |
| SGB-II-Quote + Anteil 65+ | 0,695 |
| SGB-II-Quote + Tourismus | 0,749 |
| Anteil 65+ + Tourismus | 0,825 |
| alle drei (A1) | 0,688 |

Von „nur Bundesland“ bis A1 sinkt das IRR um 15,1 Prozentpunkte. Verteilt man das über alle sechs Reihenfolgen, in denen man die Merkmale hinzufügen kann (Mittel des Zuwachses), entfallen **11,4 Prozentpunkte auf die SGB-II-Quote, 4,0 auf den Anteil 65+**, und der Tourismus verändert das IRR um 0,3 Prozentpunkte in die Gegenrichtung (Abstand zur Großstadt wird kleiner). Das beschreibt nur diese Welle, diese Altersgruppe und diesen Kreistyp. Nach dem DAG-Entwurf sind die drei Merkmale eher Folgen des Kreistyps als Störgrößen; ob man sie adjustiert, ändert damit die Frage ([Kovariaten_DAG.md](Kovariaten_DAG.md)).

## 7. Ergebnisse (A1)

![A1: Kreistyp-Effekt je Altersgruppe und Welle (Heatmap)](../../results/modellauswahl/figures/fig27b_hauptmodell_heatmap.png)

**So liest man die Abbildung:** ein Teilbild je Kreistyp; Zeilen = Altersgruppe, Spalten = Welle. Zahl und Farbe zeigen das Inzidenzverhältnis (IRR) gegenüber der Großstadt im selben Bundesland: Rot = höher, Blau = niedriger, Weiß = gleich; ein Stern heißt, dass das 95 %-KI die 1 nicht enthält. Unter der Welle steht der Holm-p-Wert des Tests, ob der Kreistyp-Effekt in allen Altersgruppen gleich ist. Die Version mit Punkten und Intervallen ist `fig27_hauptmodell_kreistyp_alter.png`.

**IRR dünn besiedelt ($k_3$) gegen Großstadt** (\* = 95 %-KI ohne 1, unkorrigiert):

| Altersgruppe | W1     | W2     | W3     | W4     | W5     | W6     | W7     | W8     |
|--------------|--------|--------|--------|--------|--------|--------|--------|--------|
| 0–5          | 0,61\* | 0,96   | 1,01   | 1,00   | 0,90\* | 0,69\* | 0,82\* | 0,79\* |
| 6–17         | 0,96   | 0,96   | 1,02   | 1,05   | 1,07\* | 0,90\* | 1,01   | 0,95   |
| 18–39        | 0,78\* | 1,12   | 1,15\* | 1,15\* | 1,08\* | 0,91\* | 1,01   | 0,96   |
| 40–59        | 0,82   | 1,13\* | 1,12   | 1,08   | 1,08\* | 0,97   | 1,03   | 0,96   |
| 60–69        | 0,78\* | 1,15\* | 1,14   | 1,06   | 1,11\* | 0,99   | 1,01   | 0,92   |
| 70–79        | 0,83   | 1,14\* | 1,16\* | 1,18\* | 1,10\* | 0,97   | 1,00   | 0,92   |
| 80+          | 0,68\* | 1,30\* | 1,31\* | 1,13   | 1,15\* | 0,96   | 1,00   | 0,95   |

- **Unterschied zwischen den Altersgruppen:** deutlich in W3–W6 (Holm-p \< 0,003); in W2 und W8 nur ein Hinweis (W8 mit Bonferroni 0,066); nicht in W1 und W7.
- **Richtung:** W2–W4 liegen Erwachsene und Ältere in ländlichen Kreisen höher (80+ in W2/W3: 1,30/1,31). Ab W5 liegen 0–5-Jährige in ländlichen Kreisen niedriger (W5: 0,90; W6–W8: 0,69–0,82).
- **Größe:** IRR meist zwischen 0,6 und 1,3, also moderat. Insgesamt 56 von 168 Koeffizienten sind (unkorrigiert) signifikant.
- **Kein durchgängiger Stadt–Land-Gradient:** Die Typen $k_1$–$k_3$ liegen in 48 von 56 Zellen auf derselben Seite der Großstadt, eine strikt geordnete Abstufung gibt es nur in 19 von 56.
- **Explorativ (nachträglich gewählt, nicht korrigiert):** Das Verhältnis IRR(80+) / IRR(0–5) für $k_3$ schließt in 6 von 8 Wellen die 1 aus (W5: 1,28 [1,16; 1,41]). Das ersetzt den Haupttest nicht.

## 8. Grenzen

- **Ökologische, beobachtende Daten:** Aussagen über Kreise, nicht über Personen, und nur Zusammenhänge, keine Ursachen. Nicht gemessen: Testverhalten, Impfquote, Haushaltsgröße, Einkommen.
- **Gemeldete** Inzidenz ist nicht die Infektionshäufigkeit; ob das Testverhalten in allen Kreistypen vergleichbar ist, lässt sich mit diesen Daten nicht prüfen.
- **Strukturmerkmale:** Der Satz (SGB-II-Quote, Anteil 65+, Tourismus) ist vorläufig; die Strukturwerte sind Mittel 2020–2023 und enthalten Pandemiejahre. Ohne sie ändert sich die Höhe der Kreistyp-Effekte deutlich (r = 0,58, Abschnitt 6), die Aussage zum Altersunterschied nicht.
- **Raum:** In A1 bleibt räumliche Autokorrelation in den Kreis-Residuen; die Standardfehler können dadurch etwas zu klein sein.
- **Ein gemeinsamer Kreis-Effekt** für alle Altersgruppen: Benachbarte Altersgruppen hängen stärker zusammen, der Test kann deshalb etwas zu liberal sein. W2 und W8 deshalb vorsichtig berichten.
- Sterne an einzelnen IRR sind nicht für multiples Testen korrigiert; nur der globale Test je Welle ist es (Holm).
- Die Wellengrenzen gelten bundesweit einheitlich; W8 hängt vom genauen Wellenende ab.
