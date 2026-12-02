# Strukturmerkmale in A1: Hauptmodell oder Sensitivität? (Stellungnahme)

Stand 02.12.2026. **Meinung und Vorschlag, keine Gruppenentscheidung.** Die Frage ist in der Gruppe offen; dieser Text soll die Entscheidung vorbereiten und die Rückfrage an die Betreuung konkret machen. Er ergänzt den [DAG-Entwurf](Kovariaten_DAG.md) um die neuen Rechnungen aus dem [Gesamtbericht](Modellauswahl_Gesamtbericht.md), Abschnitt 6. Gemeint sind SGB-II-Quote (Bürgergeld-Empfänger je 1.000 Einwohner), Anteil 65+ und Tourismus (Übernachtungen je Einwohner, log), alle Mittel 2020–2023 und z-standardisiert. Es kommen nur Methoden aus den Kursen vor.

## 1. Empfehlung

**Hauptmodell: Kreistyp × Altersgruppe plus Bundesland × Altersgruppe. Die drei Strukturmerkmale gehören in eine Sensitivitätsanalyse**, die das heutige A1 unverändert übernimmt.

Das ist ein Vorschlag, der auf einer fachlichen Annahme beruht (die drei Merkmale sind eher Folgen des Kreistyps als Störgrößen). Wenn die Betreuung die Annahme nicht teilt, bleibt A1 wie es ist. Beide Varianten sind bereits gerechnet, es geht also nur darum, welche die Hauptaussage trägt.

## 2. Was die beiden Varianten fragen

| | Frage | Adjustiert für |
|---|---|---|
| **A: Gesamtassoziation** | Wie unterscheidet sich die Inzidenz zwischen den Kreistypen **im selben Bundesland**, auch über das, was über Altersstruktur und soziale Lage läuft? | Bundesland |
| **B: nach Strukturmerkmalen** (heutiges A1) | Wie unterscheidet sie sich bei **gleicher** Altersstruktur, sozialer Lage und Tourismus? | Bundesland + SGB-II-Quote, Anteil 65+, Tourismus |

Die Fragestellung (Protokoll 29.10.2026) fragt nach dem **Zusammenhang mit dem Urbanisierungsgrad**. Das entspricht zunächst A. B beantwortet eine engere Frage und braucht stärkere Annahmen.

## 3. Was sich ändert, wenn die Merkmale fehlen

Alle Zahlen: A1 ohne die Strukturmerkmale gegen A1, gleiche Spezifikation (NB2, zufälliger Achsenabschnitt je Kreis, θ je Altersgruppe), 8 Wellen, 168 Kreistyp-Koeffizienten. Skript `Scripts/modellauswahl/32_a1_ohne_strukturmerkmale.R`, Tabellen `results/modellauswahl/tables/a1_ohne_strukturmerkmale_*.csv`.

**Der Haupttest ändert sich nicht in seiner Aussage.** Holm-p des Tests „Kreistyp-Effekt in allen Altersgruppen gleich“ (LR, 18 Freiheitsgrade):

| Welle | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| ohne Strukturmerkmale | 0,31 | 8,8·10⁻⁷ | 6,2·10⁻²⁹ | 1,9·10⁻²⁵ | 1,6·10⁻¹⁶ | 4,3·10⁻¹⁶ | 3,0·10⁻¹⁴ | 2,2·10⁻²¹ |
| A1 | 0,62 | 0,0044 | 3,1·10⁻⁸ | 1,1·10⁻⁴ | 0,0020 | 2,9·10⁻¹¹ | 0,097 | 0,025 |

In W3–W6 ist der Altersunterschied in beiden Varianten deutlich, in W1 in keiner. Ohne die Merkmale ist er zusätzlich in W2, W7 und W8 klar.

**Die Höhe der Effekte ändert sich deutlich.**

- Die 168 log-IRR korrelieren nur mit r = 0,58 ($k_1$: 0,15, $k_2$: 0,59, $k_3$: 0,72; $k_1$ hat die kleinsten Effekte: mittlerer |log-IRR| in A1 0,06, etwa so groß wie der mittlere Standardfehler 0,06; $k_2$ und $k_3$: 0,10 und 0,11).
- Mittlere absolute Differenz 0,086 (Median 0,083, Maximum 0,289), das sind etwa 9 % im IRR. Bei 68 % der Koeffizienten liegt die Differenz über 0,05. Die Differenzen haben keine einheitliche Richtung (mittlere Verschiebung je Typ zwischen −0,003 und 0,018).
- Bei 57 von 168 Koeffizienten liegt das IRR auf der anderen Seite von 1; bei 12 davon liegen beide Werte innerhalb von ±5 % um 1.
- Signifikant (unkorrigiert) sind 63 statt 56 Koeffizienten.
- Beispiel W5, $k_3$ gegen Großstadt ($k_0$): 0–5 Jahre 0,99 statt 0,90; 80+ 1,09 statt 1,15.

**Welches Merkmal bewirkt das?** Beispiel W6, 0–5 Jahre, $k_3$ (Skript `33_a1_kovariaten_zerlegung.R`, Tabellen `a1_kovariaten_zerlegung_w6*.csv`):

| Im Modell zusätzlich zu Bundesland | IRR |
|---|---:|
| nichts | 0,839 |
| SGB-II-Quote | 0,745 |
| Anteil 65+ | 0,818 |
| Tourismus | 0,849 |
| SGB-II + 65+ | 0,695 |
| SGB-II + Tourismus | 0,749 |
| 65+ + Tourismus | 0,825 |
| alle drei (A1) | 0,688 |

Von 0,839 bis 0,688 sind es 15,1 Prozentpunkte. Gemittelt über die sechs Reihenfolgen des Hinzufügens entfallen darauf **SGB-II-Quote 11,4, Anteil 65+ 4,0, Tourismus −0,3** (Gegenrichtung). Die SGB-II-Quote bewirkt also das meiste. Das gilt nur für diese Welle, Altersgruppe und diesen Kreistyp.

## 4. Gründe für die Empfehlung

1. **Passt zur Fragestellung.** Der Zusammenhang mit dem Urbanisierungsgrad ist die Frage; Altersstruktur, soziale Lage und Tourismus sind überwiegend Folgen des Kreistyps (dünn besiedelte Kreise haben eine ältere Bevölkerung, in Großstädten leben mehr Menschen mit Sozialleistungen, Touristen gibt es in Zentren). Wer sie hält, nimmt dem Kreistyp einen Teil des Effekts, den wir messen wollen.
2. **Das Bundesland ist der eine klare Störfaktor.** 48 % der östlichen, aber nur 20 % der westlichen Kreise sind dünn besiedelt, und die Länder unterscheiden sich in Maßnahmen und Testregeln. Es bleibt in beiden Varianten.
3. **Die Hauptaussage hängt nicht an der Wahl.** Der Altersunterschied des Kreistyp-Effekts bleibt in W3–W6 in beiden Varianten deutlich. Die Entscheidung betrifft die **Höhe** der Effekte, nicht die Hauptaussage. Dann sollte die einfachere Variante die Hauptaussage tragen.
4. **Einfacher und leichter zu erklären.** 133 statt 154 feste Koeffizienten je Welle (7 Achsenabschnitte, 21 Kreistyp, 105 Bundesland); ein Merkmal weniger, das erklärt und begründet werden muss. Die Wahl der drei Merkmale ist bisher inhaltlich nicht begründet.
5. **Der Zusatz bleibt sichtbar.** Als Sensitivität zeigt A1 mit den Merkmalen, dass die Aussage zum Altersunterschied bleibt, und zeigt, wie weit die Höhe der Effekte von Altersstruktur und sozialer Lage abhängt.

## 5. Was dagegen spricht

- **Die Einordnung „Mediator“ ist eine Annahme.** Kreistyp und Merkmale liegen nur als Querschnitt vor, es gibt keine zeitliche Ordnung. Man kann die SGB-II-Quote auch als Störgröße sehen (soziale Lage beeinflusst Wohnort und Kontakte zugleich). Dann gehört sie in das Hauptmodell. Das ist eine Frage für die Betreuung, nicht für die Daten.
- **Die Aussage ändert sich in der Höhe.** Mit r = 0,58 ist der Unterschied zwischen den Varianten nicht klein. Wer „den“ Stadt–Land-Effekt in einer Zahl nennen will, muss sagen, welche Variante gemeint ist.
- **Aufwand.** Alle bisherigen Folien und Tabellen des Berichts beruhen auf dem heutigen A1; ein Wechsel ändert die Zahlen (siehe Abschnitt 6).
- **Tourismus liefert wenig.** Das spricht dafür, ihn wegzulassen, ändert aber nichts an der Frage für SGB-II und 65+.
- **Die Strukturwerte sind Mittel 2020–2023** und enthalten Pandemiejahre; das gilt für die Variante mit den Merkmalen, nicht für die ohne.

## 6. Folgen, falls die Gruppe der Empfehlung folgt

1. In `Scripts/modellauswahl/22_main_model_tmb.R` die Terme `grp:(z_sgb2 + z_p65 + z_ltour)` aus `FIXED` und `F_MAIN_H0` entfernen (1–2 min Laufzeit); die heutige Spezifikation übernimmt Skript 32 als Gegenstück (dann als „mit Strukturmerkmalen“ umbenennen).
2. `main_*.csv`, Abbildungen (Skript 11) und Gesamtbericht, Abschnitte 3 bis 8 neu erzeugen oder nachziehen; die Sensitivität 3 dreht sich um.
3. Folien: Modellformel (Folie 8), Ergebnis (Folie 9) und die Sensitivitätsfolie (Folie 10) tauschen die Rollen. Der Schritt ④ „Adjustierung“ bleibt, nennt dann nur das Bundesland.
4. Die Skripte der Teamkollegen in `Scripts/Temporal_Autokorrelation`, `Scripts/Zeitliche_Aufloesung` und `Scripts/Modellvergleich` verwenden SGB-II-Merkmale (nach einer Textsuche, Modelle nicht geprüft); ob sie von der Änderung betroffen wären, müsste mit ihnen abgeklärt werden.

Wenn die Gruppe bei A1 bleibt, ändert sich nichts außer der Einordnung: Die Variante ohne die Merkmale wird als Sensitivität mit Zahlen im Bericht geführt (ist schon geschehen).

## 7. Fragen für die Betreuung

1. Welche Größe soll die Hauptaussage tragen: der Zusammenhang mit dem Kreistyp im selben Bundesland (A) oder bei gleicher Struktur (B)?
2. Sind SGB-II-Quote und Anteil 65+ Störgrößen oder Folgen des Kreistyps?
3. Reicht es, die jeweils andere Variante als Sensitivität mit Zahlen zu zeigen?

## 8. Grenzen dieser Stellungnahme

- Die Argumente zur Einordnung der Merkmale stammen aus dem DAG-Entwurf (Inferenz, Kovariaten_DAG.md) und sind fachliche Annahmen. Eine Rechnung kann sie nicht belegen oder widerlegen.
- Die Zerlegung auf die drei Merkmale gilt für eine Welle, eine Altersgruppe und einen Typ; sie beschreibt Modellveränderungen, keine Ursachen.
- Ökologische, beobachtende Daten: Aussagen über Kreise, nicht über Personen; keine kausale Deutung. Nicht gemessen: Testverhalten, Impfquote, Haushaltsgröße, Einkommen.
- Beide Varianten haben denselben Kreis-Effekt für alle Altersgruppen und keinen Raumeffekt; die Grenzen im Gesamtbericht, Abschnitt 8, gelten für beide.

## Quellen

| Inhalt | Datei |
|---|---|
| Vergleich ohne gegen mit, Haupttest, $k_3$-Tabelle | `results/modellauswahl/tables/a1_ohne_strukturmerkmale_*.csv`, Skript `32_a1_ohne_strukturmerkmale.R` |
| Zerlegung W6, 0–5 Jahre | `results/modellauswahl/tables/a1_kovariaten_zerlegung_w6*.csv`, Skript `33_a1_kovariaten_zerlegung.R` |
| Hauptmodell A1 | `results/modellauswahl/tables/main_*.csv`, Skript `22_main_model_tmb.R` |
| DAG, Einordnung der Merkmale | [Kovariaten_DAG.md](Kovariaten_DAG.md) |
| Gesamtbericht, Sensitivität 3 | [Modellauswahl_Gesamtbericht.md](Modellauswahl_Gesamtbericht.md), Abschnitt 6 |
