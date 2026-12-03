# Sprechtext · Modellteil A1

Zu den Modellfolien im Gruppen-Deck `results/Zwischenpräsentation/Zwischenpräsentation_final_neu.html` (Folien 10–21 = Abschnitt 1–12 hier + 9; Folie 22 = Anhang, nur bei Nachfrage). Zeitrahmen für den Modellteil: 8 Minuten. Die Zeiten pro Folie ohne Anhang summieren sich auf etwa 440 s ≈ 7,3 Minuten. Fragen nach dem Vortrag: `Rueckfragen.md`.

Bedienung: ← → blättern, **F** Vollbild.

## 1 · Vom Beschreiben zum Modell

*≈ 40 s*

Die Einführung hat gezeigt: Großstädte melden weniger, sind aber jünger. Deshalb vergleichen wir immer innerhalb einer Altersgruppe. Im Mittelpunkt steht der Kreistyp; die übrigen Strukturmerkmale dienen zur Adjustierung.

Drei Fragen: Gilt der Stadt–Land-Unterschied auch im selben Bundesland und bei ähnlicher Struktur? Ist er in jeder Altersgruppe gleich? Ändert er sich über die Wellen?

Dafür schätzen wir Modell A1 für jede Welle und bauen es in acht Schritten auf. Bei den Strukturmerkmalen sind wir unsicher; dazu hätten wir am Ende gern Ihre Einschätzung.

## 2 · Schritt ①: Offset

*≈ 40 s*

München hat in Welle 5 bei den 0- bis 5-Jährigen zwölfmal so viele Fälle wie Eichsfeld, aber Eichsfeld hat eine um 36 Prozent höhere Inzidenz. Wir vergleichen deshalb Inzidenzen: Die Bevölkerung steht als Offset im Modell, mit festem Koeffizienten 1. Damit erklären alle anderen Terme die Inzidenz.

Durch den Log-Link ist e hoch Beta ein Inzidenzverhältnis, kurz IRR: Inzidenz im Kreistyp k geteilt durch Inzidenz in der Großstadt, in derselben Altersgruppe. 1,15 heißt 15 Prozent höher, 0,90 heißt 10 Prozent niedriger. So lesen wir alle Ergebnisse.

## 3 · Schritt ②: NB2 statt Poisson

*≈ 30 s*

Fälle sind Zähldaten, also zuerst Poisson. Aber die Fälle streuen viel stärker: Die Pearson-Dispersion liegt im Median bei 28 statt bei 1. Der Grund sind Ausbrüche, Testintensität und lokale Regeln. NB2 gibt deshalb jeder Beobachtung, also jedem Kreis in jeder Altersgruppe, einen zusätzlichen Zufallsfaktor.

Die negativ-binomiale Verteilung bildet das mit dem Parameter Theta ab. Die Dispersion sinkt auf 1,1. Mit Poisson wären die Standardfehler etwa fünfmal zu klein.

## 4 · Schritt ③: Altersgruppe

*≈ 20 s*

Jede Altersgruppe bekommt ihren eigenen Intercept, Beta null a. Die Gruppen liegen weit auseinander: Die 6- bis 17-Jährigen haben in Welle 5 gut doppelt so viele Fälle pro 100.000 wie die 0- bis 5-Jährigen. Wir vergleichen deshalb immer innerhalb einer Altersgruppe.

## 5 · Schritt ④: Kreistyp × Altersgruppe

*≈ 40 s*

Das ist der Kern. Der Kreistyp k hat vier Stufen: k null ist die Großstadt und die Referenz, k eins ist städtisch, k zwei ländlich mit Verdichtung, k drei dünn besiedelt. Jede Altersgruppe bekommt ihre eigenen Effekte von k eins bis k drei gegenüber k null, Beta eins a k.

Das Diagramm zeigt Welle 5 für k drei, also dünn besiedelte Kreise, noch ohne Bundesland und Strukturmerkmale: sieben verschiedene Werte, von 1,05 bis 1,18. Ob sie gleich sind, prüft der Haupttest, den ich gleich zeige.

## 6 · Schritt ⑤: Bundesland

*≈ 40 s*

Das Bundesland wirkt auf zwei Wegen. Es hängt mit dem Kreistyp zusammen: Im Osten sind 48 Prozent der Kreise dünn besiedelt, im Westen nur 20. Und es hängt mit der Inzidenz zusammen, über Maßnahmen und Testregeln. Es ist also eine gemeinsame Ursache, ein Confounder. Gesucht ist der gestrichelte Pfad, der Kreistyp-Effekt. Deshalb vergleichen wir im selben Bundesland, mit eigenen Koeffizienten für jede Altersgruppe.

Hohle Punkte sind das Modell davor, gefüllte das Modell mit Bundesland. Bei den 0- bis 5-Jährigen sinkt das IRR von 1,12 auf 0,99.

## 7 · Schritt ⑥: Strukturmerkmale

*≈ 55 s*

Als Nächstes kommen drei Strukturmerkmale dazu: die SGB-II-Quote als Maß für die soziale Lage, der Anteil 65+ und der Tourismus. Sie verändern das Ergebnis, aber nicht in eine Richtung: Bei den Jüngsten sinkt das IRR, bei den Ältesten steigt es. Am stärksten wirkt die SGB-II-Quote, das zeigt das Beispiel unten.

Das Schema zeigt das Problem: Diese Merkmale sind vor allem Folgen des Kreistyps, also Mediatoren. Wenn wir für sie adjustieren, messen wir nur noch den direkten Effekt des Kreistyps. Ob sie ins Hauptmodell gehören, ist offen; darauf kommen wir am Ende zurück.

## 8 · Schritt ⑦: Kreis-Intercept

*≈ 35 s*

Bis hierhin ging es vor allem um den fairen Vergleich. Die letzten zwei Schritte betreffen die Unsicherheit. Erstens: Die sieben Altersgruppen eines Kreises sind nicht unabhängig. Ein Kreis mit vielen Ausbrüchen liegt meist in mehreren Altersgruppen über der Vorhersage. Das bildet ein zufälliger Intercept Gamma ab: ein gemeinsamer Wert für alle Altersgruppen eines Kreises. In Schritt zwei bekam dagegen jede Altersgruppe einen eigenen Faktor. Die Streuung von Gamma, Sigma, liegt zwischen 0,08 in Welle 5 und 0,42 in Welle 1. Ohne Gamma wären die Standardfehler und der Haupttest nicht korrekt.

## 9 · Schritt ⑧: Streuung je Altersgruppe

*≈ 30 s*

Zweitens: Kinder und Ältere streuen stärker als Erwachsene: bei 1.000 erwarteten Fällen etwa 17 Prozent bei den 0- bis 5-Jährigen, nur 3 Prozent bei 40 bis 59. Ein gemeinsames Theta würde das unterschätzen, die Intervalle wären zu schmal. Mit eigenem Theta für jede Altersgruppe liegt die Dispersion bei etwa 1.

## 10 · Modell A1

*≈ 25 s*

Setzen wir alle acht Schritte zusammen, erhalten wir Modell A1. Jeder Term hat eine Aufgabe. Bundesland und Strukturmerkmale gehören zu Frage 1. Der rote Term ist der Kern des Modells: Er misst für jede Altersgruppe den Unterschied zwischen Kreistyp k und Großstadt und beantwortet damit Frage 2. Frage 3 beantworten wir mit einem Modell für jede Welle. Die übrigen Terme sorgen dafür, dass der Vergleich fair ist und die Standardfehler stimmen.

## 11 · Ergebnis

*≈ 55 s*

Nun zum Ergebnis. Oben steht der Haupttest für jede Welle. Er prüft, ob der Kreistyp-Effekt in allen sieben Altersgruppen gleich ist; die Tabelle zeigt die dünn besiedelten Kreise. Signifikant ist er in W2 bis W6 und in W8, aber nicht in W1 und W7.

Darunter das IRR dünn besiedelt gegenüber Großstadt. Blau heißt Land höher. Die Effekte sind moderat, zwischen 0,6 und 1,3. Drei Unterschiede sind besonders deutlich: Bei den 0- bis 5-Jährigen ist die Inzidenz in W1, W6 und W8 in der Großstadt höher. In W5 liegen alle Gruppen ab 6 Jahren auf dem Land höher. Und die über 80-Jährigen liegen in W3 auf dem Land rund 30 Prozent höher.

## 12 · Fazit und offene Fragen

*≈ 30 s, danach Diskussion*

Was heißt das für unsere Fragen? Das Alter verändert den Stadt–Land-Unterschied, in sechs von acht Wellen. Die Effekte sind moderat, und ihre Höhe hängt daran, welche Strukturmerkmale wir adjustieren.

Dazu drei Fragen an Sie: Sind die Strukturmerkmale Confounder oder Mediatoren? Reichen getrennte Modelle für jede Welle? Und reicht der Kreis-Intercept, obwohl die Residuen räumlich korreliert sind? Vielen Dank.

## Anhang · Sensitivität: ohne Strukturmerkmale (nur bei Nachfrage)

*≈ 35 s*

Nun die Frage, ob die drei Strukturmerkmale nötig sind. Hier dasselbe Modell nur mit Bundesland, ohne SGB-II-Quote, Anteil 65+ und Tourismus. In der zweiten Zeile steht zum Vergleich der Haupttest von A1.

Der Alterseffekt bleibt: Der Haupttest ist in W2 bis W8 signifikant, jetzt also auch in W7, nur W1 nicht. Aber die Höhe der Effekte ändert sich: Die 168 Kreistyp-Koeffizienten korrelieren nur mit 0,58 mit A1.

Der Alterseffekt bleibt also, aber wie groß die Effekte sind, hängt davon ab, welche Merkmale wir adjustieren.
