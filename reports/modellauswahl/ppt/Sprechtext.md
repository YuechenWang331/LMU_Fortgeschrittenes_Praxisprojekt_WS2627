# Sprechtext · Modellteil A1

Zu `A1_Modellfolien.html` (10 Folien). Der Text hat 618 Wörter, das sind bei 130 Wörtern pro Minute knapp 5 Minuten; mit Klicken und Pausen rechnen wir 5:30 bis 6 Minuten (die Zeiten je Folie unten). Fragen nach dem Vortrag: `Rueckfragen.md`.

Bedienung: ← → blättern, **F** Vollbild.

## 1 · Vom Beschreiben zum Modell

*≈ 30 s*

Die Einführung hat drei Fragen offengelassen: Gilt der Stadt–Land-Unterschied auch im selben Bundesland und bei ähnlicher Struktur? Ist er in jeder Altersgruppe gleich? Und ändert er sich über die Wellen?

Dafür schätzen wir ein Modell je Welle mit 2.800 Beobachtungen, das sind 400 Kreise mal 7 Altersgruppen. Ich baue es in sechs Schritten auf. Jeder Schritt löst ein Problem des vorigen.

## 2 · Schritt ①: Offset

*≈ 35 s*

München hat in Welle 5 bei den 0- bis 5-Jährigen zwölfmal so viele Fälle wie Eichsfeld, aber Eichsfeld hat die höhere Inzidenz, plus 36 Prozent. Wir wollen Inzidenzen vergleichen, keine Fallzahlen.

Deshalb steht die Bevölkerung als Offset im Modell, mit festem Koeffizienten 1. Alle anderen Terme erklären dann Unterschiede in der Inzidenz. Durch den Log-Link wirken sie multiplikativ: e hoch Beta ist das Inzidenzverhältnis, kurz IRR.

## 3 · Schritt ②: NB2 statt Poisson

*≈ 35 s*

Fälle sind Zähldaten, also zuerst Poisson. Aber die Fälle streuen viel stärker: Die Pearson-Dispersion liegt im Median bei 28 statt bei 1. Der Grund sind Ausbrüche, Testintensität und lokale Regeln, die jeden Kreis zusätzlich verschieben, auch große Kreise.

Die negativ-binomiale Verteilung bildet das mit dem Parameter Theta ab. Die Dispersion sinkt auf 1,1. Mit Poisson wären die Standardfehler etwa fünfmal zu klein.

## 4 · Schritt ③: Kreistyp × Altersgruppe

*≈ 40 s*

Jede Altersgruppe bekommt ein eigenes Grundniveau, Beta null a, denn die Altersgruppen unterscheiden sich stark. Wichtiger: Jede Altersgruppe bekommt auch ihre eigenen Kreistyp-Koeffizienten, Beta eins a. Das sind drei Typen mal sieben Gruppen, also 21 Koeffizienten.

Das Diagramm zeigt die rohen Verhältnisse in Welle 5, dünn besiedelt geteilt durch Großstadt. Sie liegen überall über eins, aber nicht gleich hoch. Ob ein gemeinsamer Faktor genügt, prüft unser Haupttest.

## 5 · Schritt ④: Adjustierung

*≈ 35 s*

Stadt–Land hängt mit Ost–West zusammen: Im Osten sind 48 Prozent der Kreise dünn besiedelt, im Westen nur 20. Deshalb vergleichen wir im selben Bundesland und bei ähnlichem SGB-II-Anteil, Anteil 65+ und Tourismus, jeweils je Altersgruppe.

Hohle Punkte sind roh, gefüllte sind das Modell. Bei den 0- bis 5-Jährigen kehrt sich die Richtung um, von 1,17 auf 0,90. Bei den über 80-Jährigen bleibt es bei etwa 1,15.

## 6 · Schritt ⑤: Kreis-Intercept

*≈ 30 s*

Die sieben Altersgruppen eines Kreises sind nicht unabhängig. Ein Kreis mit vielen Ausbrüchen liegt meist in mehreren Altersgruppen über der Vorhersage. Das bildet ein zufälliger Achsenabschnitt Gamma k ab, ein Wert je Kreis für alle Altersgruppen. Erst dadurch lässt sich der Unterschied zwischen den Altersgruppen korrekt testen.

## 7 · Schritt ⑥: θ je Altersgruppe

*≈ 30 s*

Zuletzt streuen Kinder und Ältere stärker als Erwachsene. Bei 1.000 erwarteten Fällen sind es bei den 0- bis 5-Jährigen etwa 17 Prozent, bei 40 bis 59 nur 3. Mit einem gemeinsamen Theta wäre die Dispersion bei den Jüngsten bis 3,4, die Intervalle wären zu schmal, genau dort, wo unsere Aussage liegt. Mit eigenem Theta je Altersgruppe liegt sie bei etwa 1.

## 8 · Modell A1 im Überblick

*≈ 20 s*

Hier das vollständige Modell. Jeder Term gehört zu einer Frage aus der Einführung. Der rote Term, Beta eins a, ist der Kern: der Stadt–Land-Unterschied je Altersgruppe. Alle anderen Terme sorgen für einen fairen Vergleich und verlässliche Unsicherheit.

## 9 · Ergebnis

*≈ 50 s*

Oben steht der Haupttest je Welle: Sind die Kreistyp-Koeffizienten in allen sieben Altersgruppen gleich? Likelihood-Quotienten-Test mit 18 Freiheitsgraden, Holm-korrigiert über acht Wellen. Deutlich ist der Unterschied in W3 bis W6, ein Hinweis in W2 und W8, nicht in W1 und W7.

Darunter das IRR für dünn besiedelte Kreise. Blau heißt Land höher. Bei den über 80-Jährigen liegt es in W2 und W3 etwa 30 Prozent höher, bei den Jüngsten ab W5 niedriger. Insgesamt sind die Effekte moderat, und es gibt keinen durchgängigen Gradienten von Großstadt zu Land.

## 10 · Offene Punkte

*≈ 40 s, danach Diskussion*

A1 ist ein Vorschlag. Vier Punkte würden wir gern mit Ihnen besprechen: Erstens, welche Strukturmerkmale ins Modell gehören, denn die Höhe der Effekte hängt davon ab. Zweitens, ob wir die räumliche Restautokorrelation nur berichten oder modellieren. Drittens, ob ein gemeinsamer Kreis-Intercept für alle Altersgruppen genügt. Viertens, ob acht getrennte Modelle reichen oder ein gemeinsames Modell über die Wellen sinnvoller ist.
