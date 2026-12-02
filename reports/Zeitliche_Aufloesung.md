# Zeitliche Auflösung der COVID-19-Inzidenz im Kreisvergleich

Die hier als „A1“ ausgewiesene Wellenreferenz ist der damalige Fit mit altersspezifischen Ladungen des Kreis-Faktors (A1_Faktor). Das aktuelle A1 mit gemeinsamem Kreis-Intercept $\gamma_k$ steht in [Abschnitt 9 des Gesamtberichts](modellauswahl/Modellauswahl_Gesamtbericht.md#9-der-modellvorschlag-a1-schritt-für-schritt).

## 0. Kurzfassung

Untersucht wurde, was bei der Aggregation von Meldewochen zu Zwei- und Vierwochenblöcken oder ganzen Wellen verloren geht und wie empfindlich die adjustierten Kreistyp-Kontraste gegenüber der zeitlichen Auflösung sind. Die Aufbereitung reproduzierte alle **369.600 Wochenzellen** und **22.400 Wellenzellen** von A1. Alle Auflösungen umfassen dieselben **38.120.870 Fälle** und rund **11,06 Mrd. Personenwochen**.

- **Datengewinn und Informationsverlust.** Der Anteil der Kreis-Alter-Zellen mit weniger als fünf Fällen sank von **20,8 %** auf Wochenebene auf **7,9 %** in Vierwochenblöcken und **2,2 %** auf Wellenebene. Zugleich behielt die Vierwochenauflösung im Median **85 %** der wöchentlichen Gipfelhöhe, die Wellenauflösung **53 %**. Die höheren Rangkorrelationen mit der Gesamtwelle waren teilweise auf die Überlappung der Zeiträume zurückzuführen.
- **Modellvergleich.** Alle 16 zeitlich aufgelösten NB2-Modelle konvergierten. Gegenüber A1 betrug die mediane absolute Änderung der adjustierten log-IRR **0,011** im Wochenmodell B1 und **0,015** im Vierwochenmodell C1. In den zeitlich aufgelösten Fits blieben starke räumliche und zeitliche Residualmuster bestehen. [Datenabgleich](../results/Zeitliche_Aufloesung/a1_reconciliation.csv) · [Effektvergleich](../results/Zeitliche_Aufloesung/temporal_models/wave_irr_comparison.csv) · [Residualdiagnostik](../results/Zeitliche_Aufloesung/temporal_models/calendar_acf.csv)
- **Vorläufige Entscheidung.** A1 bleibt das Hauptmodell für wellenbezogene Aussagen. B1 und C1 dienen der Sensitivitätsanalyse und der Erkundung von Mustern innerhalb der Wellen. Für weitergehende Inferenz auf feiner Zeitskala sollten zunächst zeitliche und räumliche Abhängigkeit modelliert werden.

## Inhalt

1. [Forschungsfrage](#1-forschungsfrage)
2. [Daten und Abgleich mit A1](#2-daten-und-abgleich-mit-a1)
3. [Deskriptiver Vergleich der Auflösungen](#3-deskriptiver-vergleich-der-auflösungen)
4. [Sensitivität gegenüber dem Blockbeginn](#4-sensitivität-gegenüber-dem-blockbeginn)
5. [Modelle und Schätzung](#5-modelle-und-schätzung)
6. [Adjustierte Kreistyp-Kontraste](#6-adjustierte-kreistyp-kontraste)
7. [Residualdiagnostik und zeitabhängige Kreistyp-Muster](#7-residualdiagnostik-und-zeitabhängige-kreistyp-muster)
8. [Einschränkungen und weitere Analysen](#8-einschränkungen-und-weitere-analysen)
9. [Vorläufige Modellentscheidung](#9-vorläufige-modellentscheidung)

---

## 1. Forschungsfrage

Wie ändern sich Datenqualität, zeitliche Information und adjustierte Zusammenhänge zwischen dem BBSR-Kreistyp und der gemeldeten COVID-19-Inzidenz, wenn dieselben RKI-Daten je Meldewoche, Zweiwochenblock, Vierwochenblock oder Welle ausgewertet werden? Die Welle ist die Analyseeinheit des vorgeschlagenen Hauptmodells A1. Sie bündelt Fälle, verdeckt dabei aber Verlauf und Gipfel innerhalb einer Welle. Der Vergleich trennt deshalb **deskriptiven Informationsverlust**, **modellbasierte Schätzungen für dasselbe wellenbezogene Ziel** und **explorative Hinweise auf fehlende Modellstruktur**. Die Gründe für die ursprüngliche Welleneinteilung stehen im [A1-Gesamtbericht](modellauswahl/Modellauswahl_Gesamtbericht.md#5-zeitliche-einheit-wellen-statt-wochen).

## 2. Daten und Abgleich mit A1

| Merkmal | Umsetzung |
|---|---|
| Stichprobe | W1–W8 mit 132 Meldewochen und 400 Kreisen. Die sieben A1-Altersgruppen sind 0–5, 6–17, 18–39, 40–59, 60–69, 70–79 und 80+. |
| Ausgangsdaten | Die originalen RKI-Fallzahl-, Inzidenz- und Bevölkerungstabellen wurden mit der vorhandenen A1-Aufbereitung in einem temporären Verzeichnis verarbeitet. Die 12 Berliner Bezirke wurden wie in A1 zu einem Kreis zusammengefasst. |
| Fehlende Angaben | Fälle ohne Altersangabe wurden proportional zur Altersverteilung der bekannten Fälle derselben Kreis-Woche zugerechnet, soweit bekannte Fälle vorlagen. In W1–W8 waren das 31.060 Fälle zu 38.089.810 Fällen mit bekannter Altersangabe. Fehlende Einzelalters-Bevölkerungszellen wurden nach der ursprünglichen A1-Regel aus benachbarten Jahren ergänzt. |
| Vergleichsskala | Blockexposition = Summe der RKI-Wochenbevölkerungen in Personenwochen. Für deskriptive Raten wird die Fallzahl durch die Blockexposition geteilt und mit 100.000 multipliziert. So bleiben unterschiedlich lange Blöcke vergleichbar. |
| Blockgrenzen | Die regulären Raster beginnen am jeweiligen Wellenanfang und überschreiten keine Wellengrenze. Kürzere Endblöcke bleiben mit ihrer tatsächlichen Exposition enthalten. |

Wöchentliche Fallzahlen und Bevölkerungen stimmten in allen eingeschlossenen Zellen exakt mit den gespeicherten A1-Eingaben überein. Die direkte Aggregation je Kreis, Alter und Welle reproduzierte die Fallzahl, mittlere Bevölkerung, Wochenzahl und kumulative Inzidenz von A1 exakt. Beim erneuten Aufsummieren der Zwei- bzw. Vierwochenblöcke blieben lediglich numerische Rundungsabweichungen in der Größenordnung von $10^{-11}$ Fällen und $10^{-8}$ Personenwochen je Kreis-Alter-Wellen-Zelle. Die statistische Einheit ändert sich mit der Blocklänge, die Abdeckung der zugrunde liegenden Wochen bleibt vollständig. [RKI-Wiederholung](../results/Zeitliche_Aufloesung/rki_replay_audit.csv) · [Abgleich aller Auflösungen](../results/Zeitliche_Aufloesung/a1_reconciliation.csv) · [Blockkalender](../results/Zeitliche_Aufloesung/bin_calendar.csv) · [Aufbereitungsskript](../Scripts/Zeitliche_Aufloesung/replay_rki.R)

## 3. Deskriptiver Vergleich der Auflösungen

### 3.1 Fallzahl, Exposition und Zählunsicherheit

| Auflösung | Zeitblöcke | Kreis-Alter-Block-Zellen | Ohne Fall | Unter 5 Fällen | Median der Fallzahl | Median der Personenwochen |
|---|---:|---:|---:|---:|---:|---:|
| Woche | 132 | 369.600 | 6,81 % | 20,80 % | 24 | 18.938 |
| Zwei Wochen | 68 | 190.400 | 4,56 % | 13,94 % | 46 | 36.318 |
| Vier Wochen | 36 | 100.800 | 1,92 % | 7,89 % | 85 | 67.873 |
| Welle | 8 | 22.400 | 0,42 % | 2,18 % | 460,10 | 303.576 |

Die Anteile beziehen sich auf Zellen. Die Tabelle im Repo enthält zusätzlich dauergewichtete Anteile, Quantile und Ergebnisse nach Welle, Alter und tatsächlicher Blocklänge. In **W1** blieben selbst in Vierwochenblöcken **45,2 %** der Zellen unter fünf Fällen (Woche **73,4 %**, Welle **17,0 %**). Aggregation verbessert die Fallzahlbasis damit besonders in frühen oder dünn besetzten Zeitabschnitten. [Abdeckung, Fallzahlen und Exposition](../results/Zeitliche_Aufloesung/coverage_counts_exposure.csv)

![Mittelwert und Varianz der gemeldeten Fälle mit bekannter Altersangabe](../results/Zeitliche_Aufloesung/count_mean_variance.png)

**Was die Abbildung zeigt.** Je Welle, Altersgruppe, Kreistyp und Block werden Mittelwert und Varianz der Fallzahlen über Kreise verglichen. Die Diagonale markiert Gleichheit von Mittelwert und Varianz. Auch beim Vergleich mit einem gemeinsamen, über die tatsächliche Exposition gewichteten Rate-Niveau lag der mediane Pearson-Streuungsquotient über eins (Woche **8,62**, Zweiwochenblöcke **14,03**, Vierwochenblöcke **21,57**, Welle **62,39**). Das ist ein deskriptiver Hinweis auf Heterogenität zwischen den Kreisen und lässt sich nicht unmittelbar als Dispersion eines adjustierten Modells lesen. 95-%-Poisson-Intervalle für die ganzzahligen Fälle mit bekannter Altersangabe isolieren die Zählunsicherheit unter einer Poisson-Annahme. Die mediane Breite auf der Personenwochenskala sank von **105,3** in Wochenzellen auf **55,2** in Vierwochenzellen und **27,1** in Wellenzellen. Meldeänderungen, Zuordnungsunsicherheit und Restabhängigkeit sind darin nicht enthalten. [Mittelwert-Varianz-Vergleich](../results/Zeitliche_Aufloesung/count_mean_variance_summary.csv) · [Zählintervalle](../results/Zeitliche_Aufloesung/coverage_counts_exposure.csv)

### 3.2 Zeitverlauf und deskriptive Kreistyp-Kontraste

![Wocheninzidenz nach Altersgruppe und BBSR-Kreistyp](../results/Zeitliche_Aufloesung/weekly_incidence.png)

**Was die Abbildung zeigt.** Die Kurven geben gepoolte Raten je 100.000 Personenwochen nach Altersgruppe und Kreistyp wieder. Unterbrechungen trennen die in A1 eingeschlossenen Wellen. Auf der Pseudo-Log-Skala bleiben auch Nullraten sichtbar. Damit lassen sich kurzfristige Verläufe und mögliche Unterschiede innerhalb einer Welle erkennen, die aus der Wellensumme allein nicht ablesbar sind. [Raten nach Welle, Alter und Kreistyp](../results/Zeitliche_Aufloesung/incidence_by_kreistyp.csv)

Für T2–T4 gegenüber T1 (kreisfreie Großstadt) wurden unadjustierte log-Ratenverhältnisse berechnet. Einseitige Nullraten führen zu unendlichen log-Verhältnissen. Bei zwei Nullraten ist der Kontrast undefiniert. Die Richtungswechsel wurden für 168 Reihen aus Welle × Altersgruppe × Kreistyp-Kontrast gezählt. Exakte bedingte Zählintervalle verwenden ganzzahlige Fälle mit bekannter Altersangabe. Der Kreis-Bootstrap verwendet die A1-Fälle und zieht innerhalb der Kreistypen ganze Kreisverläufe. Beide Intervallverfahren berücksichtigen bei der Suche nach Richtungswechseln mehrere Blöcke innerhalb derselben Reihe.

| Auflösung | Deskriptiver Richtungswechsel | Beide Richtungen durch Zählintervalle gestützt | Auch durch Kreis-Bootstrap gestützt |
|---|---:|---:|---:|
| Woche | 136 | 95 | 44 |
| Zwei Wochen | 126 | 90 | 42 |
| Vier Wochen | 109 | 82 | 44 |

Die Wellensumme erlaubt keinen Richtungswechsel *innerhalb* der Welle. Die Unterschiede zwischen den Zählintervallen und dem Kreis-Bootstrap zeigen, wie empfindlich die Bewertung auf die Berücksichtigung der Kreis-Heterogenität reagiert. Die verbleibenden Richtungswechsel sind mit einem reinen Zählrauschen schwerer zu erklären. Ihre Ursachen können aus den unadjustierten Reihen und dem Bootstrap ohne räumliches Abhängigkeitsmodell nicht abgeleitet werden. [Kontraste und Intervalle je Block](../results/Zeitliche_Aufloesung/log_irr_by_bin.csv) · [Richtungswechsel und Vergleich mit disjunkten Restwochen](../results/Zeitliche_Aufloesung/log_irr_variation.csv)

### 3.3 Kreisrangfolge und Gipfel

![Spearman-Rangkorrelationen mit Gesamtwelle und disjunkten Restwochen](../results/Zeitliche_Aufloesung/kreis_rank_stability.png)

**Was die Abbildung zeigt.** Die Rangfolge der 400 Kreise wurde je Welle und Alter anhand ihrer Inzidenz verglichen. Gegenüber der *Gesamtwelle* stieg die mediane Spearman-Korrelation von **0,561** (Woche) über **0,626** (zwei Wochen) auf **0,703** (vier Wochen). Der Block ist dabei Teil seines Vergleichszeitraums. Gegenüber den *übrigen, disjunkten Wochen* lagen die Mediane bei **0,486**, **0,503** und **0,476**. Die Rangfolge wird somit bei einer gröberen Auflösung im Vergleich mit disjunkten Abschnitten nicht durchgängig stabiler. Auch diese Korrelationen beschreiben beobachtete, teils gebundene Ränge bei niedrigen Fallzahlen. [Rangkorrelationen nach Block](../results/Zeitliche_Aufloesung/kreis_rank_stability.csv) · [Zusammenfassung](../results/Zeitliche_Aufloesung/kreis_rank_summary.csv)

Als ergänzende Diagnose wurde je Welle und Altersgruppe die maximale Blockrate mit dem Wochenmaximum verglichen, sowohl je Kreistyp als auch über alle Kreise. Im Median blieben **95,0 %** der wöchentlichen Gipfelhöhe bei zwei Wochen, **84,9 %** bei vier Wochen und **52,7 %** bei der Wellenrate erhalten. Der ausgewählte Gipfelblock enthielt eine Woche des Wochenmaximums in **89,3 %** bzw. **81,4 %** der Zwei- bzw. Vierwochenreihen. Die Welle liefert keinen inneren Gipfelzeitpunkt. Meldeverschiebungen und zufällige Einzelspitzen begrenzen die Interpretation der Gipfel als Zeitpunkte tatsächlicher Infektionen. [Gipfelhöhe, Zeitfenster und Bindungen](../results/Zeitliche_Aufloesung/peak_incidence_timing.csv)

## 4. Sensitivität gegenüber dem Blockbeginn

Die Vierwochenblöcke wurden je Welle um null bis drei Wochen verschoben. Die Wellengrenzen blieben fest, beide Randstücke wurden mit ihrer tatsächlichen Länge und Exposition einbezogen. Fallzahlen und Personenwochen blieben bis auf Rundungsgenauigkeit erhalten. So lässt sich prüfen, welchen Anteil die Rasterlage an deskriptiven Unterschieden hat.

| Verschiebung | Zellen unter 5 Fällen | Nur volle Blöcke unter 5 Fällen | Reihen mit Richtungswechsel (von 168) | Kalenderwochen-Kontraste mit anderem Vorzeichen als im Ausgangsraster |
|---|---:|---:|---:|---:|
| 0 Wochen | 7,89 % | 5,18 % | 109 | 0 von 2.772 |
| 1 Woche | 14,48 % | 4,62 % | 117 | 297 von 2.772 |
| 2 Wochen | 12,97 % | 4,90 % | 112 | 349 von 2.772 |
| 3 Wochen | 8,67 % | 5,61 % | 112 | 287 von 2.772 |

Der Anteil niedriger Fallzahlen schwankt vor allem bei Einbezug der kürzeren Randblöcke. Je vergleichbarem Kalenderwochen-Kontrast wurden etwa **10–13 %** der Vorzeichen gegenüber dem Ausgangsraster anders zugeordnet. Die mediane absolute log-IRR-Änderung in den drei verschobenen Rastern lag bei etwa **0,039 bis 0,060**. Die Rasteranalyse ist deskriptiv. Für C1 wurde die vorab verwendete Ausrichtung am Wellenanfang übernommen. Die adjustierte Empfindlichkeit von C1 gegenüber dem Blockbeginn bleibt offen. [Rastervergleich](../results/Zeitliche_Aufloesung/temporal_models/alignment_summary.csv) · [Abgleich nach Welle](../results/Zeitliche_Aufloesung/temporal_models/alignment_coverage_by_wave.csv) · [Kontraste](../results/Zeitliche_Aufloesung/temporal_models/alignment_contrasts.csv)

## 5. Modelle und Schätzung

Die Modelle werden je Welle separat geschätzt. Sei $Y_{kab}$ die Fallzahl in Kreis $k$, Alter $a$ und Block $b$, $P_{kat}$ die RKI-Bevölkerung in Woche $t$ und $E_{kab}=\sum_{t\in b}P_{kat}$ die Personenwochen-Exposition. Für B1 und C1 lautet die Spezifikation

$$
Y_{kab}\mid u_k\sim\mathrm{NB2}(\mu_{kab},\theta_a),
\qquad
\log\mu_{kab}=\log E_{kab}+\alpha_a+\eta_{ab}
+\beta_{a,\mathrm{Typ}(k)}+\gamma_{a,\mathrm{Land}(k)}
+\boldsymbol{\delta}_a^\top\mathbf{x}_k+\lambda_a u_k.
$$

Der Erwartungswert ist $\mu_{kab}$ und die bedingte Varianz $\mu_{kab}+\mu_{kab}^2/\theta_a$. Der normalverteilte Kreis-Faktor $u_k\sim N(0,1)$ ist derselbe über alle Alter und Blöcke des Kreises innerhalb der Welle. Er wirkt mit der jeweiligen Ladung $\lambda_a$ (Rang 1). Die $\eta_{ab}$ sind kategoriale altersgruppenspezifische Zeitbaselines mit dem ersten Block als Referenz. Der Kreistyp-Kontrast $\beta$ bleibt innerhalb der Welle konstant. Bundesland und die A1-Kovariaten SGB-II, Anteil 65+ und log Tourismus sind altersgruppenspezifisch adjustiert. T1 ist der Referenztyp.

| Modell | Zeiteinheit | Offset | Zeitbaseline |
|---|---|---|---|
| A1 | Wellenfallzahl je Kreis und Alter | Logarithmus der mittleren Wochenbevölkerung der Welle | Altersgruppenspezifisches Niveau je Welle |
| B1 | Meldewoche | Logarithmus der RKI-Wochenbevölkerung | Alter × Woche |
| C1 | Vierwochenblock, Randblöcke mit tatsächlicher Dauer | Logarithmus der tatsächlichen Personenwochen | Alter × Block |

A1 hat in der Gleichung eine Beobachtung je Kreis, Alter und Welle, und $\eta_{ab}$ entfällt. Die NB2-Varianz und der Rang-1-Kreis-Effekt bleiben in allen Modellen erhalten. B1 und C1 übernehmen dieselben 154 A1-Spalten der festen Modellmatrix. Pro Welle kommen $7(B-1)$ Zeitparameter für $B$ Blöcke hinzu. Die Modelle nehmen bedingt auf den Kreis-Faktor unabhängige Zählbeobachtungen an. Eine separate zeitliche oder räumliche Kovarianzstruktur wurde in diesem Schritt nicht geschätzt. [A1-Spezifikation](../Scripts/modellauswahl/22_main_model_tmb.R) · [Stichprobe und Design](../Scripts/Zeitliche_Aufloesung/temporal_inputs.R)

### Konvergenz und Rechenzeit

Die Anpassung erfolgte mit `glmmTMB`, NB2 und Maximum Likelihood mit Laplace-Approximation für die Zufallseffekte. Für B1 und C1 wurden eine dünn besetzte feste Modellmatrix und die Profilierung der festen Effekte verwendet. Alle 16 protokollierten Anpassungen hatten im ersten protokollierten Optimierungslauf Code 0 und eine positiv definite Hessematrix. Die A1-Randregel für $\theta$ war vorgesehen und musste bei B1 und C1 nicht angewendet werden.

| Modell | Konvergierte Fits | Feste Modellterme je Welle | Laufzeit je Fit in Sekunden, Median [Min; Max] |
|---|---:|---:|---:|
| B1 | 8/8 | 224–301 | 378,5 [136,7; 585,5] |
| C1 | 8/8 | 168–189 | 87,9 [39,7; 169,6] |

Die Laufzeiten stammen aus den gespeicherten Versuchen und hängen von Wellenlänge, Rechenumgebung und Parallelbetrieb ab. Sie sind kein kontrollierter Laufzeitbenchmark. Die gespeicherten Likelihoods beziehen sich auf unterschiedlich aggregierte Beobachtungen und wurden nicht für einen auflösungsübergreifenden AIC-Vergleich verwendet. [Schätzskript](../Scripts/Zeitliche_Aufloesung/fit_temporal.R) · [Optimierungsprotokoll](../results/Zeitliche_Aufloesung/temporal_models/fit_attempts.csv) · [Fit-Status](../results/Zeitliche_Aufloesung/temporal_models/fit_status.csv)

## 6. Adjustierte Kreistyp-Kontraste

Für alle drei Modelle wurden die marginal erwarteten Fallzahlen auf dasselbe wellenbezogene Ziel gebracht. Bei B1 und C1 gingen die erwarteten Fallzahlen aller Blöcke in die Wellensumme ein. Der Erwartungswert integriert den Kreis-Faktor über $\exp(\lambda_a^2/2)$. Für jede alternative Kreistyp-Zuordnung wurde die erwartete Wellenfallzahl durch dieselbe Wellenexposition geteilt und anschließend gleichgewichtet über die Kreisprofile gemittelt. Der Quotient gegenüber T1 entspricht wegen des innerhalb der Welle konstanten log-Kontrasts $\exp(\beta_{a,\mathrm{Typ}})$. Die 95-%-Wald-KI beruhen auf modellbasierten Standardfehlern und sind punktweise.

![Vergleich der adjustierten log-IRR von B1 und C1 mit A1](../results/Zeitliche_Aufloesung/temporal_models/wave_target_irr.png)

| Vergleich mit A1 | Median der absoluten log-IRR-Abweichung | Maximum | Median des SE-Verhältnisses | Überlappende KI | Gleiche punktweise Entscheidung zu IRR = 1 |
|---|---:|---:|---:|---:|---:|
| B1 | 0,0111 | 0,0437 | 1,005 | 168/168 | 148/168 |
| C1 | 0,0146 | 0,0759 | 1,094 | 168/168 | 143/168 |

**Einordnung.** Die Punktschätzer liegen auf dem gemeinsamen Ziel überwiegend nahe beieinander. So beträgt in W1 für 0–5 Jahre das IRR T3 gegenüber T1 **0,765** (A1), **0,769** (B1) bzw. **0,748** (C1). Entscheidungen einzelner KI wechseln dennoch. Die Überlappung beschreibt die sichtbare Übereinstimmung der Intervalle. Eine Äquivalenzaussage erfordert eine vorab festgelegte Relevanzgrenze und eine Inferenz, welche die gemeinsame Datenbasis der Schätzer berücksichtigt. Die nachfolgende Residualdiagnostik begrenzt zudem die Interpretation der modellbasierten Standardfehler. [Standardisierte Wellenraten und IRR](../results/Zeitliche_Aufloesung/temporal_models/wave_target_irr.csv) · [Gepaarte Gegenüberstellung](../results/Zeitliche_Aufloesung/temporal_models/wave_irr_comparison.csv)

## 7. Residualdiagnostik und zeitabhängige Kreistyp-Muster

### 7.1 Zeitliche Abhängigkeit

![Residualkorrelation nach tatsächlichem Kalenderabstand](../results/Zeitliche_Aufloesung/temporal_models/calendar_acf.png)

Die bedingten Pearson-Residuen wurden je Alter und Zeitraum über Kreise zentriert. Verglichen wurden Paare desselben Kreises innerhalb derselben Welle, gruppiert nach dem tatsächlichen Abstand der Blockmitten. In C1 liegen beispielsweise in W1 die beobachteten Zeitabstände bei **24,5**, **28** und **52,5 Tagen**. Die punktweisen Kreis-Bootstrap-KI halten die Zeitpaare jedes Kreises zusammen. Sie berücksichtigen räumliche Abhängigkeit und Unsicherheit der erneuten Schätzung nicht.

Bei **sieben Tagen** betrug die mediane Residualkorrelation in B1 **0,449**. Bei **28 Tagen** lag sie in C1 bei **0,138**, mit positiven und negativen Werten je Welle und Alter. Die höheren Auflösungen und tatsächlichen Zeitabstände müssen bei diesem Vergleich gemeinsam berücksichtigt werden. Die Korrelationen betreffen verschiedene Beobachtungseinheiten. Ein kleinerer 28-Tage-Wert belegt weder Unabhängigkeit noch einen gleich großen Rückgang der Korrelation bei gleichem Abstand. Das Ergebnis stützt die Prüfung einer zeitlichen Abhängigkeitsstruktur. Für A1 lässt sich aus einer aggregierten Beobachtung je Kreis, Alter und Welle keine innerwellige ACF bestimmen. [ACF mit Kalenderabständen und Bootstrap-KI](../results/Zeitliche_Aufloesung/temporal_models/calendar_acf.csv)

### 7.2 Raum, Altersgruppen und Dispersion

Für den gemeinsamen Wellenvergleich wurden die bedingten Residuen je Kreis und Alter als Summe der Fallzahldifferenzen geteilt durch die Wurzel der summierten bedingten NB2-Varianzen berechnet. Diese Standardisierung verwendet die im Modell angenommene bedingte Unabhängigkeit. Für Moran’s I wurden die standardisierten Wellenresiduen über Alter gemittelt. Die Nachbarschaft ist zeilenstandardisiert und die einseitigen Permutations-p-Werte sind explorativ.

| Modell | Mittleres Moran’s I | Wellen mit Permutations-p < 0,05 | Mittlere absolute Residualkorrelation zwischen Altersgruppen | Median der mittleren quadrierten Pearson-Residuen je Welle und Alter |
|---|---:|---:|---:|---:|
| A1 | 0,132 | 7/8 | 0,268 | 0,971 |
| B1 | 0,597 | 8/8 | 0,325 | 1,106 |
| C1 | 0,602 | 8/8 | 0,344 | 1,029 |

Die höhere räumliche Bündelung der summierten Residuen in B1 und C1 zeigt, dass feinere Zeitbaselines regionale Muster nicht vollständig erfassen. Die Diagnose kann räumliche Effekte nicht von räumlich unterschiedlichen Zeitverläufen trennen. Die verbleibenden Korrelationen zwischen Altersgruppen begrenzen die Aussagekraft des Rang-1-Effekts. Mittlere quadrierte Pearson-Residuen nahe eins sind mit einer brauchbaren Streuung im Median vereinbar, belegen jedoch keine vollständige Kalibrierung. [Moran’s I je Welle](../results/Zeitliche_Aufloesung/temporal_models/moran_wave.csv) · [Moran’s I je Block](../results/Zeitliche_Aufloesung/temporal_models/moran_by_bin.csv) · [Alterskorrelationen](../results/Zeitliche_Aufloesung/temporal_models/cross_age_wave.csv) · [Dispersion nach Alter](../results/Zeitliche_Aufloesung/temporal_models/dispersion_by_age.csv)

### 7.3 Exploratives Screening zeitabhängiger Kreistyp-Kontraste

Je Altersgruppe und Block wurde das Verhältnis beobachteter zu bedingt erwarteten Fällen je Kreistyp gegenüber T1 verglichen. Ein Wert der logarithmierten Verhältnisgröße von null entspricht gleicher relativer Kalibrierung. Kreisverläufe wurden im Bootstrap innerhalb ihres Typs gemeinsam gezogen. Die Perzentilgrenzen berücksichtigen mehrere Blöcke innerhalb derselben Reihe. In **67/168** B1- und **64/168** C1-Reihen stützten die Intervalle in verschiedenen Blöcken Abweichungen in beide Richtungen. Die Screening-Befunde sprechen für eine gezielte Prüfung zeitabhängiger Kreistyp-Kontraste. Die Intervalle bedingen auf den angepassten Mittelwerten und berücksichtigen weder räumliche Abhängigkeit noch Mehrfachvergleiche zwischen Reihen. Sie sind keine formalen Tests geschätzter Zeitinteraktionen. [Kalibrierung je Block](../results/Zeitliche_Aufloesung/temporal_models/time_kreistyp_calibration.csv) · [Screening je Reihe](../results/Zeitliche_Aufloesung/temporal_models/time_kreistyp_summary.csv) · [Diagnoseskript](../Scripts/Zeitliche_Aufloesung/diagnose_temporal.R)

## 8. Einschränkungen und weitere Analysen

- **Zielgröße.** Ausgewertet werden gemeldete Fälle je Kreis. Meldeverzug oder Änderungen des Testverhaltens können kurzfristige Muster erzeugen. A1 liefert wellenbezogene Zusammenhänge. Unterschiede zwischen Modellen oder Wellen sind keine kausalen Effekte.
- **Datenbasis.** W1 bleibt selbst nach Vierwochenaggregation dünn. Die bevölkerungsbezogenen Expositionen und anteiligen Alterszuordnungen sind gemeinsame Annahmen. Durch die anteilige Zuordnung sind einige modellierte Fallzahlen nicht ganzzahlig. Für die NB2-Likelihood wird die kontinuierliche Auswertung auf diesen Fallzahlen wie in A1 verwendet.
- **Zuerst Abhängigkeit prüfen.** Für B1 bietet sich die Prüfung einer AR(1)-Struktur für den wöchentlichen Kreis-Verlauf an. Für C1 kommt eine kontinuierliche Zeitkorrelation infrage, die tatsächliche Kalenderabstände und ungleiche Randblocklängen berücksichtigt. Räumliche Struktur und räumlich unterschiedliche Zeitverläufe sind getrennte Ansatzpunkte. Anschließend lassen sich die 95-%-KI und die Robustheit der wellenbezogenen IRR erneut bewerten.
- **Danach Zeitinteraktionen gezielt prüfen.** Für ausgewählte, vorab begründete Altersgruppen und Wellen können zeitvariable Kreistyp-Kontraste geprüft und bei C1 über mehrere Blockausrichtungen verglichen werden. Vorhersagegüte wäre in einer eigenen zeitlich oder räumlich blockierten Validierung zu untersuchen. Diese Erweiterungen wurden im vorliegenden Vergleich nicht geschätzt. [Methodische Grenzen im Ausgabeverzeichnis](../results/Zeitliche_Aufloesung/temporal_models/analysis_notes.csv)

## 9. Vorläufige Modellentscheidung

| Ansatz | Rolle | Begründung und Geltungsbereich |
|---|---|---|
| **A1** | **Vorläufiges Hauptmodell für wellenbezogene Inferenz** | Entspricht der Zielfrage nach wellenbezogenen altersabhängigen Kreistyp-Kontrasten. Die Fallzahlbasis ist auf dieser Ebene weniger dünn und die adjustierten IRR ändern sich beim Wechsel zu B1 oder C1 im Median wenig. Räumliche Restabhängigkeit bleibt zu berücksichtigen. |
| **B1** | **Sensitivitätsanalyse auf Wochenebene und Diagnose kurzfristiger Dynamik** | Erhält den Zeitverlauf und identifiziert deutliche serielle Restabhängigkeit. Einzelne Wochenkontraste und ihre Unsicherheit erfordern eine erweiterte Abhängigkeitsmodellierung. |
| **C1** | **Sensitivitätsanalyse mit Vierwochenblöcken und Analyse innerwelliger Muster** | Glättet die dünnen Wochenzählungen bei weiterhin mehreren Zeitpunkten je Welle. Die Rasterlage kann deskriptive Kreistyp-Kontraste verändern, und räumliche sowie zeitliche Residualmuster bleiben bestehen. |
| **Zweiwochenblöcke** | **Deskriptive Ergänzung für Timing und Spitzen** | Zeitlich näher am Wochenmaximum als Vierwochen- und Wellenauswertungen. Ein zusätzliches NB2-Modell auf dieser Auflösung wurde hier nicht geschätzt. |

Die Vergleichsschritte und Abhängigkeiten zwischen Skripten sind in der [RKI-Aufbereitung](../Scripts/Zeitliche_Aufloesung/replay_rki.R), im [deskriptiven Vergleich](../Scripts/Zeitliche_Aufloesung/compare_resolutions.R), in der [Rasteranalyse](../Scripts/Zeitliche_Aufloesung/alignment_sensitivity.R), in der [Schätzung](../Scripts/Zeitliche_Aufloesung/fit_temporal.R) und in der [Diagnostik](../Scripts/Zeitliche_Aufloesung/diagnose_temporal.R) abgelegt. Die berichteten Modellvergleiche beruhen auf den gespeicherten Fits und Ergebnissen.
