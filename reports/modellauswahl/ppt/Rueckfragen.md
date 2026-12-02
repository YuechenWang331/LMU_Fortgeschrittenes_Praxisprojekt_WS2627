# Mögliche Rückfragen zu `A1_Zwischenpraesentation.qmd`

Kurze Antworten; Details im [Gesamtbericht](../Modellauswahl_Gesamtbericht.md).

**Warum negativ-binomial und nicht Poisson?**
Mit Poisson ist die Pearson-Dispersion in allen 56 getrennten Modellen über 2 (Median 28), mit NB2 im Median 1,10. Die Standardfehler wären mit Poisson im Median rund 5-mal zu klein (Backup B2; Gesamtbericht 9, Schritt 2).

**Was heißt eine IRR von 0,90?**
Im selben Bundesland und bei gleichen Strukturmerkmalen ist die Inzidenz in dünn besiedelten Kreisen 10 % niedriger als in Großstädten, in dieser Altersgruppe und Welle.

**Was genau prüft der Haupttest?**
Unter $H_0$ gilt $\boldsymbol{\beta}_ {1a}=\boldsymbol{\beta}_ 1$ für alle sieben Altersgruppen. Der LR-Test vergleicht A1 mit 21 Kreistyp-Koeffizienten mit dem Modell mit drei gemeinsamen Kreistyp-Koeffizienten. Das ergibt 18 Freiheitsgrade je Welle. Die acht p-Werte werden nach Holm korrigiert. Der ergänzende Wald-Test führt zu denselben Entscheidungen.

**Warum ein zufälliger Effekt je Kreis?**
Alle sieben Altersgruppen eines Kreises teilen sich denselben zufälligen Achsenabschnitt $\gamma_k\sim\mathcal N(0,\sigma_\gamma^2)$. Er erfasst kreisweite Abweichungen, etwa bei der Testintensität, und erlaubt beim Vergleich der Altersgruppen eine gemeinsame Kovarianzschätzung.

**Warum nicht ein flexiblerer Kreis-Effekt (eigene Stärke je Altersgruppe)?**
Gerechnet: Er passt nach AIC besser, aber die Kreistyp-Effekte sind praktisch gleich (Korrelation 0,999) und die Tests auch. Wir bleiben beim einfacheren Modell aus dem Kurs.

**Warum eine eigene Dispersion je Altersgruppe?**
Mit einem gemeinsamen θ lag die Pearson-Dispersion bei 0–5 bis 3,41 und bei 80+ bis 2,59: Die Intervalle wären genau bei der Kernaussage zu schmal. Mit θ je Altersgruppe ist sie dort etwa 1 (W5, 0–5: 1,00).

**Warum ist die Dispersion bei 40–59 so niedrig (0,25–0,61)?**
Die Residuen sind bedingt auf den Kreis-Effekt. 40–59 hat die meisten Fälle und ein sehr großes θ; der Kreis-Effekt wird vor allem aus dieser Gruppe geschätzt und passt sich an sie an. Für bedingte Residuen ist 1 deshalb nicht der Sollwert.

**Warum sind W2 und W8 nur „nicht stabil“?**
W8 ist mit Bonferroni nicht signifikant (0,066) und hängt laut externer Prüfung vom genauen Wellenende ab. Beide sind in weiterführenden Prüfungen (flexiblerer Kreis-Effekt, räumlicher Effekt, Simulation des Tests) nicht überall signifikant. W3–W6 sind es überall.

**Und die räumliche Abhängigkeit?**
Die Kreis-Residuen sind räumlich korreliert (Moran's I 0,05–0,21, signifikant in W2–W8). Mit einem räumlichen Effekt (MRF, Vorgängermodell) bleiben die Kreistyp-Effekte fast gleich (r = 0,970). Wir berichten das als Einschränkung und Sensitivität.

**Warum Wellen und nicht Wochen?**
Wochenweise sind die Daten dünn (in W1 41 % der Zellen ohne Fall), und der Effekt wechselt zwischen den Wellen das Vorzeichen. Je Welle ein Modell ist einfacher zu deuten; die Veränderung über die Wellen beschreiben wir durch den Vergleich der acht Modelle.

**Warum Bundesland als fester Effekt?**
Im Osten sind 48 % der Kreise dünn besiedelt, im Westen 20 %, und die Inzidenz unterscheidet sich stark zwischen den Ländern. Mit Bundesland je Altersgruppe vergleichen wir Kreistypen nur innerhalb eines Landes.

**Welche Kovariaten und warum diese?**
Vorläufig SGB-II, Anteil 65+ und Tourismus. Mehr Merkmale verkleinern die Kreistyp-Effekte (Backup B4). Wir wollen die Confounder über einen DAG festlegen, nicht über Kreuzvalidierung, und Mediatoren wie Pendler oder Kitas nicht adjustieren.

**Warum andere Zahlen als in früheren Einführungsfolien (383 Kreise, Stadt ÷ Land)?**
Hier nutzen Einführung und Modell dieselben 400 Kreise und durchgehend Land ÷ Großstadt. Die Richtung ist umgedreht, die Aussage bleibt gleich.

**Ist das kausal?**
Nein. Es sind Zusammenhänge auf Kreisebene (ökologische Analyse) für die gemeldete Inzidenz, die auch vom Testen abhängt.
