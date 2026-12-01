# Sprechtext · Modellteil A1

Vortrag zu den 6 Folien des Modellteils (`Modellierung.html`, Folie 1–6). Geplant ≈ 4:25 min, 527 Wörter (bei 130 Wörtern pro Minute 4,1 min).

Fragen nach dem Vortrag: `Rueckfragen.md`.

## 1 · Modell A1 erklärt die Fälle je Kreis und Altersgruppe – ein Modell je Welle

*≈ 45 s · 92 Wörter*

Nach der Beschreibung jetzt das Modell. Oben steht das ganze Modell A1: i ist der Kreis, j die Altersgruppe. Eine Beobachtung ist also ein Kreis in einer Altersgruppe, 2.800 je Welle, und für jede Welle schätzen wir ein eigenes Modell.

Zielgröße sind die gemeldeten Fälle, die Einwohnerzahl geht als Offset ein. Im Zentrum steht der rote Term Beta eins j: der Kreistyp-Effekt in Altersgruppe j, mit der Großstadt als Referenz. Bundesland und drei Strukturmerkmale sind Kontrollvariablen. Die Nummern rechts zeigen, in welchem der sechs Schritte ich jeden Teil gleich erkläre.

## 2 · Fallzahlen als Inzidenz modellieren und Überdispersion zulassen

*≈ 40 s · 84 Wörter*

Erster Schritt: Wir modellieren Fallzahlen. Damit große Kreise nicht automatisch mehr Fälle haben, steht die Bevölkerung als Offset im Modell, so wird die Inzidenz modelliert. München hat in Welle 5 bei den Kleinkindern über zehnmal so viele Fälle wie Eichsfeld, Eichsfeld aber die höhere Inzidenz.

Zweiter Schritt: Die Fälle streuen viel stärker, als Poisson erlaubt. Die Pearson-Dispersion liegt im Median bei 28 statt bei 1. Mit der negativ-binomialen Verteilung sinkt sie auf 1,1. Sonst wären die Standardfehler etwa fünfmal zu klein.

## 3 · Jede Altersgruppe bekommt ihren eigenen Kreistyp-Effekt

*≈ 50 s · 98 Wörter*

Dritter Schritt, der Kern der Forschungsfrage: Jede Altersgruppe bekommt ihren eigenen Kreistyp-Effekt Beta eins j. In der Tabelle steht er als IRR, das Inzidenzratenverhältnis: Inzidenz im Kreistyp geteilt durch Inzidenz in der Großstadt, in derselben Altersgruppe. In Welle 5 liegen die 0- bis 5-Jährigen in dünn besiedelten Kreisen 10 % unter der Großstadt, die über 80-Jährigen 15 % darüber. Achtung: Das ist Land durch Großstadt, der Kehrwert der Einführung.

Vierter Schritt: Wir adjustieren für Bundesland und drei Strukturmerkmale, jeweils altersspezifisch. Das ist nötig: Im Lehrbeispiel schrumpft der Stadt–Land-Effekt von plus 18 auf plus 8 Prozent.

## 4 · Kreis-Faktor und eigene Dispersion machen die Unsicherheit verlässlich

*≈ 45 s · 86 Wörter*

Fünfter Schritt: Die sieben Altersgruppen eines Kreises sind nicht unabhängig. Ein Kreis mit vielen Ausbrüchen liegt meist in mehreren Altersgruppen über dem Erwarteten. Das fängt der Kreis-Faktor Gamma i auf: ein Random Intercept je Kreis, der in jeder Altersgruppe mit eigenem Gewicht Lambda j wirkt. Erst damit können wir die Altersgruppen gemeinsam testen.

Sechstens bekommt jede Altersgruppe ihre eigene Dispersion. Mit einem gemeinsamen Wert war die Streuung bei Kleinkindern und Hochbetagten deutlich zu hoch, jetzt liegt sie nahe 1. Unten steht das vollständige Modell A1.

## 5 · In den Wellen 2 bis 6 hängt der Stadt–Land-Unterschied deutlich vom Alter ab

*≈ 55 s · 116 Wörter*

Das Ergebnis. In der oberen Zeile steht der Haupttest je Welle. Er prüft, ob der Kreistyp-Effekt Beta eins j in allen Altersgruppen gleich ist, über 18 Kontraste und mit Holm-Korrektur über die acht Wellen. In den Wellen 2 bis 6 wird das deutlich verworfen, in W8 nur knapp und abhängig von der Modellvariante, in W1 und W7 nicht.

Darunter die Effekte für dünn besiedelte Kreise, in denselben Farben wie in der Einführung: Blau heißt höhere Inzidenz als in der Großstadt. In W2 bis W5 liegen Erwachsene und Ältere auf dem Land höher, die über 80-Jährigen um etwa 30 Prozent. Die Kleinkinder liegen dagegen ab Welle 5 deutlich niedriger, in W6 um 31 Prozent.

## 6 · Fazit: Der Kreistyp-Zusammenhang ist moderat und hängt von Alter und Welle ab

*≈ 30 s · 51 Wörter*

Zusammengefasst: Der Stadt–Land-Unterschied hängt vom Alter ab, deutlich in den Wellen 2 bis 6. Die Effekte sind moderat, und es gibt keinen durchgängigen Gradienten von der Großstadt zum dünn besiedelten Kreis. Und das Muster wechselt: erst höhere Werte bei Erwachsenen und Älteren auf dem Land, später niedrigere bei Kleinkindern.
