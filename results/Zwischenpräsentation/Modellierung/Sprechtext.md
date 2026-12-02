# Sprechtext · Modellteil A1

Vortrag zu den sechs Folien des Modellteils (`Modellierung.html`, Folie 1–6), etwa 4:25 Minuten.

Fragen nach dem Vortrag: `Rueckfragen.md`.

## 1 · Modell A1 erklärt die Fälle je Kreis und Altersgruppe – ein Modell je Welle

*≈ 45 s*

Für jede Welle schätzen wir ein eigenes Modell mit 2.800 Beobachtungen. Der Index $k$ steht für den Kreis, $a$ für die Altersgruppe. Die Zielgröße $Y_{ka}$ sind die gemeldeten Fälle.

Die Bevölkerung geht als Offset ein. Im roten Term stehen die Kreistyp-Koeffizienten $\boldsymbol{\beta}_ {1a}$ für Altersgruppe $a$, mit der Großstadt als Referenz. Bundesland und drei weitere Strukturmerkmale berücksichtigen wir ebenfalls je Altersgruppe.

## 2 · Fallzahlen als Inzidenz modellieren und Überdispersion zulassen

*≈ 40 s*

Der Offset setzt die Fallzahlen ins Verhältnis zur Bevölkerung. München hat in Welle 5 bei den Kleinkindern über zehnmal so viele Fälle wie Eichsfeld. Bezogen auf 100.000 Einwohner liegt Eichsfeld höher.

Zweiter Schritt: Die Fälle streuen viel stärker, als Poisson erlaubt. Die Pearson-Dispersion liegt im Median bei 28 statt bei 1. Mit der negativ-binomialen Verteilung sinkt sie auf 1,1. Sonst wären die Standardfehler etwa fünfmal zu klein.

## 3 · Jede Altersgruppe bekommt ihren eigenen Kreistyp-Effekt

*≈ 50 s*

Jede Altersgruppe bekommt ihre eigenen drei Kreistyp-Koeffizienten $\boldsymbol{\beta}_ {1a}$. In der Tabelle steht das IRR, also die Inzidenz im jeweiligen Kreistyp geteilt durch die Inzidenz in der Großstadt, jeweils in derselben Altersgruppe. In Welle 5 liegen die 0- bis 5-Jährigen in dünn besiedelten Kreisen rund 10 % unter der Großstadt, die Menschen ab 80 Jahren rund 15 % darüber. Die Richtung ist Land durch Großstadt.

Vierter Schritt: Wir adjustieren für Bundesland und drei Strukturmerkmale, jeweils altersspezifisch. Das ist nötig: Im Lehrbeispiel schrumpft der Stadt–Land-Effekt von plus 18 auf plus 8 Prozent.

## 4 · Ein Kreis-Intercept verbindet die Altersgruppen

*≈ 45 s*

Ein Kreis mit vielen Ausbrüchen liegt oft in mehreren Altersgruppen über dem Erwarteten. Das bildet der zufällige Achsenabschnitt $\gamma_k$ ab. Alle sieben Altersgruppen eines Kreises teilen sich diesen Wert.

Jede Altersgruppe hat einen eigenen Dispersionsparameter $\theta_a$. In W5 sinkt die Pearson-Dispersion der 0- bis 5-Jährigen gegenüber dem Vorgängermodell von 3,41 auf rund 1,00. Unten steht das vollständige Modell.

## 5 · In W3–W6 hängt der Stadt–Land-Unterschied am deutlichsten vom Alter ab

*≈ 55 s*

In der oberen Zeile steht der Haupttest je Welle. Der Likelihood-Ratio-Test prüft mit 18 Freiheitsgraden, ob alle Altersgruppen dieselben drei Kreistyp-Koeffizienten haben. Wir korrigieren über die acht Wellen nach Holm. Die Evidenz für Altersunterschiede ist in W3 bis W6 am stabilsten. W2 und W8 liefern in den Sensitivitätsanalysen weniger stabile Hinweise. In W1 und W7 liegt der korrigierte p-Wert über 0,05.

Darunter stehen die Effekte für dünn besiedelte Kreise. Blau steht für höhere Inzidenz als in der Großstadt. Bei Menschen ab 80 liegt sie in W2 und W3 um rund 30 % höher. Bei Kleinkindern liegt sie ab W5 niedriger, in W6 um 31 %.

## 6 · Fazit: Der Kreistyp-Zusammenhang ist moderat und hängt von Alter und Welle ab

*≈ 30 s*

Der Stadt–Land-Unterschied hängt vom Alter ab, am deutlichsten in W3 bis W6. Die Effekte sind meist moderat. Im Vergleich der acht Modelle verschiebt sich das Muster von höheren Werten auf dem Land bei Erwachsenen und Älteren hin zu niedrigeren Werten bei Kleinkindern.
