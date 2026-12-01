# A1 ohne auffällige Kreise: Sensitivitätsanalyse

> **Archiv (01.12.2026):** Diese Analyse liegt über dem Kursniveau und gehört nicht mehr zum Hauptteil. „A1“ bezeichnet hier das frühere Hauptmodell mit Kreis-Faktor (Ladung je Altersgruppe), heute **A1_Faktor**. Das aktuelle A1 hat einen zufälligen Achsenabschnitt je Kreis ([Gesamtbericht](../Modellauswahl_Gesamtbericht.md)). Pfade in diesem Dokument zeigen auf die Archivordner.

**Stand 01.12.2026** · Teilprojekt „Modellauswahl“ · A1 ist der Modellvorschlag des Teilprojekts; die Modellentscheidung trifft die Projektgruppe. Alle alters- und wellenspezifischen Tests in diesem Dokument sind **explorativ**.

> **Bezug:** [`Modellauswahl_Gesamtbericht.md`](Modellauswahl_Gesamtbericht_ausfuehrlich_2026-12-01.md), Abschnitt 15 Punkt 7; [`A1_Simulationsbasierte_Residualdiagnostik.md`](A1_Simulationsbasierte_Residualdiagnostik.md), 5.3 und 9.2 Punkt 3. Ergänzt [`A1_Kalibrierung_Haupttest.md`](A1_Kalibrierung_Haupttest.md) und [`Rang2_Simulationsreferenz.md`](Rang2_Simulationsreferenz.md). Der Gesamtbericht wurde in diesem Task **nicht** geändert.

## Kurzfassung

| Frage | Ergebnis | Abschnitt |
|---|---|---|
| Was sind die Kern-Kreise? | **ganze Kreise mit extremem Niveau**, keine einzelnen Altersgruppen: \|u_k\| 3,2–4,6, jeweils der extremste oder zweitextremste Kreis der Welle. Drei Muster: Ausbruch (Tirschenreuth W1, Oberspreewald-Lausitz W4, Eichsfeld W6), wahrscheinliche Meldelücke oder Bruch im Verlauf (Bitburg-Prüm W3, Duisburg W5), dauerhaft anderes Niveau (Olpe W6/W7, Schwäbisch Hall W8, Borken W5) | 3.1 |
| Fälle ohne Altersangabe? | nur bei Vechta (W5) nennenswert: 16,4 %. Bei allen anderen auffälligen Kreisen ≤ 0,9 % | 3.1 |
| Passt die Normalverteilung des Kreis-Faktors? | nur näherungsweise. Die Ränder sind zu schwer: 11 Kreis-Wellen mit \|u_k\| > 3,5, unter N(0, 1) wären 1,5 zu erwarten | 3.1 |
| Haupttest ohne die Kreise | **dasselbe Signifikanzmuster in allen Varianten:** nominal W2–W6 und W8, kalibriert W2–W6. Den Test bewegen vor allem Kreise mit Abweichungen in einzelnen Altersgruppen, kaum die Kern-Kreise. Größte Änderung W2 ohne alle 9 auffälligen Kreise: χ² 40 → 56 | 3.2 |
| Kreistyp-Effekte | Änderung höchstens 0,023 (Kern) bzw. 0,057 (Alle) auf der log-Skala, höchstens 0,75 SE. Das ist mehr als beim Weglassen zufälliger Kreise, aber klein. Das Vorzeichen wechselt nur bei Effekten nahe 0 | 3.3 |
| Erklären die Kreise die Fehlanpassung aus Task 01? | **nein.** Residualkorrelationen außerhalb der Referenz: 126 → 125 (Kern) → 123 (Alle) von 168; Dispersion 30 → 29 von 56 | 3.4 |

**Für die Gruppe:** Die Ergebnisse von A1 hängen nicht an den auffälligen Kreisen. Die Hauptanalyse kann alle 400 Kreise behalten; diese Analyse gehört als Sensitivität in den Anhang. Die Fehlanpassung der Abhängigkeit zwischen den Altersgruppen eines Kreises (Task 01, Kalibrierung, Rang 2) betrifft die Struktur des Modells und nicht einzelne Ausreißer. Zwei Kreise sehen nach einem Datenproblem aus: Bitburg-Prüm in W3 und Duisburg ab Mitte Februar 2022. Ob man das in der Datenbeschreibung erwähnt, entscheidet die Gruppe.

---

## 1. Fragestellung

In der simulationsbasierten Residualdiagnostik (Task 01, unbedingte Simulation) lagen je Welle 7 bis 27 beobachtete Werte außerhalb aller 1.000 Simulationen aus A1. Einige Kreise fielen dabei in mehreren Altersgruppen zugleich auf: Tirschenreuth in W1, Vechta, Borken und Duisburg in W5, Olpe und Eichsfeld in W6. Der Gesamtbericht (15, Punkt 7) fragt, ob es sich um Ausbrüche, Meldeartefakte oder Fälle ohne Altersangabe handelt und ob eine Sensitivitätsanalyse ohne diese Kreise lohnt.

**Zentrale Fragen:**

1. Was unterscheidet die auffälligen Kreise von den übrigen: ein Ausbruch, eine Meldelücke, viele Fälle ohne Alter oder ein dauerhaft anderes Niveau?
2. Ändern sich der Haupttest (Kreistyp-Effekt in allen Altersgruppen gleich) und die Kreistyp-Effekte, wenn A1 ohne diese Kreise angepasst wird? Ändern sie sich stärker als beim Weglassen ebenso vieler beliebiger Kreise?
3. Erklären diese Kreise die Fehlanpassung aus Task 01, also die zu hohen Residualkorrelationen benachbarter Altersgruppen und die erhöhte Dispersion?

## 2. Methode

**Modell:** A1 genau wie in Skript 22 (Formel, NB2, `dispformula ~ 0 + grp`, Optimierer, Randregel θ ≤ 10⁴). Entfernt werden jeweils **alle 7 Zeilen** eines Kreises, nur in der Welle, in der er auffiel. Alles Übrige bleibt gleich.

**Auswahl der Kreise:** Grundlage ist die Liste der auffälligen Beobachtungen aus Task 01 ([`a1diag_simres_ausreisser.csv`](../../../results/modellauswahl/archiv/tables/a1diag_simres_ausreisser.csv), unbedingte Simulation). Eine Zeile (Kreis × Altersgruppe) ist auffällig, wenn der beobachtete Wert über oder unter allen 1.000 Simulationen liegt.

| Variante | Regel | Kreise je Welle (W1–W8) | zusammen |
|---|---|---|---:|
| **voll** | alle 400 Kreise (= A1) | 0 | 0 |
| **Kern** | Kreise mit mindestens 3 auffälligen Altersgruppen | 1, 1, 1, 1, 3, 2, 1, 1 | 11 |
| **Alle** | Kreise mit mindestens 1 auffälligen Zeile | 3, 9, 3, 6, 13, 6, 5, 5 | 50 |

In W1, W5 und W6 enthält „Kern“ genau die sechs im Gesamtbericht genannten Kreise. Dazu kommt in den übrigen Wellen je ein Kreis: Cloppenburg (W2), Eifelkreis Bitburg-Prüm (W3), Oberspreewald-Lausitz (W4), Olpe (W7) und Schwäbisch Hall (W8).

**Zufallsreferenz:** Durch das Weglassen von Kreisen ändern sich die Schätzungen immer etwas, auch ohne besonderen Einfluss dieser Kreise. Als Maßstab wird A1 deshalb je Welle 30-mal ohne **ebenso viele zufällig gewählte unauffällige Kreise** angepasst, getrennt für die Größen „Kern“ und „Alle“ (480 Anpassungen). Berlin und Hamburg werden nicht gezogen, weil sie allein ein Bundesland bilden. Verglichen wird, wie oft eine Zufallsziehung den Haupttest oder die Koeffizienten mindestens so stark ändert wie das Weglassen der auffälligen Kreise.

**Einzelner Einfluss:** Zusätzlich wird jeder der 50 Kreise aus „Alle“ **einzeln** weggelassen (50 Anpassungen). So zeigt sich, welcher Kreis den Haupttest bewegt.

**Kennzahlen:**

- **Haupttest:** Wald-Test der 18 Kontraste (Altersgruppe minus 0–5 je Kreistyp T2–T4), Holm über die 8 Wellen, wie in Skript 22. Zusätzlich der kalibrierte p-Wert aus der Kalibrierungsstudie: χ² geteilt durch den gepoolten Faktor c = 1,34, verglichen mit χ² mit 14,1 df ([`A1_Kalibrierung_Haupttest.md`](A1_Kalibrierung_Haupttest.md), 2.4).
- **Kreistyp-Effekte:** Änderung der 21 Koeffizienten je Welle, absolut (log-IRR) und geteilt durch ihren SE mit allen Kreisen.
- **Diagnose:** Residualkorrelationen der 21 Paare von Altersgruppen und Pearson-Dispersion je Altersgruppe, verglichen mit der Bootstrap-Referenz von A1 aus Task 01 (95-%-Bereich aus 500 Replikationen).
- **Daten zu den Kreisen:**
  - Anteil der Fälle ohne Altersangabe.
  - Wochenverlauf der Inzidenz gegen die übrigen Kreise desselben Bundeslands; der Vergleich mit dem eigenen Land entspricht A1, das Bundesland × Alter als feste Effekte enthält.
  - Zahl der Wochen unter 25 % des Landesmedians.
  - Kreis-Faktor u_k aus A1.

**Vorsicht, Zirkelschluss:** Die Kreise wurden über die Residuen von A1 selbst ausgewählt. Ohne sie **muss** die Diagnose besser aussehen. Aussagekräftig ist deshalb vor allem, ob sich die Effekte ändern. Bei der Diagnose zählt umgekehrt: Bessert sie sich kaum, liegt die Fehlanpassung nicht an diesen Kreisen.

## 3. Ergebnisse

### 3.1 Was sind das für Kreise?

**Jeder Kern-Kreis weicht in 3 bis 5 der 7 Altersgruppen ab, immer in dieselbe Richtung.** Ihr Kreis-Faktor ist extrem: |u_k| liegt zwischen 3,2 und 4,6. Das ist jeweils der höchste oder niedrigste Wert der Welle unter 400 Kreisen (Borken: der zweithöchste). Es sind also Abweichungen des **ganzen Kreises**, nicht einzelner Altersgruppen.

| Welle | Kreis (Land) | auffällige Altersgruppen | Richtung | u_k | Inzidenz ÷ Landesmedian | Verlauf (fig43) |
|---|---|---|---|---:|---:|---|
| W1 | Tirschenreuth (BY) | 6–17 bis 70–79 | hoch | 3,97 | 5,27 | Ausbruch: Gipfel Ende März 2020 bei rund 470 je 100.000 und Woche, Landesmedian rund 75 |
| W2 | Cloppenburg (NI) | 18–39 bis 70–79 | hoch | 3,83 | 2,63 | früher Anstieg im Oktober und November 2020 (Gipfel rund 320, Land rund 80), danach weiter über dem Land, mit kleinerem Abstand |
| W3 | Eifelkreis Bitburg-Prüm (RP) | 6–17 bis 70–79 | niedrig | −4,58 | 0,26 | **Meldelücke wahrscheinlich:** ab Mitte April 2021 nur noch 0–10 Fälle je Woche, während das Land seinen Gipfel hat; 9 von 15 Wochen unter 25 % des Landesmedians |
| W4 | Oberspreewald-Lausitz (BB) | 40–59 bis 70–79 | hoch | 3,18 | 2,45 | Ausbruch: Gipfel im November 2021 bei rund 2.050, Land rund 600 |
| W5 | Duisburg (NW) | 0–5 bis 60–69 | niedrig | −3,97 | 0,67 | bis Anfang Februar 2022 wie das Land, dann Einbruch auf etwa die Hälfte; **Bruch im Verlauf** |
| W5 | Vechta (NI) | 18–39 bis 70–79 | hoch | 3,75 | 1,51 | Gipfel im März 2022; **16,4 % der Fälle ohne Alter** (höchster Wert aller Kreis-Wellen) |
| W5 | Borken (NW) | 40–59 bis 80+ | hoch | 3,75 | 1,43 | fast durchgehend über dem Land |
| W6 | Olpe (NW) | 6–17 bis 70–79 | niedrig | −3,94 | 0,58 | durchgehend etwa halb so hoch wie das Land |
| W6 | Eichsfeld (TH) | 18–39 bis 60–69, 80+ | hoch | 3,79 | 1,87 | Plateau im Juli 2022 bei rund 800, Land unter 400 |
| W7 | Olpe (NW) | 18–39 bis 60–69 | niedrig | −4,39 | 0,54 | durchgehend niedrig, wie in W6 |
| W8 | Schwäbisch Hall (BW) | 18–39 bis 70–79 | niedrig | −3,55 | 0,46 | durchgehend etwa halb so hoch |

„6–17 bis 70–79“ = alle Altersgruppen dazwischen. Die vollständige Liste aller 50 Kreise mit allen Kennzahlen steht in [`a1aus_kreise.csv`](../../../results/modellauswahl/archiv/tables/a1aus_kreise.csv).

![Wochenverlauf der Kern-Kreise](../../../results/modellauswahl/archiv/figures/fig43_a1_ausreisser_verlauf.png)

**Was die Abbildung zeigt:** je Kern-Kreis die wöchentliche Inzidenz über alle Altersgruppen (Linie; orange = in A1 zu hoch, blau = zu niedrig) gegen die übrigen Kreise desselben Bundeslands (grau: mittlere Hälfte, gestrichelt: Median). Jedes Feld hat eine eigene y-Achse.

**Drei Muster:**

- **Ausbruch, zeitlich begrenzt:** Tirschenreuth (W1), Oberspreewald-Lausitz (W4), Eichsfeld (W6), mit Einschränkung Vechta (W5) und Cloppenburg (W2, das danach über dem Land bleibt). Die Inzidenz steigt für einige Wochen weit über das Land und kehrt danach zurück.
- **Meldelücke oder Bruch im Verlauf:** Bitburg-Prüm (W3) meldet ab Mitte April 2021 nur noch 0–10 Fälle je Woche (rund 100.000 Einwohner). Bitburg-Prüm liegt auch in W2 in 6 von 22 Wochen unter 25 % des Landesmedians (dort nur eine auffällige Zeile). Duisburg (W5) fällt Mitte Februar 2022 innerhalb einer Woche von 1.369 auf 749 je 100.000 und bleibt dort, während das Land weiter steigt. Ob dahinter eine Meldeunterbrechung, eine Umstellung der Testung oder eine echte Entwicklung steht, lässt sich aus unseren Daten nicht entscheiden.
- **Dauerhaft anderes Niveau:** Olpe (W6 und W7), Schwäbisch Hall (W8) und Borken (W5) liegen über die ganze Welle gleichmäßig unter bzw. über dem Land.

**Fälle ohne Altersangabe** erklären die Auffälligkeiten nicht. Ihr Anteil liegt je Welle bei 0,02–0,12 % aller Fälle. Unter den 50 auffälligen Kreis-Wellen hat nur Vechta in W5 einen nennenswerten Anteil (16,4 %), alle übrigen ≤ 0,9 %. Ohne die proportional verteilten Fälle läge Vechta etwa 16 % niedriger, beim rund 1,26-Fachen statt beim 1,51-Fachen des Landesmedians, also immer noch deutlich darüber.

**Der Kreis-Faktor hat schwerere Ränder als die Normalverteilung.** A1 nimmt u_k ~ N(0, 1) an. Die geschätzten u_k streuen je Welle mit SD 0,97–1,00. Sie sind also kaum zur 0 geschrumpft, weil jeder Kreis 7 Altersgruppen mit vielen Fällen liefert. Trotzdem gilt:

| | beobachtet (8 Wellen) | erwartet unter N(0, 1) |
|---|---:|---:|
| \|u_k\| > 3 | 17 | 8,6 |
| \|u_k\| > 3,5 | 11 | 1,5 |

Die Exzess-Kurtosis liegt je Welle bei 0,1–2,2 (W5 am höchsten). Die auffälligen Zeilen aus Task 01 sind deshalb zum größten Teil **Kreise im Rand der u_k-Verteilung**. Ein normalverteilter Kreis-Faktor erzeugt solche Kreise zu selten. Tabelle [`a1aus_kreisfaktor.csv`](../../../results/modellauswahl/archiv/tables/a1aus_kreisfaktor.csv).

### 3.2 Haupttest

**Das Signifikanzmuster ändert sich in keiner Variante.** Nominal (Holm < 0,05) sind in allen drei Varianten W2–W6 und W8 signifikant, mit dem kalibrierten p-Wert W2–W6.

| Welle | χ² voll | χ² Kern | χ² Alle | Holm voll | Holm Kern | Holm Alle | kalibriert voll | kalibriert Kern | kalibriert Alle |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| W1 | 14,1 | 14,0 | 14,2 | 0,72 | 0,73 | 0,72 | 0,73 | 0,74 | 0,73 |
| W2 | 40,1 | 39,3 | 55,6 | 0,0081 | 0,011 | 5·10⁻⁵ | 0,033 | 0,040 | 8·10⁻⁴ |
| W3 | 70,7 | 73,9 | 70,5 | 2·10⁻⁷ | 7·10⁻⁸ | 3·10⁻⁷ | 2·10⁻⁵ | 6·10⁻⁶ | 2·10⁻⁵ |
| W4 | 56,6 | 56,7 | 58,2 | 4·10⁻⁵ | 4·10⁻⁵ | 2·10⁻⁵ | 7·10⁻⁴ | 7·10⁻⁴ | 5·10⁻⁴ |
| W5 | 45,0 | 41,3 | 39,8 | 0,0021 | 0,0068 | 0,0090 | 0,012 | 0,030 | 0,035 |
| W6 | 92,8 | 91,5 | 86,0 | 4·10⁻¹¹ | 6·10⁻¹¹ | 6·10⁻¹⁰ | 2·10⁻⁸ | 3·10⁻⁸ | 2·10⁻⁷ |
| W7 | 28,7 | 28,5 | 25,7 | 0,11 | 0,11 | 0,21 | 0,19 | 0,19 | 0,33 |
| W8 | 33,8 | 34,6 | 34,6 | 0,040 | 0,032 | 0,032 | 0,10 | 0,086 | 0,085 |

„Holm“ = nominaler p-Wert (χ² mit 18 df), Holm über 8 Wellen innerhalb der Variante. „kalibriert“ = gepoolte Skalierung aus der Kalibrierungsstudie, ebenfalls Holm. Tabelle [`a1aus_haupttest.csv`](../../../results/modellauswahl/archiv/tables/a1aus_haupttest.csv), dort auch die Tests je Kreistyp.

![Einfluss der auffälligen Kreise gegen zufällig entfernte Kreise](../../../results/modellauswahl/archiv/figures/fig42_a1_ausreisser_einfluss.png)

**Was die Abbildung zeigt:** Links die Variante „Kern“, rechts „Alle“. Oben die Änderung von χ² des Haupttests gegenüber allen 400 Kreisen, unten die größte Änderung eines der 21 Kreistyp-Koeffizienten in Einheiten seines SE. Orange: die auffälligen Kreise entfernt. Grau: ebenso viele zufällig gewählte unauffällige Kreise entfernt (30 Ziehungen je Welle).

| Welle | Δχ² Kern | Zufall 95 % | Δχ² Alle | Zufall 95 % | einzelne Kreise mit \|Δχ²\| ≥ 2 (nur dieser Kreis entfernt) |
|---|---:|---|---:|---|---|
| W1 | −0,1 | −0,5 bis 0,8 | 0,0 | −1,2 bis 1,8 | – |
| W2 | −0,9 | −1,4 bis 2,0 | **15,5** | −4,9 bis 2,6 | Emden +6,1; Bitburg-Prüm +4,8; Zweibrücken +2,5 |
| W3 | **3,3** | −2,6 bis 1,1 | −0,2 | −4,3 bis 2,7 | Cham −3,7; Bitburg-Prüm +3,3 |
| W4 | 0,1 | −2,8 bis 3,0 | 1,5 | −4,0 bis 5,0 | – |
| W5 | −3,7 | −3,7 bis 2,7 | **−5,2** | −5,0 bis 4,9 | Solingen −3,8; Vechta −2,8; Suhl +2,4 |
| W6 | −1,3 | −3,1 bis 2,9 | **−6,7** | −5,8 bis 2,4 | Jena −6,6 |
| W7 | −0,1 | −0,4 bis 1,5 | **−3,0** | −1,8 bis 2,1 | Jena −3,8 |
| W8 | 0,7 | −1,3 bis 1,1 | 0,8 | −2,4 bis 1,9 | Werra-Meißner-Kreis +2,3 |

Fett: außerhalb der 95-%-Spanne der Zufallsziehungen. W5 „Kern“ liegt knapp innerhalb (−3,67 gegen −3,69). Positives Δχ² = Altersunterschied des Kreistyp-Effekts deutlicher. Die Einzelbeiträge stehen für alle 50 Kreise in [`a1aus_kreise.csv`](../../../results/modellauswahl/archiv/tables/a1aus_kreise.csv).

- **Den Haupttest bewegen kaum die Kern-Kreise.** Weicht ein Kreis in allen Altersgruppen gleich stark ab, verschiebt sich nur sein Niveau. Das nimmt der Kreis-Faktor auf, das Altersmuster bleibt. Von den 11 Kern-Kreisen ändern nur Bitburg-Prüm (W3, +3,3) und Vechta (W5, −2,8) χ² um mehr als 1.
- **Entscheidend sind Kreise mit Abweichungen in einzelnen Altersgruppen.** Sie fallen nur in der Variante „Alle“ heraus:
  - **W2:** Vier ländliche Kreise (T3/T4) hatten bei den Älteren weniger Fälle als von A1 erwartet: Emden (70–79, 80+), Bitburg-Prüm (70–79), Zweibrücken und Nordhausen (je 80+). Sie dämpfen das Altersmuster: Einzeln weggelassen erhöhen sie χ² zusammen um 15,1. Ohne alle 9 auffälligen Kreise der Welle steigt χ² von 40,1 auf 55,6. Bitburg-Prüm liegt in W2 außerdem in 6 von 22 Wochen unter 25 % des Landesmedians (3.1).
  - **W6 und W7:** Jena (Großstadt) hatte bei 0–5 und 6–17 mehr Fälle als erwartet und verstärkt so das Altersmuster. Ohne Jena sinkt χ² um 6,6 (W6) bzw. 3,8 (W7). W6 bleibt mit Holm 6·10⁻¹⁰ eindeutig; W7 war schon vorher nicht signifikant.
  - **W5:** Solingen (Großstadt, mehr Kinder als erwartet) −3,8, Vechta −2,8, Suhl +2,4. Ohne alle 13 Kreise sinkt χ² um 5,2, knapp mehr als die Zufallsspanne. W5 bleibt signifikant (kalibriert 0,030 bzw. 0,035).
- **W2 und W8 bleiben Grenzfälle.** W2 ist nominal und kalibriert in allen Varianten signifikant, wird ohne die auffälligen Kreise sogar deutlicher. Diese Kreise wurden aber über die Residuen ausgewählt; das ist kein Grund, W2 aufzuwerten (Folgerung 2). W8 ist nominal knapp signifikant (0,032–0,040), kalibriert nicht (0,085–0,10), in allen Varianten gleich.

### 3.3 Kreistyp-Effekte

Die 21 Kreistyp-Koeffizienten je Welle ändern sich wenig:

| Welle | Kern: max \|Δ\| | Kern: max \|Δ\|/SE | Zufall 95 % | Alle: max \|Δ\| | Alle: max \|Δ\|/SE | Zufall 95 % |
|---|---:|---:|---:|---:|---:|---:|
| W1 | 0,014 | 0,11 | 0,25 | 0,057 | 0,40 | 0,23 |
| W2 | 0,023 | 0,40 | 0,16 | 0,050 | 0,65 | 0,65 |
| W3 | 0,023 | 0,31 | 0,26 | 0,034 | 0,52 | 0,38 |
| W4 | 0,008 | 0,13 | 0,22 | 0,016 | 0,28 | 0,38 |
| W5 | 0,013 | 0,50 | 0,34 | 0,019 | 0,75 | 0,49 |
| W6 | 0,007 | 0,18 | 0,17 | 0,050 | 0,75 | 0,32 |
| W7 | 0,005 | 0,13 | 0,18 | 0,035 | 0,52 | 0,39 |
| W8 | 0,018 | 0,30 | 0,17 | 0,020 | 0,42 | 0,30 |

Δ auf der log-IRR-Skala. „Zufall 95 %“ = 95-%-Quantil der größten Änderung (in SE) über die 30 Zufallsziehungen. Tabellen [`a1aus_koeffizienten.csv`](../../../results/modellauswahl/archiv/tables/a1aus_koeffizienten.csv) (alle Koeffizienten) und [`a1aus_koef_zusammenfassung.csv`](../../../results/modellauswahl/archiv/tables/a1aus_koef_zusammenfassung.csv).

- **Klein:** Ohne die Kern-Kreise ändert sich kein Koeffizient um mehr als 0,023 (rund 2 % auf der IRR-Skala) oder 0,50 SE. Ohne alle auffälligen Kreise sind es höchstens 0,057 (rund 6 %) bzw. 0,75 SE.
- **Mehr als beim Weglassen zufälliger Kreise:** In 4 von 8 Wellen (Kern) bzw. 6 von 8 (Alle) ist die größte Änderung größer als in allen 30 Zufallsziehungen. Das ist zu erwarten: Extreme Kreise haben mehr Hebel als durchschnittliche.
- **Größte Änderung:** W6 ohne alle auffälligen Kreise (0,75 SE); Jena allein macht davon 0,45 SE aus. Der Effekt für 0–5 in T3 geht von −0,314 auf −0,265, in T2 von −0,266 auf −0,228. Der Befund „0–5 in ländlichen Kreisen niedriger“ bleibt deutlich.
- **Vorzeichenwechsel** gibt es nur bei Koeffizienten nahe 0: Mit allen Kreisen ist \|β\| ≤ 0,019, höchstens 0,45 SE von 0 entfernt.

### 3.4 Erklären die Kreise die Fehlanpassung?

| | voll | Kern | Alle | Zufall, Median (Kern-Größe / Alle-Größe) |
|---|---:|---:|---:|---:|
| Residualkorrelationen außerhalb der A1-Referenz (von 168) | 126 | 125 | 123 | 126 / 126 |
| davon benachbarte Altersgruppen (von 48) | 39 | 39 | 39 | 39 / 39 |
| Pearson-Dispersion über der Referenz (von 56) | 30 | 29 | 29 | 30 / 30 |
| Pearson-Dispersion unter der Referenz (von 56) | 0 | 0 | 0 | 0 / 0 |

Tabelle [`a1aus_diagnose.csv`](../../../results/modellauswahl/archiv/tables/a1aus_diagnose.csv). Referenz = 95-%-Bereich des parametrischen Bootstraps von A1 aus Task 01.

**Nein.** Obwohl die Auswahl über die Residuen von A1 die Diagnose begünstigt (Abschnitt 2), liegen ohne alle 50 auffälligen Kreise immer noch 123 von 168 Residualkorrelationen außerhalb der Referenz. Bei benachbarten Altersgruppen ändert sich nichts (39 von 48). Die zu starke Abhängigkeit benachbarter Altersgruppen betrifft also die **Masse der Kreise** und nicht einzelne Ausreißer. Das passt zur Kalibrierungsstudie und zu Rang 2: A1 bildet die Abhängigkeit zwischen den Altersgruppen eines Kreises nicht vollständig ab, und auch zwei Faktoren reichen dafür nicht.

## 4. Folgerungen für die Gruppe

1. **Die Ergebnisse von A1 hängen nicht an den auffälligen Kreisen.** In allen Varianten sind dieselben Wellen signifikant (kalibriert W2–W6), und die Kreistyp-Effekte ändern sich höchstens um 0,75 SE. Vorschlag: Die Hauptanalyse behält alle 400 Kreise, diese Analyse kommt als Sensitivität in den Anhang. Ein Ausschluss nach den Residuen des eigenen Modells wäre datengetrieben und schwer zu begründen.
2. **W2 bleibt ein Grenzfall.** Ohne die 9 auffälligen Kreise wird W2 deutlich klarer (χ² 40 → 56), vor allem wegen vier ländlicher Kreise mit wenigen Fällen bei den Älteren. Das zeigt, dass die schwächere Stellung von W2 in A1 zum Teil an wenigen Kreisen hängt, darunter Bitburg-Prüm mit wahrscheinlicher Meldelücke. Aufwerten sollte man W2 deshalb aber nicht, weil die Kreise über die Residuen ausgewählt wurden. Die in der Kalibrierungsstudie vorgeschlagene Formulierung „deutlich in W3–W6, Hinweise in W2 und W8“ passt weiter.
3. **Die Fehlanpassung ist strukturell.** Die zu starke Residualkorrelation benachbarter Altersgruppen bleibt ohne die Kreise fast unverändert (126 → 123 von 168). Die offene Frage aus Task 01, der Kalibrierung und Rang 2 (reichere Kreis-Struktur, z. B. drei Faktoren) bleibt damit bestehen und hat mit Ausreißern nichts zu tun.
4. **Der Kreis-Faktor hat schwerere Ränder als die Normalverteilung.** Feste Effekte in gemischten Modellen sind gegenüber einer falschen Form der Zufallseffekt-Verteilung meist robust; stärker betroffen sind Vorhersagen für einzelne Kreise (McCulloch & Neuhaus 2011, *Statistical Science* 26(3)). Das passt zu den kleinen Änderungen hier. Für die Interpretation einzelner u_k (etwa Karten der Kreis-Faktoren) ist es ein Vorbehalt.
5. **Datenqualität:** Bitburg-Prüm (W3, ab Mitte April 2021; teilweise schon in W2) und Duisburg (W5, ab Mitte Februar 2022) zeigen Brüche, die nach Meldeproblemen aussehen. Prüfbar wäre das mit den Meldedaten nach Meldedatum oder mit Hinweisen der Gesundheitsämter; beides haben wir nicht. Vorschlag: in der Datenbeschreibung als bekannte Auffälligkeit nennen, an der Analyse nichts ändern.

## 5. Einschränkungen

1. **Auswahl über das eigene Modell:** Die Kreise wurden über die Residuen von A1 ausgewählt, die Schwellen (außerhalb aller 1.000 Simulationen; mindestens 3 Altersgruppen) sind gesetzt und nicht optimiert. Mit 1.000 Simulationen ist die Liste am Rand zufallsabhängig: Eine Zeile knapp an der Grenze kann hinein- oder herausfallen.
2. **Referenz der Diagnose:** Der Referenzbereich aus Task 01 gilt für 400 Kreise. Ohne bis zu 13 Kreise wäre er höchstens rund 2 % breiter (Faktor √(400/387)). Das begünstigt die reduzierten Varianten leicht und ändert die Aussage nicht.
3. **Ursachen nur aus dem Wochenverlauf:** Ob es Ausbrüche oder Meldeprobleme waren, ist aus Verlauf und Niveau erschlossen. Externe Quellen (Gesundheitsämter, Presse, RKI-Hinweise) wurden nicht geprüft.
4. **Zufallsreferenz mit 30 Ziehungen:** Der kleinste mögliche Anteil ist 1/31 ≈ 0,03. Die 95-%-Spannen sind aus 30 Werten nur grob bestimmt.
5. **Nur A1:** Rang 2 wurde ohne die Kreise nicht neu angepasst. Der kalibrierte p-Wert verwendet den Faktor aus der Kalibrierung mit allen 400 Kreisen.
6. **Schwere Ränder nicht modelliert:** Ein Kreis-Faktor mit schwereren Rändern (z. B. t-Verteilung) wurde nicht gerechnet; in glmmTMB sind Zufallseffekte normalverteilt.

## 6. Reproduzierbarkeit

| Skript | Inhalt | Laufzeit (macOS, aarch64, 10 Kerne, `AUS_CORES=9`) |
|---|---|---|
| [`31_ausreisser_01_fit.R`](../../../Scripts/modellauswahl/archiv/31_ausreisser_01_fit.R) | Auswahl der Kreise; 554 Anpassungen von A1: voll, Kern, Alle (24), Zufallsreferenz (480), einzeln (50) | rund 26 min (24 Varianten 1,1 min; Zufallsreferenz 22,2 min; einzeln 2,6 min) |
| [`31_ausreisser_02_auswertung.R`](../../../Scripts/modellauswahl/archiv/31_ausreisser_02_auswertung.R) | Kontrolle gegen A1, Daten zu den Kreisen, Tabellen, Abbildungen | rund 10 s |

**Kontrollen im Auswertungsskript:**

- Die Variante „voll“ reproduziert den Haupttest aus der Kalibrierungsstudie (χ²) sowie Residualkorrelationen und Dispersion aus Task 01 (χ² auf 10⁻⁶, Residualkorrelationen und Dispersion auf 10⁻⁸ genau).
- „Kern“ enthält in W1, W5 und W6 genau die im Gesamtbericht genannten Kreise.
- Der Anteil ohne Alter für Vechta (W5) stimmt mit dem Gesamtbericht überein (16 %).
- Alle 554 Anpassungen sind konvergiert, die Hessematrix ist positiv definit ([`a1aus_konvergenz.csv`](../../../results/modellauswahl/archiv/tables/a1aus_konvergenz.csv)).
- Randregel: In W4–W6 wird θ für 40–59 wie in A1 auf 10⁴ gesetzt. In 5 Anpassungen in W5 (darunter „Alle“) lag die Schätzung knapp darunter (rund 9.400–9.930) und blieb frei. Das ist praktisch dieselbe Varianz.

**Ausführen** (aus dem Projektordner):

```bash
LANG=de_DE.UTF-8 AUS_CORES=9 Rscript Scripts/modellauswahl/archiv/31_ausreisser_01_fit.R
```

```bash
LANG=de_DE.UTF-8 Rscript Scripts/modellauswahl/archiv/31_ausreisser_02_auswertung.R
```

**Einstellungen für 01:** `AUS_CORES` (Standard 8), `AUS_NRAND` (Zufallsziehungen je Welle und Größe, Standard 30), `AUS_REFIT=1` (alles neu anpassen). Vorhandene Ergebnisse werden übersprungen; jede Zufallsziehung hat ihren eigenen Seed. Die Skripte sind **nicht** in `run_all.R` eingetragen. Das Auswertungsskript braucht die Tabellen aus Task 01 (`a1diag_simres_ausreisser.csv`, `a1diag_boot_residkorrelation.csv`, `a1diag_boot_dispersion.csv`) und aus der Kalibrierung (`a1kal_beobachtet.csv`, `a1kal_p_empfindlichkeit.csv`) und bricht ohne UTF-8-Locale ab.

**Erzeugte Dateien:**

- **Abbildungen** (`results/modellauswahl/figures/`): `fig42_a1_ausreisser_einfluss.png`, `fig43_a1_ausreisser_verlauf.png`.
- **Tabellen** (`results/modellauswahl/tables/`, Präfix `a1aus_`): `konvergenz`, `kreise`, `kreisfaktor`, `haupttest`, `koeffizienten`, `koef_zusammenfassung`, `diagnose`.
- **Objekte** (`data_processed/modellauswahl/archiv/ausreisser/`, 2,3 MB):
  - `fit_<Variante>_<Welle>_<Ziehung>.rds` je Anpassung: entfernte Kreise, Kreistyp-Koeffizienten mit SE, Wald-Tests, θ, Ladungen, Pearson-Dispersion, Residualkorrelationen.
  - Bei Ziehung 00 zusätzlich die bedingten Modi u_k.
  - Die Objekte enthalten keine Fallzahlen.

**Paketversionen:** R 4.5.1 (aarch64-apple-darwin20) · glmmTMB 1.1.15.2 (Hinweis beim Laden: „unter R 4.5.2 erstellt“) · TMB 1.9.25 · data.table 1.17.8 · ggplot2 4.0.1 · ragg 1.5.2 · scales 1.4.0 · parallel (Basis-R, `mclapply`).

### KI-Unterstützung (Dokumentation nach den LMU-Hinweisen)

- **Werkzeug:** Claude (Anthropic), Modell Claude Opus 5.5, in der Claude-Code-Desktop-App, am 01.12.2026.
- **Umfang der Unterstützung:**
  - Lesen der vorhandenen Skripte und Berichte.
  - Vorschlag des Designs (Auswahlregeln, Zufallsreferenz, Einzel-Einfluss).
  - Programmierung der Skripte `31_ausreisser_01` und `02` und Ausführen der Rechnungen.
  - Entwurf der Abbildungen und dieses Berichts einschließlich der Interpretation.
- **Datenverarbeitung:** Alle Rechnungen liefen **lokal** in R. Die Rohdatendateien wurden nicht an den KI-Dienst übertragen. Der KI-Assistent hat nur aggregierte Ausgaben der lokalen Rechnungen gelesen (Kennzahlen, Teststatistiken, wöchentliche Fallzahlen einzelner Kreise, Abbildungen).
- **Verantwortung:** Die fachliche Bewertung und die Modellentscheidung liegen bei der Projektgruppe.
