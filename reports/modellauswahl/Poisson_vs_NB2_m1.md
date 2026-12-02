# Poisson vs. NB2 in der m1-Spezifikation

> **Hinweis zur Notation (02.12.2026):** T1–T4 entsprechen $k_0$–$k_3$ im aktuellen Gesamtbericht (T1 = Großstadt = $k_0$).

**Stand 30.11.2026.** In allen 56 Kombinationen aus Welle und Altersgruppe liegt die freiheitsgradkorrigierte Pearson-Dispersion unter Poisson über 2. Mit NB2 sinkt ihr Median von **28,04 auf 1,10**. Im bestehenden Projekt waren die NB2-Fits von m1 und ein Poisson-NB2-Lehrbeispiel für W5 und 18–39 Jahre dokumentiert. Die neue Diagnose ergänzt den Vergleich für die vollständige m1-Spezifikation. [Gesamtbericht, Abschnitte 8 und 9](Modellauswahl_Gesamtbericht.md)

## Datenbasis und Berechnung

Je Welle und Altersgruppe wurden zwei GLMs mit Log-Link auf denselben 400 Kreiszeilen angepasst. Das Skript verwendet die aufbereiteten Wellenfälle, die Kovariatenfunktion und die Formel `F_M1` aus dem Projekt. Die Prädiktoren sind Kreistyp, Bundesland, standardisierte SGB-II-Quote, standardisierter Anteil 65+ und standardisierter logarithmierter Tourismus. Die Referenzkategorien sind T1 (kreisfreie Großstadt) und Schleswig-Holstein. Der Offset ist der Logarithmus der mittleren RKI-Wochenbevölkerung der jeweiligen Welle. [m1-Spezifikation](../../Scripts/modellauswahl/12_models_wave_age.R) · [Gemeinsame Konstanten und Kovariaten](../../Scripts/modellauswahl/00_setup.R)

Das Skript prüft die Übereinstimmung der Modellmatrizen und Offsets. Alle 56 NB2-Fits reproduzieren die gespeicherten m1-Ergebnisse anhand der Kreiszuordnung, Pearson-Residuen, Kreistyp-Koeffizienten, Standardfehler, Dispersionsparameter und AIC-Werte.

Für beide Familien ist die Pearson-Dispersion die Summe der quadrierten Pearson-Residuen geteilt durch die residualen Freiheitsgrade $n-\mathrm{Rang}(X)=400-22=378$. Die Varianzfunktion im Nenner der einzelnen Residuen ist für Poisson $V(\mu)=\mu$ und für NB2 $V(\mu)=\mu+\mu^2/\theta$ mit zellweise geschätztem $\theta$.

## Pearson-Dispersion

| Familie | Minimum | 1. Quartil | Median | 3. Quartil | Maximum | > 1 | > 2 | > 5 | > 10 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Poisson | 2,782 | 18,034 | 28,043 | 59,140 | 158,246 | 56 | 56 | 54 | 52 |
| NB2 | 1,005 | 1,073 | 1,098 | 1,144 | 1,453 | 56 | 0 | 0 | 0 |

Die Quartile beruhen auf der Standardinterpolation von R (Typ 7). Die Anzahlen verwenden die ungerundeten Kennzahlen und strikt größere Werte. Das NB2-Minimum von 1,00484 zählt daher bei der Schwelle 1 mit und erscheint in der Heatmap als 1,00. Die Schwellen dienen der deskriptiven Einordnung.

![Poisson- und NB2-Heatmaps mit gemeinsamer logarithmischer Farbskala](../../results/modellauswahl/figures/fig35_poisson_nb2_m1_dispersion.png)

Die größte Poisson-Dispersion tritt in W4 bei 18–39 Jahren auf (158,25). Im vollständigen m1-Vergleich beträgt die Dispersion für W5 und 18–39 Jahre **110,35 bei Poisson und 1,06 bei NB2**. NB2 bildet die Streuung demnach erheblich besser ab. Alle NB2-Zellen liegen leicht bis mäßig über dem Referenzwert 1, in W1 bei 70–79 Jahren beispielsweise bei 1,45. Werte nahe 1 geben einen Hinweis auf die Varianzanpassung. Die Verteilungsform der Residuen und ihre räumliche Abhängigkeit erfordern eigene Diagnosegrößen.

## Vergleich der AIC-Werte

In 8.991 der 22.400 Modellzeilen sind die Fallzahlen wegen der proportionalen Alterszuordnung nicht ganzzahlig. Der reguläre Poisson-AIC in R ist deshalb in allen 56 Zellen nicht endlich. Für den paarweisen Vergleich auf der unveränderten Datenbasis wurde der Poisson-Log-Likelihood-Beitrag mit der Gamma-Funktion fortgesetzt.

$$
\ell_{\mathrm{Poisson}}^*(y_i,\mu_i)
= y_i\log(\mu_i)-\mu_i-\log\Gamma(y_i+1).
$$

`MASS::glm.nb` verwendet bereits die entsprechende Gamma-Fortsetzung der NB2-Log-Likelihood. Die AIC-Penalisierung zählt 22 Regressionsparameter bei Poisson und zusätzlich einen Dispersionsparameter bei NB2. Für nicht ganzzahlige Fallzahlen sind die AIC-Werte als **deskriptiver Vergleich der fortgesetzten Zielfunktionen** zu lesen.

Die Differenz $\mathrm{AIC}_ {\mathrm{Poisson}}^{\ast} - \mathrm{AIC}_ {\mathrm{NB2}}^{\ast}$ ist in **56 von 56** Paaren positiv. Sie reicht von **244,74 bis 56.633,64 Punkten**, mit einem Median von **7.833,66**. Dies stützt die bessere Anpassung von NB2 bei gleicher m1-Spezifikation.

## Standardfehler und numerische Diagnostik

Verglichen wurden die modellbasierten Standardfehler der drei Kreistyp-Koeffizienten relativ zu T1. Der Quotient $\mathrm{SE}_ {\mathrm{NB2}}/\mathrm{SE}_ {\mathrm{Poisson}}$ beträgt insgesamt im Median **4,88** und liegt bei allen **168** Koeffizienten über 1.

| Kreistyp gegenüber T1 | Vergleiche | Minimum | Median | Maximum |
|---|---:|---:|---:|---:|
| T2 · Städtischer Kreis | 56 | 1,66 | 4,99 | 12,51 |
| T3 · Ländlicher Kreis mit Verdichtungsansätzen | 56 | 1,63 | 4,79 | 12,30 |
| T4 · Dünn besiedelter ländlicher Kreis | 56 | 1,61 | 4,81 | 12,30 |

Die kleineren Poisson-Standardfehler sind mit der zu restriktiven Poisson-Varianzannahme vereinbar. Da beide Familien ihre Koeffizienten mit unterschiedlichen Varianzgewichten schätzen, variieren die Quotienten je Welle, Altersgruppe und Kreistyp.

Alle 112 Anpassungen meldeten Konvergenz. Die Randindikatoren von `glm` und `glm.nb` waren durchgängig `FALSE`. Es gab keine numerischen Fit- oder $\theta$-Warnungen. Die erwarteten Hinweise auf nicht ganzzahlige Werte bei der Auswertung der Poisson-Massenfunktion wurden mit der bestehenden Projektfunktion behandelt. Die Spalte `aic_poisson_regular_finite` dokumentiert diese Besonderheit für jede Zelle.

## Dateien und Reproduktion

- [Vergleichstabelle mit 56 Zellen, Dispersion, AIC und Fit-Diagnostik](../../results/modellauswahl/tables/poisson_nb2_m1_comparison.csv)
- [Quartile und Anzahlen je Schwellenwert](../../results/modellauswahl/tables/poisson_nb2_m1_dispersion_summary.csv)
- [168 Kreistyp-Koeffizienten mit Standardfehlern und Quotienten](../../results/modellauswahl/tables/poisson_nb2_m1_kreistyp_se.csv)
- [Eigenständiges R-Skript](../../Scripts/modellauswahl/27_poisson_nb2_m1.R)

Ausgeführt aus dem Repo-Wurzelordner mit R 4.5.1, MASS 7.3-65, data.table 1.17.8 und ggplot2 4.0.1.

```bash
Rscript --vanilla Scripts/modellauswahl/27_poisson_nb2_m1.R
```
