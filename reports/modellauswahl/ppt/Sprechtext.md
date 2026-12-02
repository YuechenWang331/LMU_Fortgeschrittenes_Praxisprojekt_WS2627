# Sprechtext · Modellteil A1

Zu `A1_Modellfolien.html` (12 Folien, eine Variable je Modellfolie). Zeitrahmen für den Modellteil: 8 Minuten. Der Text hat rund 1.015 Wörter, das sind bei 130 Wörtern pro Minute knapp 8 Minuten; die Zeiten je Folie unten summieren sich auf etwa 7,8 Minuten. Fragen nach dem Vortrag: `Rueckfragen.md`.

Bedienung: ← → blättern, **F** Vollbild.

## 1 · Vom Beschreiben zum Modell

*≈ 35 s*

Die Einführung hat drei Fragen offengelassen: Gilt der Stadt–Land-Unterschied auch im selben Bundesland und bei ähnlicher Struktur? Ist er in jeder Altersgruppe gleich? Und ändert er sich über die Wellen?

Dafür schätzen wir ein Modell je Welle mit 2.800 Beobachtungen, das sind 400 Kreise mal 7 Altersgruppen. Ich stelle unseren Modellvorschlag A1 vor und baue ihn in acht Schritten auf. Bei einem Schritt, den Strukturmerkmalen, sind wir unsicher; dazu hätten wir am Ende gern Ihre Einschätzung.

## 2 · Schritt ①: Offset

*≈ 30 s*

München hat in Welle 5 bei den 0- bis 5-Jährigen zwölfmal so viele Fälle wie Eichsfeld, aber Eichsfeld hat die höhere Inzidenz, plus 36 Prozent. Wir wollen Inzidenzen vergleichen, keine Fallzahlen.

Deshalb steht die Bevölkerung als Offset im Modell, mit festem Koeffizienten 1. Alle anderen Terme erklären dann Unterschiede in der Inzidenz. Durch den Log-Link wirken sie multiplikativ: e hoch Beta ist das Inzidenzverhältnis, kurz IRR.

## 3 · Schritt ②: NB2 statt Poisson

*≈ 35 s*

Fälle sind Zähldaten, also zuerst Poisson. Aber die Fälle streuen viel stärker: Die Pearson-Dispersion liegt im Median bei 28 statt bei 1. Der Grund sind Ausbrüche, Testintensität und lokale Regeln. NB2 gibt deshalb jeder Beobachtung, also jedem Kreis in jeder Altersgruppe, einen zusätzlichen Zufallsfaktor, und der verschwindet auch in großen Kreisen nicht.

Die negativ-binomiale Verteilung bildet das mit dem Parameter Theta ab. Die Dispersion sinkt auf 1,1. Mit Poisson wären die Standardfehler etwa fünfmal zu klein.

## 4 · Schritt ③: Altersgruppe

*≈ 20 s*

Jede Altersgruppe bekommt ihr eigenes Grundniveau, Beta null a. Die Gruppen liegen weit auseinander: Die 6- bis 17-Jährigen haben in Welle 5 gut doppelt so viele Fälle je 100.000 wie die 0- bis 5-Jährigen. Wir vergleichen deshalb immer innerhalb einer Altersgruppe.

## 5 · Schritt ④: Kreistyp × Altersgruppe

*≈ 50 s*

Das ist der Kern. Der Kreistyp k hat vier Stufen: k null ist die Großstadt und die Referenz, k eins ist städtisch, k zwei ländlich mit Verdichtung, k drei dünn besiedelt. Jede Altersgruppe bekommt ihre eigenen Effekte von k eins bis k drei gegenüber k null, Beta eins a k. Das sind drei Typen mal sieben Gruppen, also 21 Koeffizienten. Das IRR ist Inzidenz im Kreistyp k geteilt durch Inzidenz in der Großstadt, in derselben Altersgruppe.

Das Diagramm zeigt Welle 5 für k drei, also dünn besiedelte Kreise, noch ohne Bundesland und Strukturmerkmale: sieben verschiedene Werte, von 1,05 bis 1,18. Ob sie gleich sind, prüft der Haupttest, den ich gleich zeige.

## 6 · Schritt ⑤: Bundesland

*≈ 45 s*

Das Bundesland wirkt auf zwei Wegen. Es hängt mit dem Kreistyp zusammen: Im Osten sind 48 Prozent der Kreise dünn besiedelt, im Westen nur 20. Und es hängt mit der Inzidenz zusammen, über Maßnahmen und Testregeln. Es ist also eine gemeinsame Ursache, ein Confounder. Gesucht ist der gestrichelte Pfad, der Kreistyp-Effekt. Deshalb vergleichen wir im selben Bundesland, mit eigenen Koeffizienten je Altersgruppe.

Hohle Punkte sind das Modell davor, gefüllte das Modell mit Bundesland. Bei den 0- bis 5-Jährigen sinkt das IRR von 1,12 auf 0,99, bei den 18- bis 39-Jährigen von 1,18 auf 1,14.

## 7 · Schritt ⑥: Strukturmerkmale

*≈ 55 s*

Jetzt drei Strukturmerkmale: die SGB-II-Quote, also Bürgergeld-Empfänger je 1.000 Einwohner als Maß für die soziale Lage, der Anteil 65+ und der Tourismus. Sie verändern das Ergebnis, aber nicht einheitlich. Bei den 0- bis 5-Jährigen sinkt das IRR von 0,99 auf 0,90, die Großstadt liegt jetzt vorn; bei den über 80-Jährigen steigt es von 1,09 auf 1,15. Das Beispiel Welle 6 unten zeigt: Am meisten verschiebt die SGB-II-Quote.

Das Schema zeigt das Problem: Diese Merkmale sind wahrscheinlich überwiegend Folgen des Kreistyps, also Mediatoren. Adjustieren wir sie, nehmen wir dem Kreistyp einen Teil seines Effekts und behalten nur den direkten Weg. Das ist eine Annahme, wir haben nur Querschnittsdaten. Ob die Merkmale ins Hauptmodell gehören, ist offen, dazu am Ende.

## 8 · Schritt ⑦: Kreis-Intercept

*≈ 40 s*

Die sieben Altersgruppen eines Kreises sind nicht unabhängig. Ein Kreis mit vielen Ausbrüchen liegt meist in mehreren Altersgruppen über der Vorhersage. Das bildet ein zufälliger Achsenabschnitt Gamma i ab, ein Wert je Kreis für alle Altersgruppen. Das ist etwas anderes als NB2 in Schritt zwei: Dort bekommt jede Altersgruppe in jedem Kreis ihren eigenen Zufallsfaktor, hier teilen sich alle sieben Altersgruppen eines Kreises einen gemeinsamen. Seine Größe, Sigma, liegt zwischen 0,08 in Welle 5 und 0,42 in Welle 1. Ohne Gamma i wären die Standardfehler und der Haupttest nicht korrekt.

## 9 · Schritt ⑧: θ je Altersgruppe

*≈ 30 s*

Zuletzt streuen Kinder und Ältere stärker als Erwachsene. Bei 1.000 erwarteten Fällen sind es bei den 0- bis 5-Jährigen etwa 17 Prozent, bei 40 bis 59 nur 3. Mit einem gemeinsamen Theta wäre die Dispersion bei den Jüngsten bis 3,4, die Intervalle wären zu schmal, genau dort, wo unsere Aussage liegt. Mit eigenem Theta je Altersgruppe liegt sie bei etwa 1.

## 10 · Modell A1 im Überblick

*≈ 25 s*

Hier das vollständige Modell, jeder Term hat eine Aufgabe. Bundesland und Strukturmerkmale gehören zu Frage 1. Der rote Term, Beta eins a k, ist Frage 2 und der Kern: der Stadt–Land-Unterschied je Altersgruppe. Frage 3 beantworten wir mit einem Modell je Welle. Die übrigen Terme sorgen für einen fairen Vergleich und verlässliche Unsicherheit.

## 11 · Ergebnis

*≈ 60 s*

Oben steht der Haupttest je Welle: Sind die Kreistyp-Koeffizienten in allen sieben Altersgruppen gleich? Der Test umfasst alle drei Kreistypen, die Tabelle zeigt nur k drei. Likelihood-Quotienten-Test mit 18 Freiheitsgraden, Holm-korrigiert über acht Wellen. Signifikant ist er in W2 bis W6 und in W8, nicht in W1 und W7. W8 ist knapp, mit Bonferroni läge es bei 0,066.

Darunter das IRR für k drei, dünn besiedelte Kreise, gegenüber k null. Blau heißt Land höher. Die Effekte sind moderat, zwischen 0,6 und 1,3. Ich nenne nur, was auch ohne Strukturmerkmale gilt: Die 0- bis 5-Jährigen haben in W1, W6 und W8 in der Großstadt die höhere Inzidenz. In W5 liegen alle Gruppen ab 6 Jahren auf dem Land höher. Und die über 80-Jährigen liegen in W3 auf dem Land rund 30 Prozent höher.

## 12 · Sensitivität: ohne Strukturmerkmale

*≈ 45 s, danach Diskussion*

Zum Schluss die Frage, ob die drei Strukturmerkmale nötig sind. Hier dasselbe Modell nur mit Bundesland, ohne SGB-II-Quote, Anteil 65+ und Tourismus. In der zweiten Zeile steht zum Vergleich der Haupttest von A1.

Der Alterseffekt bleibt: Der Haupttest ist in W2 bis W8 signifikant, jetzt also auch in W7, nur W1 nicht. Aber die Höhe der Effekte ändert sich: Die 168 Kreistyp-Koeffizienten korrelieren nur mit 0,58 mit A1. Bei den 0- bis 5-Jährigen in W5 liegt das IRR bei 0,99 statt 0,90.

Welche Merkmale wir adjustieren, bestimmt also vor allem die Höhe der Effekte. Dazu hätten wir gern Ihre Einschätzung.
