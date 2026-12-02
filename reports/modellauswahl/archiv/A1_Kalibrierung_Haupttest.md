# A1: Kalibrierung des Haupttests Kreistyp × Alter

> **Archiv (01.12.2026):** Diese Analyse liegt über dem Kursniveau und gehört nicht mehr zum Hauptteil. „A1“ bezeichnet hier das frühere Hauptmodell mit Kreis-Faktor (Ladung je Altersgruppe), heute **A1_Faktor**. Das aktuelle A1 hat einen zufälligen Achsenabschnitt je Kreis ([Gesamtbericht](../Modellauswahl_Gesamtbericht.md)). Pfade in diesem Dokument zeigen auf die Archivordner.

**Stand 01.12.2026** · Teilprojekt „Modellauswahl“ · A1 bleibt ein Modellvorschlag; die Modellentscheidung trifft die Projektgruppe. Alle alters- und wellenspezifischen Tests in diesem Dokument sind **explorativ**.

> **Bezug:** [`A1_Simulationsbasierte_Residualdiagnostik.md`](A1_Simulationsbasierte_Residualdiagnostik.md), 9.2 Punkt 2, und [`Modellauswahl_Gesamtbericht.md`](Modellauswahl_Gesamtbericht_ausfuehrlich_2026-12-01.md), Abschnitte 0.4 („Kalibrierung des Haupttests bei dieser Restkorrelation: offen“), 11.1 und 15 Punkt 2. Der Gesamtbericht wurde in diesem Task **nicht** geändert.

## Kurzfassung

| Frage | Ergebnis | Abschnitt |
|---|---|---|
| Rechnung in Ordnung? | Alle 2.080 Replikationen konvergiert (1.600 unter Wahrheit Rang 2, 480 unter Wahrheit A1). Der robuste Test war überall berechenbar. A1 und Rang 2 auf den echten Daten exakt reproduziert | 3.1 |
| Hält der bisherige Test sein Niveau, wenn A1 richtig ist? | annähernd: 7,1 % Ablehnungen statt 5 % (95-%-Intervall 5,1–9,7 %) | 3.2 |
| … wenn die Daten aus Rang 2 stammen (A1 fehlspezifiziert)? | **leicht zu liberal:** 9,3 % statt 5 % (8,0–10,8 %); bei nominal 1 % sind es 3,1 %. Über 8 Wellen mit Holm verwirft der Test in 15,5 % der Fälle mindestens eine wahre H0 (Soll: höchstens 5 %) | 3.2 |
| Liegt es an zu kleinen Standardfehlern? | **nein.** Die modellbasierten SE passen im Mittel (empirische SD ÷ SE 0,95–1,12). Die Kovarianz verteilt die Streuung aber falsch auf die 18 Kontraste. Die Teststatistik hat deshalb das richtige Mittel und zu schwere Ränder: wie 1,34 × χ² mit df 14 statt χ² mit df 18 | 3.3 |
| Hilft der cluster-robuste Test? | **nicht ohne Kalibrierung.** Er lehnt unter beiden Wahrheiten noch häufiger ab (13,3 % bzw. 12,2 %). Mit 400 Kreisen und 167 Parametern ist der Sandwich-Schätzer zu ungenau | 3.4 |
| Was bleibt auf den echten Daten? | **W3–W6** sind unter allen 9 kalibrierten Varianten signifikant (Holm-p höchstens 0,013). **W2** nur in 3 von 9 (Holm-p 0,012–0,19). **W8** nur in 1 von 9 (0,034–0,13). W1 und W7 in keiner | 3.5 |
| Wie gut trifft die Rang-2-Wahrheit die Daten? | besser als A1, aber nicht vollständig: 68 von 168 beobachteten Residualkorrelationen liegen außerhalb der Rang-2-Referenz (unter A1: 129) | 3.6 |

**Für die Gruppe:** Die Kernaussage „der Kreistyp-Effekt unterscheidet sich zwischen den Altersgruppen“ ist in **W3–W6** gegen die Fehlkalibrierung robust. In **W2** und **W8** war sie bisher signifikant (Holm 0,008 bzw. 0,040). Nach der Kalibrierung ist sie dort nur noch ein Hinweis und nicht gesichert. Die nominalen p-Werte des Haupttests sind etwas zu klein; sie sollten nicht ohne diesen Hinweis berichtet werden.

---

## 1. Fragestellung

Nach A1 korrelieren die Residuen benachbarter Altersgruppen eines Kreises stärker, als A1 selbst erzeugt: 126 von 168 Residualkorrelationen (21 Paare × 8 Wellen) liegen außerhalb der Simulationsreferenz von A1 (Task 01). A1 hat nur einen Kreis-Faktor und bildet diese Abhängigkeit nicht vollständig ab. Der Haupttest des Projekts ist ein Wald-Test mit modellbasierter Kovarianz. Er setzt voraus, dass das Modell die Abhängigkeit richtig beschreibt.

**Zentrale Fragen:**

1. Hält der Wald-Test „Kreistyp-Effekt in allen Altersgruppen gleich“ (df 18 je Welle, Holm über 8 Wellen) sein Niveau, wenn A1 fehlspezifiziert ist?
2. Sind die modellbasierten Standardfehler der Kreistyp-Koeffizienten verzerrt?
3. Ist ein cluster-robuster Test (Sandwich, Cluster = Kreis) die bessere Wahl?
4. Welche Wellen bleiben nach einer Kalibrierung signifikant?

## 2. Methode

### 2.1 Haupttest

A1 wird je Welle exakt wie in [`22_main_model_tmb.R`](../../../Scripts/modellauswahl/archiv/22_a1faktor_model_tmb.R) angepasst:

```
cases ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + rr(0 + grp | ags, d = 1) + offset(log Bevölkerung)
Familie NB2, dispformula ~ 0 + grp (θ je Altersgruppe), ML (Laplace), Randregel θ ≤ 10⁴
```

Der Haupttest prüft je Welle die 18 Kontraste „Altersgruppe a minus 0–5“ für die drei Kreistypen T2–T4 (gegen die Großstadt) gemeinsam mit einem Wald-Test (χ², df 18). Danach folgt die Holm-Korrektur über die 8 Wellen.

### 2.2 Zwei Wahrheiten unter H0

Simuliert wird aus einem an die echten Daten angepassten Modell. Die 21 Kreistyp-Koeffizienten je Welle werden dabei durch ihr ungewichtetes Mittel über die sieben Altersgruppen ersetzt. Das Niveau des Kreistyp-Effekts bleibt erhalten, es gibt aber kein Altersmuster, und H0 gilt exakt. Alles andere (Bundesland, Kovariaten, Offset, θ je Altersgruppe, Kovarianz des Kreis-Effekts) bleibt wie geschätzt.

| Wahrheit | Simuliert aus | A1 ist dann | Replikationen je Welle |
|---|---|---|---|
| **R2H0** | Rang 2 (A1 mit zwei Kreis-Faktoren, [`25_rank2_tmb.R`](../../../Scripts/modellauswahl/archiv/25_rank2_tmb.R)) mit dem dort gewählten Startwert | **fehlspezifiziert** (ein statt zwei Faktoren), wie vermutlich bei den echten Daten | 200 |
| **A1H0** | A1 selbst | richtig spezifiziert (Kontrolle) | 60 |

Rang 2 ist der naheliegende Kandidat für die Wahrheit: Sein AIC ist in allen Wellen deutlich besser (Gesamtbericht 11.5), und es lässt eine reichere Abhängigkeit zwischen den Altersgruppen zu. Wie weit Rang 2 die beobachtete Abhängigkeit trifft, prüft 3.6.

### 2.3 Ablauf je Replikation

1. Seed = 20261201 (R2H0) bzw. 30261201 (A1H0) + 100.000 × Nummer der Welle + r.
2. Kreis-Effekte ~ N(0, L Lᵀ) mit der geschätzten Ladungsmatrix L (7 × Rang), Fallzahlen ~ NB2.
3. A1 vollständig neu anpassen, mit derselben Randregel wie in 22.
4. Wald-Test des Haupttests mit zwei Kovarianzen:
   - **modellbasiert** (bisher): Inverse der Hessematrix.
   - **cluster-robust:** Sandwich V·(Σₖ sₖsₖᵀ)·V · K/(K−1), wobei sₖ der Gradient der Laplace-Loglikelihood von Kreis k für alle 167 geschätzten Parameter ist (`glmmTMB:::estfun.glmmTMB`, K = 400 Kreise). Die Kreise sind im Modell unabhängig, weil die Zufallseffekte nur je Kreis wirken.
5. Gespeichert werden die 21 Kreistyp-Koeffizienten, ihre SE, beide Teststatistiken und die 21 Residualkorrelationen.

### 2.4 Kalibrierte p-Werte für die echten Daten

Unter der Rang-2-Wahrheit gibt es drei Verfahren:

- **empirisch:** Rang der beobachteten Statistik unter den 200 simulierten, (1 + #{χ²ₛᵢₘ ≥ χ²ₒᵦₛ}) / 201. Das kleinste mögliche p ist 0,005.
- **skalierte χ²:** c · χ² mit ν Freiheitsgraden, wobei c und ν so gewählt sind, dass Mittel und Varianz der simulierten Statistik getroffen werden: c = Var/(2·Mittel), ν = 2·Mittel²/Var.
- **Simulationskovarianz (Hotelling):** Kontraste der echten Daten mit der Kovarianz Ŝ der simulierten Kontraste statt der modellbasierten. Die Statistik ist (n − q)/(q(n − 1)) · T² ~ F(q, n − q) mit q = 18 und n = 200.

Zur **Empfindlichkeit** wird die skalierte χ² für beide Statistiken (modellbasiert, robust) unter beiden Wahrheiten berechnet, je Welle und mit Faktor und df über alle 8 Wellen gepoolt. Zusammen mit Hotelling sind das 9 kalibrierte Varianten (Abbildung 2).

## 3. Ergebnisse

### 3.1 Konvergenz und Reproduktion

- **Echte Daten:** Die Wald-Statistik von A1 stimmt mit [`main_tests.csv`](../../../results/modellauswahl/archiv/tables/a1faktor_tests.csv) überein. Die Loglikelihood von Rang 2 stimmt mit [`rank2_starts.csv`](../../../results/modellauswahl/archiv/tables/rank2_starts.csv) auf 10⁻³ überein. Für die robuste Kovarianz wird geprüft, dass die verwendete Kovarianz der geschätzten Parameter im Block der festen Effekte mit `vcov()` von `glmmTMB` übereinstimmt (Abweichung < 10⁻¹⁰) und dass Scores und Parameter dieselbe Reihenfolge haben.
- **Simulation:** Alle 2.080 Neuanpassungen sind konvergiert und haben eine positiv definite Hessematrix. Die robuste Kovarianz war in allen Fällen ohne Warnung berechenbar.
- **Randregel θ ≤ 10⁴:** Sie greift wie bei den echten Daten vor allem in W4–W6: unter R2H0 dort in 195–200 von 200 Replikationen, in den übrigen Wellen in 0–27; unter A1H0 in 0–39 von 60. Die Ablehnungsrate unterscheidet sich zwischen Replikationen mit und ohne Randregel nicht (R2H0: 9,4 % gegen 9,3 %).

### 3.2 Fehler 1. Art

![Ablehnungsrate unter H0](../../../results/modellauswahl/archiv/figures/fig39_a1_kalib_fehler1.png)

*Abbildung 1 ([`fig39_a1_kalib_fehler1.png`](../../../results/modellauswahl/archiv/figures/fig39_a1_kalib_fehler1.png)): Anteil p < 0,05 unter H0 je Welle mit 95-%-Intervall (Wilson). Gestrichelt: nominal 5 %.*

| Wahrheit | Test | n | p < 0,05 | 95-%-Intervall | p < 0,01 | Mittel χ² / 18 | Holm-FWER (8 Wellen) |
|---|---|---|---|---|---|---|---|
| A1 | modellbasiert | 480 | **7,1 %** | 5,1–9,7 % | 0,8 % | 1,06 | 5,0 % |
| A1 | robust | 480 | 13,3 % | 10,6–16,7 % | 2,1 % | 1,13 | 10,0 % |
| Rang 2 | modellbasiert | 1.600 | **9,3 %** | 8,0–10,8 % | 3,1 % | 1,05 | 15,5 % |
| Rang 2 | robust | 1.600 | 12,2 % | 10,7–13,9 % | 4,5 % | 1,15 | 23,0 % |

Quelle: [`a1kal_fehler1.csv`](../../../results/modellauswahl/archiv/tables/a1kal_fehler1.csv). Holm-FWER ist der Anteil der Replikationen r, in denen mindestens eine der 8 Wellen nach Holm p < 0,05 hat (60 bzw. 200 „Studien“).

- **Wahrheit A1:** Der modellbasierte Test ist annähernd kalibriert; das Intervall berührt 5 %. Die Werte je Welle (3–13 %) streuen bei 60 Replikationen stark und sind einzeln nicht aussagekräftig.
- **Wahrheit Rang 2:** Der Test lehnt in allen Wellen zu oft ab (7–13 %). Am stärksten ist das in W2 und W4 (je 13 %), den Wellen mit dem größten Varianzfaktor der Statistik (1,52 bzw. 1,61; 3.3). Im oberen Rand ist der Fehler größer: bei nominal 1 % das Dreifache.
- Bezogen auf die Aussage „mindestens eine Welle signifikant“ liegt der familienweise Fehler bei 15,5 % statt höchstens 5 %.

### 3.3 Standardfehler und Ursache der schweren Ränder

**Die Standardfehler sind nicht das Problem.** Das Verhältnis aus empirischer SD der Kreistyp-Koeffizienten über die Replikationen und modellbasiertem SE liegt nahe 1 ([`a1kal_se_zusammenfassung.csv`](../../../results/modellauswahl/archiv/tables/a1kal_se_zusammenfassung.csv)):

| Wahrheit | Koeffizienten (Median je Welle) | 18 Kontraste (Median je Welle) | größte mittlere Verzerrung eines Kontrasts |
|---|---|---|---|
| A1 | 0,91–1,04 | 0,90–1,09 | 0,04 (log-IRR) |
| Rang 2 | 1,00–1,07 | 0,95–1,12 | 0,03 |

Auf den echten Daten ist der robuste SE im Median 0,94- bis 1,14-mal so groß wie der modellbasierte. Auch das spricht nicht für systematisch zu kleine SE.

**Die Streuung ist falsch verteilt.** Die modellbasierte Kovarianz V der 18 Kontraste trifft die Gesamtgröße der Streuung, verteilt sie aber nicht richtig auf die einzelnen Richtungen. Das zeigen die Eigenwerte λ von V⁻¹Ŝ, wobei Ŝ die Kovarianz der simulierten Kontraste ist ([`a1kal_eigenwerte.csv`](../../../results/modellauswahl/archiv/tables/a1kal_eigenwerte.csv)):

- Die Summe der λ ist der Erwartungswert der Wald-Statistik. Unter Rang 2 liegt sie bei 17,2–19,4, also nahe dem Sollwert 18. Das Mittel der Statistik stimmt deshalb.
- Einzeln liegen die λ unter Rang 2 zwischen 0,22 und 2,77. Allein aus Simulationsrauschen wären bei 200 Replikationen etwa 0,49–1,69 zu erwarten (Marchenko-Pastur). In einigen Kontrast-Richtungen ist die tatsächliche Streuung also bis zu 2,8-mal so groß wie die modellbasierte, in anderen kleiner.
- Eine solche Streuung der λ macht aus χ²₁₈ eine Verteilung mit gleichem Mittel und größerer Varianz. Nach den Eigenwerten ist der Faktor c = Σλ²/Σλ = 1,24–1,55 (Rauschanteil etwa 0,09). Aus den Momenten der simulierten Statistik ergibt sich 1,17–1,61, gepoolt **1,34 mit df 14,1**.
- Unter der A1-Wahrheit entsprechen die λ (0,20–2,41) und c (1,20–1,46) dem, was 60 Replikationen allein durch Rauschen erzeugen (0,20–2,40; c ≈ 1,30). Mit richtig spezifiziertem Modell gibt es also keinen erkennbaren Fehler.

Inhaltlich heißt das: Mit nur einem Kreis-Faktor unterschätzt A1, wie stark bestimmte Kombinationen von Altersgruppen innerhalb eines Kreises gemeinsam schwanken. Gerade die Kontraste zwischen benachbarten Altersgruppen, die stärker korrelieren als A1 annimmt, schwanken dadurch anders als vorhergesagt.

### 3.4 Cluster-robuster Test

Der Sandwich-Test lehnt unter beiden Wahrheiten **häufiger** ab als der modellbasierte (Tabelle in 3.2), auch wenn A1 richtig ist. Grund ist die Zahl der Cluster: 400 Kreise schätzen eine Kovarianz für 167 Parameter. Der Sandwich-Schätzer ist zwar konsistent, bei dieser Zahl aber ungenau und im Mittel zu klein. Kleinstichproben-Korrekturen (z. B. Mancl–DeRouen) sind in `glmmTMB` nicht eingebaut.

Ohne Kalibrierung ist der robuste Test hier deshalb **kein** sicherer Ersatz. Kalibriert (Faktor 1,18–1,28, df 16–17) dient er in 3.5 als zweite Statistik, die weniger von der Kovarianzstruktur des Modells abhängt.

### 3.5 Kalibrierte p-Werte auf den echten Daten

![Haupttest bisher und kalibriert](../../../results/modellauswahl/archiv/figures/fig40_a1_kalib_p_beobachtet.png)

*Abbildung 2 ([`fig40_a1_kalib_p_beobachtet.png`](../../../results/modellauswahl/archiv/figures/fig40_a1_kalib_p_beobachtet.png)): Holm-p je Welle, bisher (blau) und nach Kalibrierung (grün; 9 Varianten, Balken = Spannweite). Gestrichelt: 0,05.*

Holm-p über 8 Wellen ([`a1kal_p_kalibriert.csv`](../../../results/modellauswahl/archiv/tables/a1kal_p_kalibriert.csv), [`a1kal_p_empfindlichkeit.csv`](../../../results/modellauswahl/archiv/tables/a1kal_p_empfindlichkeit.csv), [`a1kal_p_spannweite.csv`](../../../results/modellauswahl/archiv/tables/a1kal_p_spannweite.csv)):

| Welle | bisher (χ², df 18) | robust, unkalibriert | kalibriert unter Rang 2: skalierte χ² | kalibriert unter Rang 2: Hotelling | Spannweite der 9 kalibrierten Varianten | davon < 0,05 |
|---|---|---|---|---|---|---|
| W1 | 0,72 | 0,33 | 0,70 | 0,60 | 0,44–0,83 | 0 / 9 |
| W2 | **0,008** | 0,029 | 0,066 | 0,19 | 0,012–0,19 | 3 / 9 |
| W3 | **2,5·10⁻⁷** | 1,6·10⁻⁴ | 6,9·10⁻⁶ | 4,7·10⁻⁴ | 8,5·10⁻⁷ – 0,005 | **9 / 9** |
| W4 | **4,3·10⁻⁵** | 5,7·10⁻⁵ | 0,003 | 4,7·10⁻⁴ | 2,0·10⁻⁵ – 0,005 | **9 / 9** |
| W5 | **0,002** | 2,1·10⁻⁵ | 0,005 | 4,2·10⁻⁴ | 2,7·10⁻⁴ – 0,013 | **9 / 9** |
| W6 | **3,7·10⁻¹¹** | 3,0·10⁻¹² | 5,6·10⁻⁹ | 1,2·10⁻⁸ | 3,9·10⁻¹² – 2,3·10⁻⁸ | **9 / 9** |
| W7 | 0,11 | 0,080 | 0,20 | 0,19 | 0,12–0,22 | 0 / 9 |
| W8 | **0,040** | 0,029 | 0,066 | 0,063 | 0,034–0,13 | 1 / 9 |

- **W3–W6:** Unter allen 9 Varianten bleiben sie signifikant, mit großem Abstand zu 0,05. Die Kalibrierung macht die p-Werte um 1–3 Größenordnungen größer, ändert die Entscheidung aber nicht.
- **W2:** Signifikant nur mit der modellbasierten Statistik unter der A1-Wahrheit oder mit gepoolter Skalierung unter Rang 2 (Holm 0,012–0,033). Unter Rang 2 je Welle (0,066), mit Hotelling (0,19) und mit allen robusten Varianten (0,08–0,16) ist W2 nicht signifikant. W2 hat nach W4 den größten Kalibrierungsfaktor (1,52).
- **W8:** Signifikant nur in einer Variante (modellbasiert, A1-Wahrheit, 0,034), sonst 0,06–0,13.
- **W1, W7:** in keiner Variante signifikant, wie bisher.
- Das empirische p (Rang unter 200 Simulationen) kann nicht kleiner als 0,005 werden. Nach Holm ist es deshalb für W3–W6 auf 0,04 begrenzt. Für diese Wellen trennen nur die beiden anderen Verfahren. Für W2 (Holm 0,06) und W8 (0,10) stützt es das Ergebnis der skalierten χ².

**Rang 2 als Modell:** Wird der Haupttest mit Rang 2 statt A1 gerechnet ([`a1kal_beobachtet.csv`](../../../results/modellauswahl/archiv/tables/a1kal_beobachtet.csv)), ergibt sich dasselbe Bild. W3–W6 sind deutlich signifikant (Holm ≤ 0,002). W2 ist nicht signifikant (0,12), W8 knapp signifikant (0,024). Wenn Rang 2 das richtige Modell ist, lehnt sein Test in 6,9 % der Fälle ab; Rang 2 ist auf den echten Daten aber selbst nicht vollständig richtig spezifiziert ([`Rang2_Simulationsreferenz.md`](Rang2_Simulationsreferenz.md)).

### 3.6 Wie gut trifft die Rang-2-Wahrheit die Daten?

Die Kalibrierung unter R2H0 gilt nur so weit, wie Rang 2 die Abhängigkeit der echten Daten beschreibt. Als Prüfung wird die Korrelation der bedingten Pearson-Residuen von A1 auf den echten Daten mit der Verteilung derselben Kennzahl in den Replikationen verglichen ([`a1kal_residkor.csv`](../../../results/modellauswahl/archiv/tables/a1kal_residkor.csv)):

| Referenz | außerhalb des 95-%-Bereichs (von 168) | davon benachbarte Altersgruppen (von 48) |
|---|---|---|
| Wahrheit A1 | 129 | 39 |
| Wahrheit Rang 2 | **68** | **20** |

- **Was Rang 2 reproduziert:** 60–69 mit 70–79 in W4–W8 (z. B. W6: beobachtet 0,62, Rang-2-Median 0,61), 70–79 mit 80+ in W1, W4, W6–W8 sowie 0–5 mit 6–17 in W2 und W3 (0,71 gegen 0,74; 0,61 gegen 0,61).
- **Was Rang 2 nicht reproduziert:** 0–5 mit 6–17 in W1 und W4–W8 (beobachtet 0,24–0,53, Rang-2-Median −0,08 bis 0,11) und 70–79 mit 80+ in W2, W3 und W5 (0,41–0,63 gegen 0,10–0,23).
- Die tatsächliche Abhängigkeit ist also reicher als Rang 2: Kinder und Hochbetagte bilden je einen eigenen Block, der in manchen Wellen hinzukommt. Ob die Fehlkalibrierung unter der echten Struktur größer oder kleiner ist als unter Rang 2, lässt sich daraus nicht ableiten. Dass W3–W6 auch unter der A1-Wahrheit und mit der robusten Statistik signifikant bleiben, spricht aber dafür, dass ihr Ergebnis nicht an dieser Annahme hängt.

## 4. Folgerungen für die Gruppe

1. **Kernaussage gesichert für W3–W6.** Der Unterschied des Kreistyp-Effekts zwischen den Altersgruppen bleibt dort unter allen Kalibrierungen signifikant. In Task 02 waren W2–W6 gegen alle Confounder-Sätze robust. W2 ist damit die einzige Welle, die dort stabil war, hier aber unsicher wird.
2. **W2 und W8 abschwächen.** Bisher waren sie nach Holm signifikant (0,008 bzw. 0,040). Nach Kalibrierung sind sie es nur in 3 bzw. 1 von 9 Varianten. Vorschlag für die Formulierung: „deutlich in W3–W6, Hinweise in W2 und W8“.
3. **Nominale p-Werte mit Hinweis berichten.** Der modellbasierte Wald-Test ist bei der beobachteten Restabhängigkeit etwa doppelt so liberal wie nominal (9 % statt 5 %). Wer einzelne p-Werte berichtet, sollte die kalibrierten danebenstellen oder diesen Hinweis geben.
4. **Robuste SE sind hier keine einfache Lösung.** Mit 400 Kreisen ist der Sandwich-Test selbst zu liberal.
5. **Für die Modellwahl:** Das Ergebnis spricht nicht gegen A1 als Arbeitsmodell. Es zeigt aber, dass die Restabhängigkeit zwischen den Altersgruppen Folgen für die Inferenz hat. Ein reicheres Modell für den Kreis-Effekt würde das Problem an der Quelle angehen. Rang 2 reicht dafür nicht ganz aus ([`Rang2_Simulationsreferenz.md`](Rang2_Simulationsreferenz.md)); nötig wären drei Faktoren oder eine unstrukturierte Kovarianz.

## 5. Einschränkungen

- **Wahrheit nur näherungsweise:** Rang 2 reproduziert etwa die Hälfte der auffälligen Residualkorrelationen (3.6). Die Kalibrierung ist eine Empfindlichkeitsanalyse unter zwei plausiblen Wahrheiten und kein exakter Test.
- **Replikationen:** 200 je Welle unter Rang 2 und 60 unter A1, aus Zeitgründen. Die Ablehnungsraten je Welle haben breite Intervalle (Abbildung 1); belastbar sind die gepoolten Werte. Faktor und df der skalierten χ² sind je Welle unsicher. Deshalb gibt es zusätzlich die gepoolte Variante; die Spannweite in Abbildung 2 enthält beide.
- **Nur die Größe des Tests, nicht seine Güte:** Wie gut der Test einen echten Altersunterschied erkennt, ist nicht untersucht.
- **H0 ohne Altersmuster, Niveau wie geschätzt:** Andere H0-Wahrheiten (z. B. mit anderem Niveau) sind nicht gerechnet. Das Niveau beeinflusst den Test kaum, weil er nur Differenzen zwischen Altersgruppen prüft.
- **Wellen als unabhängig behandelt:** Die Holm-FWER nimmt unabhängige Wellen an (eigene Replikationen je Welle). Bei den echten Daten sind es dieselben 400 Kreise, die Wellen also nicht unabhängig.
- **Laplace-Näherung:** Scores und Kovarianz beruhen auf der Laplace-Näherung von `glmmTMB`, wie alle Ergebnisse von A1.

## 6. Reproduzierbarkeit

| Skript | Inhalt | Laufzeit (macOS, aarch64, 10 Kerne) |
|---|---|---|
| [`29_kalib_00_funs.R`](../../../Scripts/modellauswahl/archiv/29_kalib_00_funs.R) | gemeinsame Funktionen: Rang-2-Anpassung wie 25, Wald-Test, cluster-robuste Kovarianz, Wahrheit unter H0, Simulation, Residualkorrelationen (wird von 01 und 02 geladen) | – |
| [`29_kalib_01_sim.R`](../../../Scripts/modellauswahl/archiv/29_kalib_01_sim.R) | Setup (echte Daten, Wahrheiten) und Replikationen; fortsetzbar | ca. 3 h mit 9 Kernen (je Replikation 30–57 s, W4–W6 am längsten) |
| [`29_kalib_02_auswertung.R`](../../../Scripts/modellauswahl/archiv/29_kalib_02_auswertung.R) | Tabellen, Eigenwerte, kalibrierte p-Werte, fig39 und fig40 | ca. 30 s |

```bash
KAL_TRUTHS=R2H0,A1H0 KAL_B=200,60 KAL_CORES=9 KAL_CHUNK=27 Rscript Scripts/modellauswahl/archiv/29_kalib_01_sim.R
```

```bash
LANG=de_DE.UTF-8 Rscript Scripts/modellauswahl/archiv/29_kalib_02_auswertung.R
```

**Einstellungen für 01:**
- `KAL_TRUTHS`: Standard `R2H0,A1H0`.
- `KAL_B`: Replikationen je Welle, eine Zahl oder je Wahrheit; Standard `200,100`. In diesem Bericht wurde `200,60` verwendet.
- `KAL_CORES`, `KAL_WAVES`, `KAL_CHUNK`: Kerne, Teilmenge der Wellen, Größe der Pakete.
- `KAL_ROBUST`: `1` = robuster Test auch in den Replikationen.

Ein erneuter Aufruf mit größerem `KAL_B` rechnet nur die fehlenden Replikationen. Weil jede Replikation ihren eigenen Seed hat, sind die Ergebnisse unabhängig von der Zahl der Kerne reproduzierbar. Das Auswertungsskript bricht ohne UTF-8-Locale ab. Die Skripte sind **nicht** in `run_all.R` eingetragen.

**Erzeugte Dateien:**

- **Abbildungen** (`results/modellauswahl/figures/`): `fig39_a1_kalib_fehler1.png`, `fig40_a1_kalib_p_beobachtet.png`.
- **Tabellen** (`results/modellauswahl/tables/`, Präfix `a1kal_`): `beobachtet`, `konvergenz`, `fehler1`, `se`, `se_zusammenfassung`, `eigenwerte`, `p_kalibriert`, `p_empfindlichkeit`, `p_spannweite`, `residkor`.
- **Objekte** (`data_processed/modellauswahl/archiv/kalib/`, 1,7 MB):
  - `setup.rds`: Wahrheiten mit linearem Prädiktor je Kreis × Altersgruppe, Ladungen und θ; Tests auf den echten Daten.
  - `sim/sim_<Wahrheit>_<Welle>.rds`: je Replikation Koeffizienten, SE, Teststatistiken, Residualkorrelationen.
  - Die Objekte enthalten keine Fallzahlen.

**Paketversionen:** R 4.5.1 (aarch64-apple-darwin20) · glmmTMB 1.1.15.2 (Hinweis beim Laden: „unter R 4.5.2 erstellt“) · TMB 1.9.25 · data.table 1.17.8 · ggplot2 4.0.1 · ragg 1.5.2 · scales 1.4.0 · parallel (Basis-R, `mclapply`).

### KI-Unterstützung (Dokumentation nach den LMU-Hinweisen)

- **Werkzeug:** Claude (Anthropic), Modell Claude Opus 5.5, in der Claude-Code-Desktop-App, am 01.12.2026.
- **Umfang der Unterstützung:**
  - Lesen der vorhandenen Skripte und Berichte.
  - Vorschlag des Designs: zwei Wahrheiten, robuster Test, Kalibrierungsverfahren.
  - Programmierung der Skripte `29_kalib_00` bis `02` und Ausführen der Rechnungen.
  - Entwurf der Abbildungen und dieses Berichts einschließlich der Interpretation.
- **Datenverarbeitung:** Alle Rechnungen liefen **lokal** in R. Die Rohdatendateien wurden nicht an den KI-Dienst übertragen. Der KI-Assistent hat nur aggregierte Ausgaben der lokalen Rechnungen gelesen (Teststatistiken, Koeffizienten, Kennzahlen).
- **Verantwortung:** Die fachliche Bewertung und die Modellentscheidung liegen bei der Projektgruppe.
