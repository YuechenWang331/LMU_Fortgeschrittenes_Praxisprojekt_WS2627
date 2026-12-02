# Sprechtext zu `A1_Zwischenpraesentation.qmd`

Richtwert: rund 130 Wörter je Minute. Einführung (Titel und Folien 1–6) etwa 4 Minuten, Modellteil (Folien „Modell A1“ bis „Fazit“) höchstens 5 Minuten. Alle Verhältnisse sind **Land ÷ Großstadt** (> 1 = Land höher).

## Titel (0:20)

Unsere Frage: Wie hängen regionale Strukturmerkmale mit der gemeldeten COVID-19-Inzidenz zusammen, und ist dieser Zusammenhang in allen Altersgruppen gleich? Rechts sehen Sie die vier Kreistypen des BBSR, von der Großstadt bis zum dünn besiedelten ländlichen Kreis. Unsere Kurzantwort steht im Titel: Es hängt vom Alter ab.

## 1 · Acht Wellen (0:30)

Die Pandemie war nicht immer gleich stark. Wir teilen 2020 bis 2023 in acht Wellen; sie enthalten 98 Prozent aller Fälle. Die Omikron-Welle W5 ist um ein Vielfaches größer als alle anderen. Deshalb vergleichen wir getrennt nach Wellen.

## 2 · Alter (0:30)

Die Altersgruppen melden sehr unterschiedlich viele Fälle: Schulkinder und junge Erwachsene rund 285 je 100.000 und Woche, die 70- bis 79-Jährigen nur 110. Ein Kreis mit vielen jungen Menschen hat also automatisch mehr Fälle.

## 3 · Kreistyp insgesamt (0:30)

Über alle Altersgruppen melden ländliche Kreise etwas mehr: dünn besiedelte Kreise 227, Großstädte 212, also das 1,07-Fache. Ist dieser Vergleich fair?

## 4 · Städte sind jünger (0:30)

Nein, denn Städte sind jünger: In Großstädten sind 31 Prozent zwischen 18 und 39, in dünn besiedelten Kreisen 23 Prozent. Bei den über 60-Jährigen ist es umgekehrt. Das Alter hängt mit dem Kreistyp und mit der Inzidenz zusammen; es ist ein Confounder.

## 5 · Gleichaltrige (0:45)

Vergleichen wir deshalb nur Gleichaltrige. In jeder Altersgruppe liegt das Land höher, altersstandardisiert beim 1,13-Fachen statt 1,07. Und der Abstand ist nicht überall gleich: bei 18- bis 39-Jährigen 1,16, bei 70- bis 79-Jährigen nur 1,05. Hängt der Stadt–Land-Unterschied vom Alter ab, nennt man das eine Interaktion. Genau die ist unsere Kernfrage.

## 6 · Übergabe an das Modell (0:30)

Drei Fragen bleiben offen: Gibt es den Unterschied auch im selben Bundesland und bei ähnlicher Struktur? Ist er in allen Altersgruppen gleich? Und ändert er sich über die Wellen? Die ersten beiden beantwortet unser Modell A1, die dritte der Vergleich der acht Wellenmodelle.

## Modell A1 – Variablen (1:00)

Je Welle modelliert A1 2.800 Beobachtungen. $Y_{ka}$ bezeichnet die gemeldeten Fälle je Kreis und Altersgruppe. Mit der Bevölkerung als Offset modellieren wir die Inzidenz. Im Zentrum stehen die altersgruppenspezifischen Kreistyp-Effekte $\boldsymbol{\beta}_ {1a}$. Wir vergleichen Kreise im selben Bundesland und mit ähnlichen Strukturmerkmalen. Dazu kommen der gemeinsame zufällige Achsenabschnitt $\gamma_k$ je Kreis und die Dispersion $\theta_a$ je Altersgruppe. Die Nummern rechts zeigen die sechs Schritte auf der nächsten Folie.

## Sechs Schritte (1:15)

Der Offset setzt die Fallzahlen ins Verhältnis zur Bevölkerung. Die negative Binomialverteilung erlaubt zusätzliche Streuung. Jede Altersgruppe bekommt in A1 eigene Kreistyp-Effekte. Der Haupttest vergleicht A1 mit einem Modell, in dem alle Altersgruppen dieselben drei Kreistyp-Koeffizienten teilen. Der Likelihood-Ratio-Test hat 18 Freiheitsgrade je Welle, und wir korrigieren über die acht Wellen nach Holm. Altersgruppenspezifische Koeffizienten berücksichtigen Bundesland und weitere Strukturmerkmale. Der zufällige Achsenabschnitt $\gamma_k$ wirkt gleich auf alle sieben Altersgruppen eines Kreises. Die Dispersion $\theta_a$ erfasst die zusätzliche Streuung je Altersgruppe.

## Adjustierung (0:45)

Was die Adjustierung ausmacht, zeigt W5. Hohl: der einfache Vergleich, gefüllt: A1. Bei den Kleinkindern kehrt sich die Richtung um: von 1,17 auf 0,90, im selben Bundesland und bei ähnlicher Struktur haben dünn besiedelte Kreise also weniger Fälle. Bei 80+ bleibt es fast gleich. Der Altersunterschied wird erst nach der Adjustierung klar.

## Ergebnis (1:00)

Links der einfache Vergleich, rechts A1, je Welle und Altersgruppe. Blau heißt Land höher, orange Großstadt höher; fett sind Effekte, deren Intervall die 1 ausschließt. Oben stehen die Holm-korrigierten p-Werte des Haupttests. In W3 bis W6 hängt der Stadt–Land-Unterschied deutlich vom Alter ab. In W2 und W8 liegt p ebenfalls unter 0,05, das ist aber in weiteren Prüfungen nicht stabil. In W1 und W7 sehen wir keinen Unterschied. Auffällig sind die Kleinkinder, die ab W5 auf dem Land niedriger liegen, und die Älteren in W2 und W3, die auf dem Land höher liegen.

## Fazit (0:30)

Zusammengefasst: Stadt oder Land, die Antwort hängt vom Alter ab, auch im selben Bundesland und bei ähnlicher Struktur. Offen sind vor allem der Kovariatensatz, den wir über einen DAG festlegen wollen, und die räumliche Abhängigkeit zwischen Nachbarkreisen. Es sind beschreibende Zusammenhänge auf Kreisebene, keine Kausalaussagen.
