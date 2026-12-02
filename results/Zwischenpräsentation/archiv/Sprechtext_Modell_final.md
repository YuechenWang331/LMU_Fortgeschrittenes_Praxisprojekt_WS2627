# Sprechtext · Modellteil (Zwischenpräsentation_final)

Zu den sechs Modellfolien im Gruppen-Deck, direkt nach der Variablenauswahl (`Modellierung/01_Variablen.qmd`, `02_Modellaufbau.qmd`, `03_Ergebnisse.qmd`). Rund 640 Wörter, bei ruhigem Sprechtempo etwa 4:45 Minuten, also unter den 5 Minuten.

Formeln sind so geschrieben, wie man sie spricht. Backup-Folien und Rückfragen: `Modellierung/Rueckfragen.md`.

---

## Folie 1 · Modell A1 erklärt die Fälle je Kreis und Altersgruppe

*≈ 45 s*

Aus der Variablenauswahl bauen wir jetzt unser Modell, das wir A1 nennen. Wir schätzen für jede der acht Wellen ein eigenes Modell. Eine Beobachtung ist ein Kreis in einer Altersgruppe: 400 Kreise mal 7 Altersgruppen, das sind 2.800 Beobachtungen je Welle.

Die Zielgröße sind die gemeldeten Fälle. Die Bevölkerung geht als Offset ein, damit wir Inzidenzen vergleichen. Im Zentrum steht der rot markierte Term, Beta eins a: der Kreistyp-Effekt, und zwar eigens für jede Altersgruppe. Genau das ist unsere Fragestellung. Alles andere, also Bundesland, Strukturmerkmale, ein Kreis-Effekt und die Streuung, sorgt für einen fairen Vergleich. Ich gehe die Bausteine jetzt der Reihe nach durch.

## Folie 2 · Offset und negative Binomialverteilung

*≈ 45 s*

Erster Baustein, der Offset. München hat in Welle 5 bei den 0- bis 5-Jährigen deutlich mehr Fälle als der Landkreis Eichsfeld, nämlich gut 18.000 gegen knapp 1.500. Teilen wir durch die Einwohner, kehrt sich das um: Eichsfeld hat mit gut 26.000 je 100.000 die höhere Inzidenz, München knapp 19.500. Deshalb steht die Bevölkerung als Offset im Modell, mit festem Koeffizienten eins. Alle anderen Terme erklären dann Unterschiede in der Inzidenz.

Zweiter Baustein: Fälle sind Zähldaten, also zuerst Poisson. Aber die Fälle streuen viel stärker, als Poisson erlaubt. Die Pearson-Dispersion liegt im Median bei 28 statt bei 1. Die negative Binomialverteilung fängt das auf, die Dispersion sinkt auf 1,1. Mit Poisson wären die Standardfehler etwa fünfmal zu klein.

## Folie 3 · Kreistyp × Altersgruppe und Adjustierung

*≈ 55 s*

Dritter Baustein, das Herzstück. Jede Altersgruppe bekommt ihre eigenen Kreistyp-Effekte, also drei Koeffizienten für T2 bis T4 gegenüber der Großstadt, insgesamt 21 je Welle. Wir lesen sie als IRR, als Inzidenzratenverhältnis: Inzidenz im Kreistyp geteilt durch Inzidenz in der Großstadt, immer innerhalb derselben Altersgruppe.

Die Tabelle zeigt Welle 5. In dünn besiedelten Kreisen liegen die 0- bis 5-Jährigen etwa 10 Prozent unter der Großstadt, die über 80-Jährigen etwa 15 Prozent darüber. Beachten Sie die Richtung: Land geteilt durch Großstadt, in der Einführung war es umgekehrt.

Vierter Baustein, die Adjustierung. Wir vergleichen innerhalb desselben Bundeslands und bei ähnlichen Strukturmerkmalen, ebenfalls je Altersgruppe. Das ist nötig: In unserem Lehrbeispiel schrumpft der Stadt–Land-Effekt dadurch von plus 18 auf plus 8 Prozent.

## Folie 4 · Kreis-Intercept und θ je Altersgruppe

*≈ 50 s*

Fünfter Baustein. Die sieben Altersgruppen eines Kreises sind nicht unabhängig: Ein Kreis mit vielen Ausbrüchen liegt oft in mehreren Altersgruppen über dem Erwarteten. Das bildet ein zufälliger Achsenabschnitt Gamma k ab, ein gemeinsamer Wert für alle Altersgruppen eines Kreises.

Sechster Baustein: Jede Altersgruppe bekommt ihren eigenen Dispersionsparameter Theta a. Mit einem gemeinsamen Theta streuen vor allem die Jüngsten und die Ältesten stärker, die Dispersion liegt bei den 0- bis 5-Jährigen bei bis zu 3,4. Mit eigenem Theta liegt sie überall bei etwa eins.

Unten sehen Sie jetzt das vollständige Modell A1.

## Folie 5 · Ergebnis: Haupttest und IRR

*≈ 55 s*

Jetzt zum Ergebnis. Oben steht der Haupttest je Welle: Haben alle sieben Altersgruppen dieselben Kreistyp-Effekte? Das prüft ein Likelihood-Quotienten-Test mit 18 Freiheitsgraden, Holm-korrigiert über die acht Wellen. Am deutlichsten ist der Unterschied in den Wellen 3 bis 6. In Welle 2 und 8 gibt es Hinweise, in Welle 1 und 7 nicht.

Darunter sehen Sie das IRR für dünn besiedelte Kreise gegenüber der Großstadt. Blau heißt: Land höher. Bei den über 80-Jährigen liegt die Inzidenz in Welle 2 und 3 rund 30 Prozent höher. Bei den Jüngsten liegt sie ab Welle 5 niedriger, in Welle 6 um 31 Prozent.

## Folie 6 · Fazit

*≈ 30 s*

Drei Punkte zum Mitnehmen. Erstens: Der Stadt–Land-Zusammenhang hängt vom Alter ab, am stabilsten in den Wellen 3 bis 6. Zweitens: Er ist moderat. Die IRR liegen meist zwischen 0,6 und 1,3, und es gibt keinen durchgängigen Gradienten von der Großstadt zum dünn besiedelten Kreis. Drittens: Das Muster wechselt über die Wellen. Bei Erwachsenen und Älteren liegt das Land in den Wellen 2 bis 4 oft vorn, bei den Kleinkindern ab Welle 5 hinten.

Der Haupttest bezieht sich dabei jeweils auf eine einzelne Welle. Vielen Dank, ich freue mich auf Ihre Fragen.

---

## Hinweise zum Vortrag

- **Zahlen zum Merken:** 2.800 Beobachtungen · Dispersion 28 → 1,1 · W5: 0–5 etwa 0,90, 80+ etwa 1,15 · Haupttest deutlich in W3–W6.
- **Zeit sparen:** Folie 2 und 4 lassen sich je um 10 Sekunden kürzen, indem man München/Eichsfeld weglässt bzw. nur die 0- bis 5-Jährigen für θ nennt.
- **Übergang von der Variablenauswahl:** Der erste Satz von Folie 1 muss zum Schluss der Variablenauswahl passen. Bitte mit der Person absprechen, die diese Folie vorträgt.
- Wer Folien ändert, passt diesen Text mit an. Der Text zu den Backup-Folien steht in `Modellierung/Rueckfragen.md`.
