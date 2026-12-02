# Modellvergleich von A1 und gaußschen linearen Mischmodellen

In diesem Vergleich bezeichnet „A1“ den damaligen Referenzfit mit altersspezifischen Ladungen des Kreis-Faktors (A1_Faktor). Das aktuelle A1 mit gemeinsamem Kreis-Intercept $\gamma_k$ steht in [Abschnitt 9 des Gesamtberichts](modellauswahl/Modellauswahl_Gesamtbericht.md#9-der-modellvorschlag-a1-schritt-für-schritt).

## 0. Kurzfassung

Wir haben geprüft, wie stark die Ergebnisse zum Zusammenhang zwischen **BBSR-Kreistyp und gemeldeter COVID-19-Inzidenz** von der Modellfamilie abhängen. A1 und vier gaußsche lineare Mischmodelle (LMM) verwenden je Welle dieselben 2.800 Beobachtungen und 154 feste Modellterme. Die Modelle unterscheiden sich in Zielskala, Varianzannahmen und teilweise im Kreis-Zufallseffekt.

- **Hauptmodell A1.** Das negativ-binomiale Modell berücksichtigt die RKI-Bevölkerung als Offset und modelliert altersgruppenspezifische Überdispersion. Im gepaarten Kreis-CV lag der mittlere absolute Fehler um **1,68 Fälle je 100.000** unter dem von LMM4 (räumlich adjustiertes 95-%-KI für die Differenz A1 minus LMM4 **[−2,40; −0,95]**). Das sind rund **0,25 %** des MAE von LMM4. Die Unterschiede in RMSE und Intervallabdeckung waren beim gewählten räumlichen Hauptband von 200 km nicht eindeutig.
- **Sensitivitätsanalyse LMM4.** Es übernimmt den Rang-1-Kreis-Effekt von A1 für die logarithmierte Inzidenz und erlaubt eine eigene Residualvarianz je Altersgruppe. A1 und LMM4 ergaben auf der relativen und der absoluten Skala in allen acht Wellen dieselben Holm-adjustierten Testentscheidungen. Alle fünf größten Abweichungen einzelner IRR traten in **W1** bei den Altersgruppen 0–5 oder 6–17 auf. Räumliche Abhängigkeit blieb in beiden Modellen bestehen. [Gepaarte CV-Ergebnisse](../results/Modellvergleich/comparison/a1_vs_lmm4/cv_paired_summary.csv) · [Effektvergleich](../results/Modellvergleich/comparison/a1_vs_lmm4/log_irr_agreement_and_ci_widths.csv) · [Test- und Raumdiagnostik](../results/Modellvergleich/comparison/a1_vs_lmm4/holm_and_moran.csv)

## Inhalt

1. [Fragestellung](#1-fragestellung)
2. [Daten und Vergleichbarkeit](#2-daten-und-vergleichbarkeit)
3. [Modelle und Schätzung](#3-modelle-und-schätzung)
4. [Modellauswahl und Residualdiagnostik](#4-modellauswahl-und-residualdiagnostik)
5. [Vorhersage für ausgelassene Kreise](#5-vorhersage-für-ausgelassene-kreise)
6. [Kreistyp-Kontraste und gemeinsame Tests](#6-kreistyp-kontraste-und-gemeinsame-tests)
7. [Abweichungen in W1](#7-abweichungen-in-w1)
8. [Korrektur und Reproduzierbarkeit](#8-korrektur-und-reproduzierbarkeit)
9. [Einschränkungen und offene Fragen](#9-einschränkungen-und-offene-fragen)
10. [Modellentscheidung](#10-modellentscheidung)

---

## 1. Fragestellung

Unterscheidet sich der adjustierte Zusammenhang zwischen Kreistyp und gemeldeter Inzidenz nach Altersgruppe, und wie stabil ist diese Aussage bei einem Wechsel von einem Zählmodell zu einem gaußschen Mischmodell? Die vier LMM-Varianten trennen drei Entscheidungen, die den Vergleich beeinflussen können. Geprüft werden eine eigene Residualvarianz je Altersgruppe, die Transformation der Inzidenz und unterschiedliche Ladungen des Kreis-Faktors. Anpassungsgüte, Vorhersagefehler für ausgelassene Kreise und Übereinstimmung der adjustierten Kreistyp-Kontraste beantworten dabei jeweils eine andere Frage. Die Auswahl von A1, die Wellendefinition und die Aufbereitung der Ausgangsdaten sind im [A1-Gesamtbericht](modellauswahl/Modellauswahl_Gesamtbericht.md) dokumentiert.

## 2. Daten und Vergleichbarkeit

| Merkmal | Umsetzung |
|---|---|
| Beobachtungseinheit | Ein Kreis × eine Altersgruppe × eine Welle. 400 Kreise, sieben Altersgruppen und acht Wellen ergeben 22.400 Zeilen, davon 2.800 je Welle und Modell. |
| Wellen und Altersgruppen | W1–W8 wie in A1, von der Meldewoche ab 02.03.2020 bis zur letzten W8-Meldewoche ab 06.03.2023. Altersgruppen 0–5, 6–17, 18–39, 40–59, 60–69, 70–79 und 80+. |
| Fälle und Bevölkerung | Fallzahlsumme der Welle und mittlere RKI-Wochenbevölkerung der Welle je Kreis und Alter. Inzidenz = Fälle / RKI-Bevölkerung × 100.000. A1 nutzt die Bevölkerung im Offset, die LMM über den Inzidenznenner. Die LMM sind ungewichtet. |
| Kreistyp und Bundesland | BBSR-Kreistyp T1 kreisfreie Großstadt (Referenz), T2 städtischer Kreis, T3 ländlicher Kreis mit Verdichtungsansätzen und T4 dünn besiedelter ländlicher Kreis. Bundesland als fester Effekt. |
| Kovariaten | Je Kreis Zeitmittel 2020–2023. SGB-II-Empfänger je 1.000 Einwohner, Anteil 65+ und Logarithmus des Zeitmittels der Übernachtungen je Einwohner. Alle drei Kreismerkmale sind z-standardisiert. |
| Fehlende Angaben | Die Aufbereitung von A1 wurde übernommen. Fälle ohne Altersangabe wurden proportional zu den bekannten Fällen innerhalb derselben Kreis-Woche aufgeteilt, soweit eine Altersverteilung vorlag. Fehlende Einzelalters-Bevölkerungszellen waren bereits interpoliert. Die Vergleichsstichprobe enthält keine zusätzlichen Ausschlüsse oder Imputationen. |

Geprüft wurden Zeilenidentität, Zielgrößen, RKI-Bevölkerung bzw. Offset, Kovariaten und die vollständige Modellmatrix. Je Welle entfallen von 154 Spalten sieben auf die altersgruppenspezifischen Niveaus, 21 auf Kreistyp, 105 auf Bundesland und 21 auf die drei Strukturmerkmale. Die vier LMM verwenden dieselben festen Effekte wie A1. [Ausgangsdaten](../data_processed/modellauswahl/covid_wave_kreis.rds) · [Wellengrenzen und LMM-Stichprobe](../results/Modellvergleich/sample_verification.csv) · [Stichprobenabgleich aller fünf Modelle](../results/Modellvergleich/comparison/comparison_sample_checks.csv)

## 3. Modelle und Schätzung

Für Kreis $k$ und Altersgruppe $a$ sei $C_{ka}$ die Fallzahl, $P_{ka}$ die RKI-Bevölkerung und $Y_{ka}=10^5C_{ka}/P_{ka}$ die kumulative Inzidenz. Der feste Prädiktor je Welle lautet

$$
\eta_{ka}=\alpha_a+\beta_{a,\mathrm{Typ}(k)}+
\gamma_{a,\mathrm{Land}(k)}+\boldsymbol{\delta}_a^\top\mathbf{x}_k.
$$

In R entspricht das `grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour)`. Bei einem gewöhnlichen Kreis-Intercept ist der Zufallseffekt $b_k\sim N(0,\tau^2)$. Bei Rang 1 lautet er $b_{ka}=\lambda_a u_k$ mit $u_k\sim N(0,1)$. Die sieben Altersgruppen teilen einen Kreis-Faktor, dessen Beitrag je Altersgruppe über die Ladung $\lambda_a$ skaliert wird.

| Modell | Bedingte Zielgröße und Mittelwert | Kreis-Effekt | Bedingte Varianz |
|---|---|---|---|
| LMM1 | $Y_{ka}\sim N(\eta_{ka}+b_k,\sigma^2)$ | gemeinsamer Intercept | ein $\sigma^2$ |
| LMM2 | $Y_{ka}\sim N(\eta_{ka}+b_k,\sigma_a^2)$ | gemeinsamer Intercept | eigenes $\sigma_a^2$ je Alter |
| LMM3 | $\log(1+Y_{ka})\sim N(\eta_{ka}+b_k,\sigma_a^2)$ | gemeinsamer Intercept | eigenes $\sigma_a^2$ je Alter |
| LMM4 | $\log(1+Y_{ka})\sim N(\eta_{ka}+\lambda_a u_k,\sigma_a^2)$ | Rang 1 | eigenes $\sigma_a^2$ je Alter |
| A1 | $C_{ka}\sim\mathrm{NB2}(\mu_{ka},\theta_a)$, $\log\mu_{ka}=\log P_{ka}+\eta_{ka}+\lambda_a u_k$ | Rang 1 | $\mu_{ka}+\mu_{ka}^2/\theta_a$ |

Die LMM setzen bedingt auf den Kreis-Effekt unabhängige gaußsche Fehler mit Mittelwert null voraus. A1 setzt stattdessen bedingt unabhängige NB2-Fallzahlen voraus. Die Modellierung behandelt Zufallseffekte verschiedener Kreise als unabhängig und ihre Verteilung als unabhängig von den festen Kovariaten. Die Diagnostik in Abschnitt 4 prüft Konsequenzen dieser Annahmen anhand der geschätzten Residuen.

Die Modelle wurden getrennt je Welle per Maximum Likelihood mit `glmmTMB` geschätzt. A1 integriert den Kreis-Effekt per Laplace-Approximation. Für die LMM wurde die gespeicherte Log-Likelihood gegen die exakte marginale gaußsche Log-Likelihood geprüft. Alle 32 gespeicherten LMM-Anpassungen hatten Optimierercode 0 und eine positiv definite Hessematrix. A1 übernimmt die Randregel aus dem Originalskript. In W4–W6 wurde $\theta$ für 40–59 Jahre auf $10^4$ fixiert. Die anteilige Alterszuordnung führt zu teilweise nicht ganzzahligen Fallzahlen, für die A1 die stetig fortgesetzte NB-Log-Likelihood auswertet. [LMM-Schätzung](../Scripts/Modellvergleich/fit_models.R) · [Originalskript A1](../Scripts/modellauswahl/22_main_model_tmb.R) · [Konvergenz](../results/Modellvergleich/convergence.csv) · [A1-Abgleich und Randregel](../results/Modellvergleich/comparison/a1_reproduction.csv)

## 4. Modellauswahl und Residualdiagnostik

### 4.1 Vergleich auf derselben Zielskala

| Vergleich | Befund | Folgerung für die LMM-Auswahl |
|---|---|---|
| LMM2 vs. LMM1, rohe Inzidenz | LMM2 hatte in 8/8 Wellen niedrigeres AIC und BIC. Der AIC-Vorsprung lag je Welle zwischen 253,8 und 2.066,4. | Eine gemeinsame Residualvarianz ist für die rohe Inzidenz zu restriktiv. |
| LMM4 vs. LMM3, `log1p`-Inzidenz | LMM4 hatte in 8/8 Wellen niedrigeres AIC (Vorsprung 33,0 bis 296,5) und in 6/8 niedrigeres BIC. | Die altersabhängigen Kreis-Ladungen verbessern die Anpassung. Die zusätzliche Komplexität wird vom BIC in zwei Wellen anders gewichtet. |

AIC und BIC werden nur innerhalb dieser Paare und derselben Welle verglichen. Ein Rang über rohe Inzidenz, Log-Inzidenz und NB2-Fallzahlen wäre mit den gespeicherten Likelihoods nicht aussagekräftig. Für die Auswahl von LMM4 als Sensitivitätsmodell sprechen zusätzlich die mit A1 vergleichbare Kreis-Struktur und die gemeinsame Bewertung auf der Inzidenzskala. [Informationskriterien](../results/Modellvergleich/comparison/information_criteria.csv)

### 4.2 Normalität, Altersstruktur und Raum

Die Residualdiagnostik prüft, ob Streuung und Abhängigkeitsstruktur empirisch plausibel sind. In W1 fiel die Schiefe der auf der jeweiligen Modellskala mit der geschätzten marginalen Kovarianz standardisierten Residuen von **5,65** (LMM1) über **2,76** (LMM2) auf **−0,97** (LMM4). Auch LMM4 zeigte damit eine Abweichung von der Normalität. Seine geschätzte bedingte Residual-SD auf der Log-Skala lag in W1 bei **1,27** für 0–5 und **0,14** für 40–59. Auf der Inzidenzskala ergaben sich im Vollfit 290 negative bedingte Mittelwerte unter LMM1 und 72 unter LMM2. Bei LMM3, LMM4 und A1 wurde kein negativer bedingter Mittelwert beobachtet. [LMM-Residualplots](../results/Modellvergleich/residual_plots.pdf) · [Varianzen nach Alter](../results/Modellvergleich/comparison/age_variance.csv) · [Residualvergleich](../results/Modellvergleich/comparison/residual_comparison.csv)

Für die gemeinsame Diagnose wurden bedingte Residuen auf der Inzidenzskala durch ihre modellbasierte Standardabweichung geteilt. Die über Wellen und Alterspaare gemittelte absolute Residualkorrelation innerhalb eines Kreises betrug **0,402** bei LMM1, **0,267** bei LMM4 und **0,268** bei A1. Die Kreis-Effekte erfassen damit einen Teil der Altersstruktur. Die verbleibenden Korrelationen zeigen, dass Rang 1 die Struktur nicht vollständig abbildet. [Korrelationen nach Alterspaar](../results/Modellvergleich/comparison/cross_age_residual_correlation.csv)

![Moran’s I der Kreis-Residuen über W1–W8](../results/Modellvergleich/comparison/moran_comparison.png)

**Was die Abbildung zeigt.** Moran’s I wurde für die je Kreis über sieben Altersgruppen gemittelten standardisierten Residuen berechnet. Verwendet wurden die zeilenstandardisierte Nachbarschaft aus A1 und 999 Permutationen für einen einseitigen Test auf positive Autokorrelation. Im Mittel über die Wellen lag $I$ bei **0,132** für A1 (0,040 bis 0,237) und **0,145** für LMM4 (0,076 bis 0,221). Die explorativen Permutations-p-Werte lagen in sieben bzw. acht Wellen unter 0,05. Ein Kreis-Faktor verbindet Altersgruppen desselben Kreises. Eine Abhängigkeit zwischen benachbarten Kreisen wird in beiden Modellen nicht parametrisiert. [Residualvergleich](../results/Modellvergleich/comparison/residual_comparison.csv)

**Zeitliche Abhängigkeit.** Die wöchentliche Dynamik ist in den Wellensummen aggregiert. In der getrennten Schätzung je Welle gibt es weder eine modellierte Korrelation zwischen Wellen noch einen Test auf zeitliche Residualautokorrelation. Wiederholte Beobachtungen desselben Kreises wurden für die gepaarte CV-Unsicherheit gemeinsam berücksichtigt. Aussagen über eine Veränderung des altersabhängigen Kreistyp-Effekts *zwischen* Wellen erfordern einen gemeinsamen Test, etwa im Ansatz Option D des A1-Gesamtberichts. [Option D](modellauswahl/Modellauswahl_Gesamtbericht.md#114-option-d-ein-modell-über-alle-wellen)

## 5. Vorhersage für ausgelassene Kreise

Die fünffache Kreuzvalidierung (CV) prüft die Vorhersage für Kreise, die in der jeweiligen Modellanpassung fehlen. Die fünf nach Bundesland geschichteten Folds wurden einmal festgelegt und für alle Wellen und Modelle verwendet. Alle Altersgruppen eines Kreises blieben zusammen. Zentrierung und Skalierung der Kovariaten wurden aus den Trainingskreisen bestimmt. Hamburg und Berlin blieben in der Faltzuordnung enthalten. Im jeweiligen Testfold ließ sich ihr Bundeslandeffekt aus den Trainingsdaten nicht schätzen, sodass sie für **alle** Modelle von der Bewertung ausgeschlossen wurden. Pro Modell wurden 398 Kreise und 22.288 Testbeobachtungen bewertet. [Fold-Zuordnung](../results/Modellvergleich/comparison/cv_folds.csv) · [Anpassung je Fold](../results/Modellvergleich/comparison/cv_fit_checks.csv) · [CV-Skript](../Scripts/Modellvergleich/grouped_cv.R)

Im ursprünglichen CV-Lauf wurde A1 je Trainingsfold nach seiner Randregel geschätzt. Für die LMM wurde die exakte marginale gaußsche Likelihood ausgewertet. Bei denselben Kreis-Prädiktoren in allen Altersgruppen lassen sich die altersabhängigen Mittelwertparameter per kleinster Quadrate bestimmen und die Kovarianzparameter anschließend optimieren. Die Umsetzung wurde an den gespeicherten Vollfits kontrolliert. [CV-Skript](../Scripts/Modellvergleich/grouped_cv.R)

Für einen neuen Kreis wurde über den Kreis-Faktor integriert. Mit $v_a=\operatorname{Var}(b_{ka})$ ist die marginale Rate unter A1 $10^5\exp(\eta_{ka}+v_a/2)$. Für LMM3 und LMM4 ergibt sich wegen der Log-Transformation $\exp(\eta_{ka}+(v_a+\sigma_a^2)/2)-1$. Damit wird der Erwartungswert auf der Inzidenzskala berechnet. Die Gauß-Quantile wurden aus der Verteilung für einen neuen Kreis bestimmt und bei LMM3/4 rücktransformiert. Für A1 wurden die NB2-Quantile der über den Kreis-Faktor gemischten Verteilung numerisch bestimmt. Die 95-%-Vorhersageintervalle sind punktweise und bedingen auf den geschätzten Parametern.

| Modell | MAE | RMSE | Bias | Abdeckung 95-%-Intervall | Negative Punktprognosen |
|---|---:|---:|---:|---:|---:|
| LMM1 | 664,44 | 1.166,12 | 2,35 | 93,22 % | 3 |
| LMM2 | 664,44 | 1.166,12 | 2,35 | 92,68 % | 3 |
| LMM3 | 662,13 | 1.170,76 | 8,01 | 92,96 % | 0 |
| LMM4 | 662,17 | 1.170,68 | 7,45 | 93,24 % | 0 |
| A1 | 660,50 | 1.169,51 | 2,98 | 93,34 % | 0 |

Alle Fehlermaße beziehen sich auf Fälle je 100.000. Bias ist Prognose minus Beobachtung. A1 hatte den niedrigsten MAE. LMM1 und LMM2 erzielten den niedrigsten RMSE. Bei der gemeinsamen festen Prädiktorstruktur je Alter fallen ihre Punktprognosen zusammen, während sich die geschätzte Streuung und die Intervalle unterscheiden. Mit 93,34 % erreichte selbst A1 die nominelle Abdeckung von 95 % nicht. Die untere Intervallgrenze lag bei LMM4 in 116 Fällen unter null und bei A1 in keinem Fall. [CV insgesamt](../results/Modellvergleich/comparison/cv_overall.csv) · [CV je Welle und Alter](../results/Modellvergleich/comparison/cv_by_wave_age.csv)

![Gepaarte MAE- und RMSE-Differenzen nach Welle und Alter](../results/Modellvergleich/comparison/a1_vs_lmm4/paired_cv_by_wave_age.png)

**Was die Abbildung zeigt.** Negative Differenzen bedeuten einen kleineren Fehler unter A1. Die punktweisen 95-%-KI beruhen auf gepaarten Fehlerbeiträgen je Kreis. Abhängigkeit zwischen verschiedenen Kreisen wird näherungsweise über abstandsgewichtete Kovarianzen der Kreisbeiträge berücksichtigt. Das Hauptband beträgt 200 km, zusätzlich wurden 100 und 300 km geprüft. A1 hatte den geringeren MAE in 49 von 56 Welle-Alter-Zellen. In acht Zellen lag das punktweise KI vollständig unter null. Über alle Altersgruppen war der MAE-Vorteil in W1 am stärksten (−6,57 je 100.000, 95-%-KI [−9,41; −3,72]). Insgesamt blieb der geringe MAE-Vorteil bei den drei Bandbreiten bestehen. Für den RMSE (−1,17, 95-%-KI bei 200 km [−2,45; 0,11]) hing die Abgrenzung von null von der Bandbreite ab. Der Abdeckungsvorteil von 0,10 Prozentpunkten war bei 200 km mit null vereinbar (95-%-KI [−0,14; 0,35]). Die Zellauswertungen sind explorativ und die Unsicherheit bezieht sich auf die vorliegenden Folds und Modellanpassungen. [Gepaarte CV-Tabelle](../results/Modellvergleich/comparison/a1_vs_lmm4/cv_paired_summary.csv) · [Kreisbezogene Fehlerdifferenzen](../results/Modellvergleich/comparison/a1_vs_lmm4/paired_kreis_errors.csv.gz)

## 6. Kreistyp-Kontraste und gemeinsame Tests

### 6.1 Vergleichbare Effekte und Konfidenzintervalle

Für jede Altersgruppe und Welle wurde die marginal erwartete Inzidenz unter jeder Kreistyp-Zuordnung über dieselben 400 Kreisprofile gleichgewichtet gemittelt. Bundesland und Strukturmerkmale blieben unverändert. Das **IRR** ist der Quotient dieser Raten für T2, T3 oder T4 gegenüber T1. Die **RD** ist die entsprechende Ratendifferenz in Fällen je 100.000. Dieser Schritt macht die Effekte der fünf Modelle auf derselben Skala vergleichbar. Die Standardisierung setzt zum Teil modellbasierte Vorhersagen für Kreistypen voraus, die im betreffenden Bundesland nicht beobachtet wurden. Die 95-%-KI sind punktweise Wald-Intervalle auf Basis der Delta-Methode und der Modellkovarianz. Das IRR-KI wird auf der Log-Skala berechnet und anschließend exponentiert. [Effekttabelle](../results/Modellvergleich/comparison/kreistyp_effects.csv) · [Berechnung](../Scripts/Modellvergleich/compare_models.R)

![Unterschiede der log-IRR zwischen A1 und LMM4 je Welle](../results/Modellvergleich/comparison/a1_vs_lmm4/log_irr_difference.png)

**Was die Abbildung zeigt.** Über 168 Kontraste betrugen die mittlere und mediane absolute log-IRR-Differenz **0,0209** und **0,0039**, die größte **0,5924**. In 163 von 168 Kontrasten lag das IRR in beiden Modellen auf derselben Seite von 1. Die punktweise Entscheidung, ob das KI 1 ausschließt, stimmte in 161 Fällen überein. Die modellbasierten KI überlappten in allen 168 Fällen. Das mediane paarweise Verhältnis der KI-Breiten A1/LMM4 betrug **0,988** auf der log-IRR-Skala und **0,986** für die RD. Überlappende KI und eine hohe Richtungsübereinstimmung sind deskriptive Befunde. Eine Äquivalenzgrenze wurde nicht festgelegt. [Übereinstimmung und KI-Breiten](../results/Modellvergleich/comparison/a1_vs_lmm4/log_irr_agreement_and_ci_widths.csv) · [Differenzen nach Alter und Welle](../results/Modellvergleich/comparison/a1_vs_lmm4/log_irr_difference_by_age.png)

### 6.2 Gemeinsamer Test auf Unterschiede nach Alter

Je Modell, Welle und Effektskala testet ein Wald-Test mit 18 Freiheitsgraden, ob alle drei Kreistyp-Kontraste über die sieben Altersgruppen jeweils gleich sind. Für jeden Typ gehen sechs Differenzen gegenüber 0–5 Jahren ein. Die p-Werte wurden je Modell und Effektskala über die acht Wellen nach Holm adjustiert.

| Modell | Wellen mit Holm-p < 0,05 für log-IRR | Wellen mit Holm-p < 0,05 für RD |
|---|---|---|
| LMM1 und LMM2 | W5, W6 | W2, W3, W5, W6 |
| LMM3, LMM4 und A1 | W2, W3, W4, W5, W6, W8 | W2, W3, W5, W6 |

Die relative und absolute Skala prüfen verschiedene Hypothesen, weil eine gleiche relative Änderung bei unterschiedlichen Ausgangsniveaus zu unterschiedlichen absoluten Änderungen führen kann. In W8 lagen die Holm-p-Werte für log-IRR bei **0,040** (A1) und **0,022** (LMM4), für RD bei **0,501** und **0,194**. Der globale Befund auf der relativen Skala gibt weder einen einzelnen relevanten Kontrast noch dessen praktische Größe an. [Gemeinsame Tests aller Modelle](../results/Modellvergleich/comparison/joint_age_tests.csv) · [A1 und LMM4 im direkten Vergleich](../results/Modellvergleich/comparison/a1_vs_lmm4/holm_and_moran.csv)

## 7. Abweichungen in W1

Alle fünf größten absoluten IRR-Abweichungen zwischen A1 und LMM4 traten in W1 auf. Sortiert wurde nach der absoluten Differenz auf der IRR-Skala.

| Alter | Kontrast | IRR A1 [95-%-KI] | IRR LMM4 [95-%-KI] |
|---|---|---|---|
| 0–5 | T3 vs. T1 | 0,76 [0,52; 1,12] | 0,42 [0,23; 0,78] |
| 0–5 | T2 vs. T1 | 0,84 [0,59; 1,20] | 0,54 [0,30; 0,96] |
| 6–17 | T4 vs. T1 | 0,97 [0,72; 1,30] | 0,75 [0,50; 1,14] |
| 0–5 | T4 vs. T1 | 0,63 [0,42; 0,96] | 0,43 [0,23; 0,82] |
| 6–17 | T2 vs. T1 | 1,11 [0,86; 1,43] | 0,99 [0,68; 1,43] |

![Kreistyp-IRR in W1 mit punktweisen 95-%-Konfidenzintervallen](../results/Modellvergleich/comparison/forest_W1_irr.png)

**Was die Daten zeigen.** Bei T3 gegenüber T1 für 0–5 Jahre lag die beobachtete bevölkerungsgewichtete Inzidenz bei **37,95** gegenüber **48,76** je 100.000. T3 umfasste 98 Kreise mit einer aufsummierten RKI-Bevölkerung von rund 770.000, T1 67 Kreise mit rund 1,46 Mio. In T3 meldeten 24 Kreise null Fälle, in T1 drei. In den Ländern mit beiden Kreistypen lag die beobachtete T1-Rate bei **43,96**. Das mittlere bedingte Residuum (beobachtet minus angepasst) für T1 betrug **+0,65** unter A1 und **−40,55** unter LMM4. Die für diese Altersgruppe über Kreisprofile standardisierte RD für T3 gegenüber T1 betrug **−12,32** [−31,22; 6,59] unter A1 und **−65,68** [−126,77; −4,58] unter LMM4. Die beobachteten Raten sind unadjustiert und anders gewichtet als die modellbasierten Kontraste. [Größte Abweichungen](../results/Modellvergleich/comparison/a1_vs_lmm4/largest_irr_gaps.csv) · [Fallzahlen, Exposition und Residuen](../results/Modellvergleich/comparison/a1_vs_lmm4/largest_gap_context.csv) · [Forest Plot der RD](../results/Modellvergleich/comparison/forest_W1_rd.png)

**Einordnung.** Viele Nullzellen, unterschiedliche Nenner und die hohe geschätzte Log-Residualvarianz bei 0–5 Jahren sind plausible Gründe für die Empfindlichkeit gegenüber der Modellfamilie. Die hohe Varianz hebt über die Rücktransformation die erwartete Inzidenz an. Die Diagnostik identifiziert keinen einzelnen kausalen Mechanismus für die Abweichung. Das punktweise KI für T3 gegenüber T1 schließt unter LMM4 die 1 aus, unter A1 schließt es sie ein. Der gemeinsame log-IRR-Test in W1 liegt bei beiden Modellen oberhalb von 0,05 (Holm-p **0,719** bzw. **0,279**). Die Größenordnung der W1-Kontraste ist damit modellabhängig, selbst bei übereinstimmender globaler Testentscheidung. [Tests für W1](../results/Modellvergleich/comparison/a1_vs_lmm4/holm_and_moran.csv)

## 8. Korrektur und Reproduzierbarkeit

Bei der unabhängigen Kontrolle wurde entdeckt, dass die frühere Berechnung der standardisierten Effekte in LMM3 und LMM4 den `glmmTMB`-Dispersionskoeffizienten der Gauß-Modelle als `log(Varianz)` behandelte. In der verwendeten Version ist er `log(Residual-SD)`. Für einen Dispersionskoeffizienten $d_a$ geht nun $\sigma_a^2=\exp(2d_a)$ in die Rücktransformation ein. Auch der Ableitungsterm der Delta-Methode wurde korrigiert. Die betroffenen Raten, IRR, RD, KI, Tests und Abbildungen wurden aus den gespeicherten Fits neu abgeleitet. Die gespeicherten CV-Prognosen hatten bereits die richtige Varianz verwendet. [Korrigierte Berechnung](../Scripts/Modellvergleich/compare_models.R) · [Prüftabelle](../results/Modellvergleich/comparison/a1_vs_lmm4/marginal_prediction_checks.csv)

Die unabhängige Integration stimmte für die standardisierten Raten von A1, LMM3 und LMM4 bis auf höchstens **2,26 × 10⁻¹⁰** Fälle je 100.000 mit den gespeicherten Werten überein. Aus den gespeicherten Intervallgrenzen wurden die rücktransformierten CV-Mittelwerte für LMM3 und LMM4 mit einer maximalen Abweichung von **1,35 × 10⁻¹⁰** rekonstruiert. Außerdem wurden 336 NB2-Quantilgrenzen aus Vollfits gegen adaptive Integration geprüft. Der Abgleich mit den archivierten A1-Tabellen ergab eine maximale Differenz der Kreistyp-Koeffizienten von **1,04 × 10⁻⁵** auf der log-IRR-Skala. Ein isolierter Lauf reproduzierte **35 bestehende Ausgaben**, darunter alle **20 Vergleichs-PNGs**. [Prüfung der Vorhersagen](../results/Modellvergleich/comparison/a1_vs_lmm4/marginal_prediction_checks.csv) · [A1-Archivabgleich](../results/Modellvergleich/comparison/a1_reproduction.csv) · [R-Sitzungsinformationen](../results/Modellvergleich/session_info.txt)

Mit den vorhandenen Modellobjekten und CV-Vorhersagen lassen sich die Vergleichstabellen und -abbildungen aus dem Wurzelordner ohne Neuschätzung reproduzieren. Das erste Skript erzeugt den Vergleich aller fünf Modelle, das zweite die Vertiefung für A1 und LMM4 samt Prognoseprüfung.

```bash
VECLIB_MAXIMUM_THREADS=1 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla Scripts/Modellvergleich/compare_models.R
VECLIB_MAXIMUM_THREADS=1 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla Scripts/Modellvergleich/finalize_a1_lmm4.R
```

Die Bewertungsbasis liegt in den [gespeicherten CV-Punktprognosen und Intervallgrenzen](../results/Modellvergleich/comparison/cv_predictions.csv.gz). Die ursprüngliche Schätzung und Faltlogik sind in [`fit_models.R`](../Scripts/Modellvergleich/fit_models.R), [`refit_a1.R`](../Scripts/Modellvergleich/refit_a1.R) und [`grouped_cv.R`](../Scripts/Modellvergleich/grouped_cv.R) dokumentiert.

## 9. Einschränkungen und offene Fragen

| Einschränkung | Bedeutung und offene Frage |
|---|---|
| Ökologische Daten und gemeldete Fälle | Die Schätzungen beschreiben adjustierte Kreis-Zusammenhänge. Test- und Meldeverhalten, tatsächliche Infektionen und individuelle Risiken lassen sich aus diesem Vergleich nicht trennen. |
| Varianz und Restabhängigkeit | Die positive räumliche Autokorrelation und verbleibende Alterskorrelationen können die modellbasierten KI und Wald-Tests beeinflussen. Offen bleibt, welche Kontraste bei einer explizit räumlichen Struktur oder einem zweiten Kreis-Faktor stabil sind. |
| Zeit und Vergleichbarkeit | Die Wellenmodelle beantworten die Frage je Welle. Zeitmittel der Kovariaten enthalten Pandemiejahre. Die CV bewertet räumliches Auslassen innerhalb derselben Wellen und keine Vorhersage zukünftiger Wellen. |
| Geringe Fallzahlen und Messannahmen | Wenige Fälle und zahlreiche Nullzellen in W1, die anteilige Zuordnung fehlender Altersangaben, der RKI-Nenner und das Fehlen von Tourismusdaten für 25 Kreise im Jahr 2020 bleiben gemeinsame Rahmenbedingungen. Eine separate Sensitivität von W1 gegenüber dem Kovariatensatz und den Wellengrenzen ist offen. |
| Vorhersageunsicherheit | Die CV bewertet 398 Kreise. Die benachbarten Kreise in den Folds können räumlich abhängig sein. Die räumlich gewichteten gepaarten Fehler-KI bedingen auf den vorliegenden Folds und Fits, die Vorhersageintervalle zusätzlich auf den geschätzten Parametern. Eine CV mit räumlich zusammenhängenden Testblöcken würde eine andere, strengere Übertragungsfrage prüfen. |
| Mehrfachvergleiche und Effektgröße | Holm korrigiert die acht gemeinsamen Wellentests je Modell und Effektskala. Einzelne Effekt-KI und CV-Zellintervalle sind punktweise. Praktische Relevanz wird anhand von IRR, RD, Ausgangsniveau und Unsicherheit beurteilt. |

Weitere Sensitivitäten zur räumlichen Struktur, zum Rang des Kreis-Faktors und zu den Eingangsdaten sind im [A1-Gesamtbericht](modellauswahl/Modellauswahl_Gesamtbericht.md#11-modellgüte-robustheit-und-alternativen-option-d-option-iii) dokumentiert.

## 10. Modellentscheidung

| Modell | Rolle | Begründung | Bei der Interpretation beachten |
|---|---|---|---|
| **A1** | **Hauptmodell** | Fallzahlmodell mit RKI-Offset, altersabhängiger Überdispersion und gemeinsamem Kreis-Faktor. Kleiner gepaarter MAE-Vorteil gegenüber LMM4. | Räumliche Restabhängigkeit und nicht eindeutige Vorteile bei RMSE und Intervallabdeckung. |
| **LMM4** | **Sensitivitätsanalyse zur Modellfamilie** | Gleiche feste Effekte und Rang-1-Kovarianzstruktur wie A1, eigene Residualvarianz je Alter. Gute Anpassung innerhalb der Log-Gauß-Modelle und übereinstimmende globale Holm-Entscheidungen mit A1 auf beiden Effektskalen. | Die Größenordnung einzelner Kontraste in W1 ist empfindlich. Die Übereinstimmung der globalen Tests belegt keine Gleichwertigkeit der Modelle. |
| LMM1–LMM3 | Vergleichsvarianten | Zeigen, welchen Beitrag altersspezifische Streuung, Transformation und Kreis-Struktur zur Anpassung leisten. | LMM1 und LMM2 können negative Inzidenzen vorhersagen. LMM3 ist die Vergleichsbasis für den Rang-1-Kreis-Faktor auf der Log-Skala. |

[Gespeicherte Modellrollen](../results/Modellvergleich/comparison/a1_vs_lmm4/model_roles.csv)
