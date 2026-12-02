# Zeitliche Autokorrelation der COVID-19-Inzidenz im Kreisvergleich

Die hier als „A1“ ausgewiesene Wellenreferenz ist der damalige Fit mit altersspezifischen Ladungen des Kreis-Faktors (A1_Faktor). Das aktuelle A1 mit gemeinsamem Kreis-Intercept $\gamma_k$ steht in [Abschnitt 9 des Gesamtberichts](modellauswahl/Modellauswahl_Gesamtbericht.md#9-der-modellvorschlag-a1-schritt-für-schritt).

## 0. Kurzfassung

Untersucht wurde, ob die zeitliche Abhängigkeit innerhalb einer Welle die adjustierten Zusammenhänge zwischen BBSR-Kreistyp und gemeldeter COVID-19-Inzidenz verändert. Dazu wurde das Wochenmodell B1 in **W1, W5 und W8** um einen AR(1)-Prozess je Kreis und Altersgruppe ergänzt und mit dem Wellenmodell A1 verglichen.

- **Punktschätzer.** Gegenüber A1 stimmen alle **63 Effektrichtungen** von B1-AR1 überein. Je Welle beträgt die mediane absolute Änderung der log-IRR **0,015 bis 0,030**. Die größte Abweichung beträgt **0,107** in W1.
- **Inferenz.** Gegenüber A1 steigen die medianen Standardfehler der log-IRR auf das **1,16-, 1,82- bzw. 1,30-Fache**. Beim gemeinsamen Test auf Unterschiede zwischen den Altersgruppen bleibt W1 unauffällig. In W5 und W8 liegt der Holm-korrigierte p-Wert in B1-AR1 über 0,05, in A1 und B1 darunter. In W5 bleibt dieser Unterschied bei gleicher Dispersionsfixierung bestehen. In W8 erklärt vor allem die geänderte Kovarianz der Kontraste den Rückgang der Wald-Statistik.
- **Modellentscheidung.** **A1 bleibt das Hauptmodell für wellenbezogene Aussagen. B1-AR1 wird als zeitliche Sensitivitätsanalyse berichtet.** Die Ergebnisse stützen die Richtung der A1-Effekte in den drei geprüften Wellen. Der gemeinsame Altersbefund ist in W5 und W8 gegenüber dem Wechsel zum Wochenmodell mit AR(1) empfindlich. Die W8-Simulation zeigt verbleibende Abweichungen auch nach Berücksichtigung der Schätzung der Zufallseffekte.

## Inhalt

1. [Fragestellung und Relevanz für A1](#1-fragestellung-und-relevanz-für-a1)
2. [Modelle und Auswahl der Wellen](#2-modelle-und-auswahl-der-wellen)
3. [Modellanpassung und Dispersion](#3-modellanpassung-und-dispersion)
4. [Zeitliche Residualdiagnostik](#4-zeitliche-residualdiagnostik)
5. [Kreistyp-Kontraste und gemeinsamer Wald-Test](#5-kreistyp-kontraste-und-gemeinsamer-wald-test)
6. [Vergleiche mit gleicher Dispersionsfixierung](#6-vergleiche-mit-gleicher-dispersionsfixierung)
7. [Simulationsbasierte Residualdiagnostik in W8](#7-simulationsbasierte-residualdiagnostik-in-w8)
8. [Kovarianzzerlegung des Wald-Tests in W8](#8-kovarianzzerlegung-des-wald-tests-in-w8)
9. [Einschränkungen und Modellentscheidung](#9-einschränkungen-und-modellentscheidung)

---

## 1. Fragestellung und Relevanz für A1

A1 schätzt je Welle den adjustierten Zusammenhang zwischen Kreistyp und kumulativer gemeldeter Inzidenz und prüft, ob dieser Zusammenhang zwischen den sieben Altersgruppen variiert. Die Sensitivitätsanalyse fragt, ob ein Wochenmodell mit expliziter serieller Abhängigkeit zu ähnlichen wellenbezogenen IRR und zu denselben inferenzstatistischen Schlüssen führt. B1 und B1-AR1 erlauben dabei einen direkten Vergleich auf derselben Wochenstichprobe. [Fragestellung und Zielgröße von A1](modellauswahl/Modellauswahl_Gesamtbericht.md#1-fragestellung-und-was-a1-beantwortet) · [Analyse der zeitlichen Auflösung](Zeitliche_Aufloesung.md)

In jedem separat geschätzten A1-Wellenmodell gibt es genau **eine** Beobachtung je Kreis und Altersgruppe. Es fehlen damit innerhalb der Welle Paare derselben Reihe im Abstand von einer oder mehreren Wochen. Die sieben Altersgruppen desselben Kreises liefern Querschnittsinformation über Alter. Ein stationärer AR(1)-Block mit einem einzigen Zeitpunkt hätte nur die Varianz $\sigma_z^2$ in seiner Kovarianzmatrix. Die wöchentliche Korrelation $\rho$ käme darin nicht vor. Ein Modell über mehrere Wellen hätte eine andere Zeitskala und müsste die wiederholten Wellenbeobachtungen gemeinsam abbilden. [Verfügbarkeit der ACF](../results/Temporal_Autokorrelation/acf_availability.csv)

Die Aggregation kann serielle Abhängigkeit in die Streuung der Wellenfallzahl übertragen. Für $S_{ka}=\sum_t Y_{kat}$ gilt innerhalb einer Welle, bedingt auf den Kreis-Faktor $u_k$,

$$
\operatorname{Var}(S_{ka}\mid u_k)
=\sum_t\operatorname{Var}(Y_{kat}\mid u_k)
+2\sum_{s<t}\operatorname{Cov}(Y_{kas},Y_{kat}\mid u_k).
$$

A1 passt die Streuung direkt auf Ebene der Wellensumme mit altersspezifischem NB2-$\theta_a$ an. Das kann zusätzliche Streuung aufnehmen. Die Güte dieser Approximation und die Kalibrierung der A1-Standardfehler folgen daraus nicht. Die Wochenanalyse prüft die Empfindlichkeit gegenüber einer konkreten zeitlichen Spezifikation.

## 2. Modelle und Auswahl der Wellen

### 2.1 Modellspezifikation

Für Kreis $k$, Altersgruppe $a$ und Meldewoche $t$ sei $E_{kat}$ die RKI-Exposition in Personenwochen. B1-AR1 erweitert B1 wie folgt:

$$
\begin{aligned}
Y_{kat}\mid u_k,z_{kat} &\sim \mathrm{NB2}(\mu_{kat},\theta_a),
& \operatorname{Var}(Y_{kat}\mid u_k,z_{kat}) &= \mu_{kat}+\mu_{kat}^2/\theta_a,\\
\log\mu_{kat} &= \log E_{kat}+\alpha_a+\eta_{at}
+\beta_{a,\mathrm{Typ}(k)}+\gamma_{a,\mathrm{Land}(k)}
+\boldsymbol{\delta}_a^{\mathsf T}\mathbf{x}_k+\lambda_a u_k+z_{kat},\\
u_k &\sim N(0,1),
& z_{ka,1} &\sim N(0,\sigma_z^2),\\
z_{kat} &= \rho z_{ka,t-1}+\varepsilon_{kat},
& \varepsilon_{kat} &\sim N(0,\sigma_z^2(1-\rho^2)),\\
\operatorname{Cov}(z_{kas},z_{kat})&=\sigma_z^2\rho^{|t-s|}.
\end{aligned}
$$

Die altersgruppenspezifische Wochenbaseline $\eta_{at}$ ist kategorial. Die Kreistyp-Kontraste bleiben innerhalb jeder Welle konstant und verwenden T1 (kreisfreie Großstadt) als Referenz. Bundesland, SGB-II, Anteil 65+ und log Tourismus werden wie in A1 altersspezifisch berücksichtigt. Der Rang-1-Kreis-Faktor $u_k$ verbindet Altersgruppen und Wochen desselben Kreises über die Ladungen $\lambda_a$. Der Zusatzterm `ar1(0 + ar_week | kreis_age)` hat eigene Realisierungen je Kreis-Alter-Reihe, unabhängig vom Kreis-Faktor. Pro Welle teilen alle Reihen $\rho$ und $\sigma_z$. B1 setzt $z_{kat}=0$. A1 aggregiert zuvor auf die Welle, verwendet die mittlere Wochenbevölkerung als Offset-Nenner und hat keine Wochenbaseline. [Design und AR(1)-Spezifikation](../Scripts/Temporal_Autokorrelation/ar1_setup.R) · [A1-, B1- und C1-Spezifikation](Zeitliche_Aufloesung.md#5-modelle-und-schätzung)

### 2.2 Auswahl und Designprüfung

Die Wellen wurden anhand dreier Merkmale der bereits vorliegenden Ergebnisse ausgewählt. Damit deckt die Analyse gezielt dünne Fallzahlen, starke serielle Restabhängigkeit und einen grenznahen Haupttest ab.

| Welle | Wochenzellen mit < 5 Fällen | B1, mediane ACF bei 7 Tagen | A1, Holm-p über 8 Wellen | Auswahlgrund |
|---|---:|---:|---:|---|
| **W1** | **73,42 %** | 0,208 | 0,7194 | Höchster Anteil dünn besetzter Wochenzellen |
| W2 | 24,32 % | 0,443 | 0,00805 | |
| W3 | 26,98 % | 0,338 | 2,45 · 10⁻⁷ | |
| W4 | 25,47 % | 0,472 | 4,27 · 10⁻⁵ | |
| **W5** | 1,81 % | **0,617** | 0,00207 | Höchste mediane B1-Residualkorrelation bei 7 Tagen |
| W6 | 3,32 % | 0,490 | 3,65 · 10⁻¹¹ | |
| W7 | 4,91 % | 0,432 | 0,1051 | |
| **W8** | 20,08 % | 0,426 | **0,03957** | A1-Holm-p am nächsten an 0,05 |

| Welle | Meldewochen | Beobachtungen | Kreis-Alter-Reihen | Personenwochen | Spalten der festen Modellmatrix |
|---|---:|---:|---:|---:|---:|
| W1 | 11 | 30.800 | 2.800 | 914.706.078 | 224 |
| W5 | 22 | 61.600 | 2.800 | 1.854.772.869 | 301 |
| W8 | 16 | 44.800 | 2.800 | 1.352.843.973 | 259 |

Jede der 2.800 Reihen (400 Kreise × 7 Altersgruppen) ist im jeweiligen Wochenraster vollständig. B1 und B1-AR1 stimmen in Fallzahlen, Offset, Zeilenreihenfolge, Kovariaten sowie fester Modell- und Dispersionsmatrix überein. Der Kreis-Block behält sieben Kovarianzparameter für die Rang-1-Ladungen. Der AR-Block ergänzt zwei Parameter. [Auswahl aller Wellen](../results/Temporal_Autokorrelation/wave_selection.csv) · [Designprüfung](../results/Temporal_Autokorrelation/design_check.csv) · [Prüfskript](../Scripts/Temporal_Autokorrelation/prepare_ar1.R)

## 3. Modellanpassung und Dispersion

Die Wochenmodelle wurden mit `glmmTMB` als NB2-Modelle per Maximum Likelihood mit Laplace-Approximation geschätzt. Die drei archivierten B1-AR1-Fits und die zugehörigen B1-Fits haben Optimierercode 0 und positiv definite Hessematrizen. Als zusätzliche numerische Diagnose dient der maximale absolute Gradient der festen Parameter.

| Welle | AIC B1 | AIC B1-AR1 | ΔAIC AR1 − B1 | Max. Gradient B1 / B1-AR1 | B1-AR1, fixierte $\theta_a$ | Zeit B1 / AR1 akzeptiert / AR1 gesamt (s) |
|---|---:|---:|---:|---:|---|---:|
| W1 | 112.869,3 | 110.165,3 | −2.703,9 | 2,73 · 10⁻⁹ / 0,02893 | 40–59, 60–69, 70–79 | 136,7 / 75,0 / 581,0 |
| W5 | 643.741,6 | 610.884,7 | −32.856,9 | 4,72 · 10⁻¹⁰ / 1,91 · 10⁻⁷ | 18–39, 40–59, 60–69, 70–79 | 450,1 / 193,7 / 1.681,6 |
| W8 | 317.692,4 | 306.297,9 | −11.394,5 | 3,69 · 10⁻¹¹ / 2,26 · 10⁻⁴ | keine | 427,6 / 259,9 / 259,9 |

In W1 hatte der freie AR1-Versuch trotz Code 0 und positiver Hessematrix einen maximalen Gradienten von **154,29**. Nach Fixierung sank er auf **0,02893**. Die Log-Likelihood verbesserte sich dabei von −54.861,27 auf −54.845,66, was die geringe Aussagekraft des ersten Optimiererstatus unterstreicht. In W5 war die Hessematrix im freien Versuch bei einem Gradienten von **157,54** nicht positiv definit. Der akzeptierte Versuch mit Fixierung erreichte −305.129,36 gegenüber −305.126,03 im freien, numerisch problematischen Versuch. W8 wurde im ersten Versuch akzeptiert. Alle Versuche meldeten anteilig zugeteilte, nicht ganzzahlige Fallzahlen bei NB2. Die Restart-Dateien enthalten endliche Parametervektoren und die zugehörigen Fixierungsmasken. Die protokollierten Zeiten hängen von Startwerten und Rechenbedingungen ab. [Fit-Vergleich](../results/Temporal_Autokorrelation/fit_comparison.csv) · [Versuche W1](../results/Temporal_Autokorrelation/W1_attempts.csv) · [W5](../results/Temporal_Autokorrelation/W5_attempts.csv) · [W8](../results/Temporal_Autokorrelation/W8_attempts.csv) · [Schätzskript](../Scripts/Temporal_Autokorrelation/fit_ar1.R)

Die Randregel fixiert betroffene $\theta_a$ bei **10.000**. Bei großem $\theta_a$ wird der quadratische NB2-Varianzterm klein. Die Fixierung ist eine numerische Modellrestriktion bei weiterhin endlichem $\theta_a$. Die folgende Tabelle gibt die Werte in der Reihenfolge 0–5, 6–17, 18–39, 40–59, 60–69, 70–79 und 80+ an. Ein Stern bezeichnet einen fixierten Wert.

| Welle | A1, $\theta_a$ | B1, $\theta_a$ | B1-AR1, $\theta_a$ |
|---|---|---|---|
| W1 | 4,35 / 10,55 / 26,03 / 307,57 / 60,70 / 23,08 / 4,04 | 1,12 / 1,54 / 2,81 / 3,84 / 4,71 / 3,80 / 1,46 | 3,47 / 4,40 / 208,97 / 10.000* / 10.000* / 10.000* / 4,77 |
| W5 | 36,95 / 409,59 / 875,70 / 10.000* / 1.092,51 / 316,81 / 81,54 | 6,42 / 7,20 / 9,92 / 10,20 / 11,32 / 11,22 / 6,75 | 126,58 / 142,13 / 10.000* / 10.000* / 10.000* / 10.000* / 36,19 |
| W8 | 24,30 / 58,46 / 416,37 / 4.482,56 / 528,99 / 107,97 / 34,45 | 6,24 / 5,34 / 7,93 / 8,08 / 9,55 / 9,23 / 5,91 | 32,44 / 31,39 / 109,57 / 120,84 / 316,42 / 472,28 / 38,67 |

Mit AR(1) wird mehr Streuung durch den latenten Prozess abgebildet. Die verbleibende bedingte NB2-Überdispersion ist in den meisten Altersgruppen kleiner. In W1 und W5 setzt sich der AIC-Unterschied aus zwei Spezifikationsänderungen zusammen. W8 vergleicht zwei Fits mit frei geschätzter NB2-Dispersion auf derselben Wochenstichprobe. Der niedrigere AIC stützt die AR-Erweiterung als Beschreibung der Wochenfallzahlen. Für die Wahl eines wellenbezogenen Hauptmodells und die Kalibrierung seiner Tests braucht es zusätzliche Evidenz. AIC-Werte von A1 und den Wochenmodellen beziehen sich auf unterschiedlich aggregierte Beobachtungen. [Dispersionswerte und Fixierungen](../results/Temporal_Autokorrelation/validation/dispersion_constraints.csv)

## 4. Zeitliche Residualdiagnostik

### 4.1 Ausgangsbefund und Vergleich der Kalenderraster

![Residualkorrelation nach tatsächlichem Kalenderabstand in B1 und C1](../results/Zeitliche_Aufloesung/temporal_models/calendar_acf.png)

**Was die Abbildung zeigt.** Die frühere Analyse vergleicht Residualpaare anhand der tatsächlichen Abstände der Blockmitten. Innerhalb jedes Alters und jeder Periode wurden die Residuen über Kreise zentriert. Für jedes Lag wurden Paare aus demselben Kreis gepoolt. Punktweise 95-%-Intervalle aus 999 Kreis-Bootstrap-Ziehungen erhalten die Zeitpaare jedes Kreises. Sie behandeln die Modellanpassung als gegeben. Die Abbildung zeigt die Ausgangsmodelle B1 und C1. [Kalender-ACF der Ausgangsmodelle](../results/Zeitliche_Aufloesung/temporal_models/calendar_acf.csv)

Die nachträgliche Gegenüberstellung vergleicht B1 und C1 zunächst auf ihren eigenen Rastern bei exakt gemeinsamen Lags und dann auf identischen C1-Fenstern. Die folgende Tabelle zeigt den Median der **gepaarten** Differenzen $r_{B1}-r_{C1}$ über Altersgruppen und verfügbare Lags. Der Vorzeichenwechsel in manchen Wellen und die Annäherung bei identischen Fenstern zeigen, wie stark der Vergleich von der Beobachtungseinheit abhängt.

| Welle | Eigene Raster, n | Mediane ΔACF | Identische C1-Fenster, n | Mediane ΔACF |
|---|---:|---:|---:|---:|
| W1 | 7 | −0,003 | 21 | 0,013 |
| W2 | 63 | 0,084 | 63 | 0,022 |
| W3 | 14 | 0,027 | 35 | 0,007 |
| W4 | 28 | 0,133 | 63 | 0,026 |
| W5 | 63 | 0,086 | 63 | 0,029 |
| W6 | 14 | −0,044 | 35 | 0,039 |
| W7 | 14 | 0,102 | 14 | −0,002 |
| W8 | 21 | 0,168 | 21 | −0,006 |

Zum Beispiel liegt in W8 der Median auf eigenen Rastern bei −0,153 für B1 bzw. −0,414 für C1. Auf identischen Fenstern liegt er bei −0,415 bzw. −0,414. Ein pauschaler Rückgang der Abhängigkeit durch vierwöchige Aggregation lässt sich daraus nicht ableiten. [Gepaarte Alters-Lag-Zellen](../results/Temporal_Autokorrelation/baseline_acf_matched.csv) · [Zusammenfassung je Welle](../results/Temporal_Autokorrelation/baseline_acf_by_wave.csv)

### 4.2 AR-Parameter und Residuen nach Anpassung

| Welle | $\hat\rho$ pro Woche [95-%-KI] | Stationäre SD $\hat\sigma_z$ [95-%-KI] | Innovations-SD |
|---|---:|---:|---:|
| W1 | 0,632 [0,612; 0,652] | 0,592 [0,576; 0,608] | 0,458 |
| W5 | 0,764 [0,758; 0,770] | 0,346 [0,342; 0,351] | 0,224 |
| W8 | 0,764 [0,752; 0,775] | 0,358 [0,351; 0,364] | 0,231 |

$\rho$ beschreibt den latenten Prozess auf der Log-Ratenskala. Die 95-%-KI sind rücktransformierte Wald-Intervalle aus den internen Parametern für Korrelation und SD. Die Innovations-SD beträgt $\sigma_z\sqrt{1-\rho^2}$. [AR-Parameterschätzungen](../results/Temporal_Autokorrelation/ar_parameters.csv)

Die bedingten Pearson-Residuen verwenden die NB2-Varianz mit eingesetzten Kreis- und AR-Modi. Die über AR marginalisierten Residuen halten den geschätzten Kreis-Modus fest. Mit $m=\mathrm E(Y\mid u_k)$ ist ihre Modellvarianz $m+m^2\{(1+1/\theta_a)\exp(\sigma_z^2)-1\}$. Die beiden Diagnosen haben daher unterschiedliche Referenzen.

| Welle | Lag (Tage) | Median B1 bedingt | Median B1-AR1 bedingt | Median B1-AR1 über AR marginalisiert |
|---|---:|---:|---:|---:|
| W1 | 7 | 0,208 | −0,142 | 0,220 |
| W1 | 14 | 0,074 | −0,049 | 0,082 |
| W1 | 28 | −0,090 | −0,046 | −0,055 |
| W5 | 7 | 0,617 | −0,301 | 0,625 |
| W5 | 14 | 0,411 | −0,082 | 0,420 |
| W5 | 28 | 0,077 | −0,007 | 0,102 |
| W8 | 7 | 0,426 | −0,303 | 0,464 |
| W8 | 14 | 0,306 | −0,040 | 0,327 |
| W8 | 28 | 0,083 | −0,032 | 0,111 |

Bei sieben Tagen liegen die punktweisen Bootstrap-KI der bedingten AR1-ACF in W1 für sechs und in W5 und W8 für alle sieben Altersgruppen unter null. Über AR marginalisiert bleibt die positive Kurzzeitabhängigkeit sichtbar. Bei Aggregation der bedingten Residuen auf identische C1-Fenster betragen die Mediane für B1 und B1-AR1 **−0,097 und −0,250** in W1, **−0,209 und −0,086** in W5 sowie **−0,415 und −0,270** in W8. Diese Blockwerte verwenden die Summe der bedingten Varianzen zur Standardisierung. Wie viel negative ACF allein durch das Schätzen der Modi zu erwarten ist, wird für W8 anhand der Simulation beurteilt. [ACF mit Intervallen, Lag-Definitionen und Paarzahlen](../results/Temporal_Autokorrelation/ar1_calendar_acf.csv) · [B1 und AR1 auf denselben Kalenderpaaren](../results/Temporal_Autokorrelation/acf_B1_vs_AR1.csv)

## 5. Kreistyp-Kontraste und gemeinsamer Wald-Test

### 5.1 IRR, Standardfehler und Konfidenzintervalle

Die erwarteten Wochenfallzahlen werden zur Wellensumme addiert. Bei der Standardisierung wird über die Zufallseffekte integriert, in B1-AR1 auf der Ratenskala mit dem Faktor $\exp\{(\lambda_a^2+\sigma_z^2)/2\}$. Die modellierten Wellenfallzahlen werden durch die Personenwochen geteilt und die Raten je Kreistyp-Szenario gleichgewichtet über dieselben Kreisprofile gemittelt. Bei A1 wird für diese Raten ebenfalls auf Personenwochen normiert. Da jeder Kontrast innerhalb einer Welle und Altersgruppe konstant ist, gilt für T2–T4 gegenüber T1

$$
\widehat{\mathrm{IRR}}=\exp(\hat\beta),\qquad
\mathrm{KI}_{95\%}=\exp\!\left(\hat\beta\pm1{,}96\,\mathrm{SE}(\hat\beta)\right).
$$

Die KI sind punktweise und modellbasiert. `SE` bezeichnet in den folgenden Tabellen den Standardfehler auf der log-IRR-Skala. [Standardisierte Raten, IRR, SE und KI für alle 189 Modellkontraste](../results/Temporal_Autokorrelation/wave_irr.csv)

![Adjustierte log-IRR von B1 und C1 im Vergleich mit A1](../results/Zeitliche_Aufloesung/temporal_models/wave_target_irr.png)

**Was die Abbildung zeigt.** Sie dokumentiert den Ausgangsvergleich der Punktschätzer über die zeitlichen Auflösungen. Die nachfolgende Tabelle ergänzt die gespeicherten B1-AR1-Kontraste für W1, W5 und W8. Je Zeile gehen 21 gepaarte Kontraste ein. Die letzte Spalte zählt die übereinstimmenden Entscheidungen, ob das jeweilige 95-%-KI die Eins ausschließt.

| Welle | Modell / Referenz | Absolute Δ log-IRR, Median [Max.] | SE-Verhältnis, Median [Min.; Max.] | KI überlappen | Gleiche Richtung | Gleiche KI-Entscheidung |
|---|---|---:|---:|---:|---:|---:|
| W1 | B1 / A1 | 0,014 [0,044] | 1,031 [0,896; 1,120] | 21 | 20 | 20 |
| W1 | B1-AR1 / A1 | 0,030 [0,107] | 1,163 [0,979; 1,289] | 21 | 21 | 20 |
| W1 | B1-AR1 / B1 | 0,019 [0,087] | 1,128 [1,063; 1,201] | 21 | 20 | 21 |
| W5 | B1 / A1 | 0,029 [0,044] | 1,018 [0,798; 1,266] | 21 | 21 | 12 |
| W5 | B1-AR1 / A1 | 0,030 [0,058] | 1,821 [1,159; 2,331] | 21 | 21 | 5 |
| W5 | B1-AR1 / B1 | 0,009 [0,021] | 1,748 [1,452; 1,997] | 21 | 21 | 10 |
| W8 | B1 / A1 | 0,009 [0,021] | 1,010 [0,824; 1,088] | 21 | 21 | 20 |
| W8 | B1-AR1 / A1 | 0,015 [0,035] | 1,298 [1,070; 1,431] | 21 | 21 | 19 |
| W8 | B1-AR1 / B1 | 0,013 [0,031] | 1,222 [1,114; 1,444] | 21 | 21 | 20 |

Die größte Änderung gegenüber A1 tritt bei T3 gegenüber T1 in W1 (80+) auf. Das IRR steigt von 0,763 auf 0,849. Die Überlappung der KI beschreibt die Übereinstimmung der Intervalle auf derselben Datenbasis. Eine formale Äquivalenzaussage würde eine vorab definierte Toleranz und die Berücksichtigung der Abhängigkeit der Schätzer erfordern. [Gepaarte Einzelvergleiche](../results/Temporal_Autokorrelation/wave_irr_agreement.csv)

| Welle, Kontrast, Alter | A1, IRR [95-%-KI], SE | B1, IRR [95-%-KI], SE | B1-AR1, IRR [95-%-KI], SE |
|---|---|---|---|
| W1, T2 vs. T1, 0–5 | 0,841 [0,592; 1,196], 0,180 | 0,864 [0,630; 1,185], 0,161 | 0,832 [0,589; 1,177], 0,177 |
| W5, T4 vs. T1, 0–5 | 0,896 [0,819; 0,981], 0,046 | 0,859 [0,799; 0,923], 0,037 | 0,852 [0,767; 0,946], 0,054 |
| W5, T4 vs. T1, 80+ | 1,148 [1,069; 1,233], 0,037 | 1,101 [1,031; 1,174], 0,033 | 1,085 [0,983; 1,197], 0,050 |
| W8, T4 vs. T1, 0–5 | 0,794 [0,679; 0,928], 0,080 | 0,778 [0,678; 0,892], 0,070 | 0,785 [0,664; 0,928], 0,085 |
| W8, T4 vs. T1, 80+ | 0,949 [0,858; 1,049], 0,051 | 0,961 [0,885; 1,044], 0,042 | 0,932 [0,827; 1,050], 0,061 |

In W5 schließen **17 von 21** A1-KI und **12 von 21** B1-KI die Eins aus. In B1-AR1 bleibt dies für **einen** Kontrast der Fall. Der T4-Kontrast für 80+ bleibt oberhalb eins, sein KI schließt die Eins nun ein. Für 0–5 bleibt das KI desselben Kreistyp-Kontrasts unterhalb eins. Der gemeinsame Wald-Test verwendet die Kovarianz zwischen den Schätzern und beantwortet die Frage nach Altersunterschieden.

### 5.2 Gleichheit der Kreistyp-Effekte über Alter

Für jeden der drei Kreistyp-Kontraste wird der log-IRR jeder der sechs älteren Gruppen vom log-IRR für 0–5 Jahre abgegrenzt. Die Matrix $C$ enthält damit 18 linear unabhängige Differenzen $\beta_{a,j}-\beta_{0\text{–}5,j}$ für $j\in\{2,3,4\}$. Getestet wird $H_0\colon C\beta=0$. Mit $d=C\hat\beta$ und $V_C=C\widehat{\operatorname{Cov}}(\hat\beta)C^{\mathsf T}$ lautet die Statistik

$$
W=d^{\mathsf T}V_C^{-1}d\ \overset{H_0}{\approx}\ \chi^2_{18}.
$$

| Welle | Modell | $\chi^2$ (18 FG) | Roh-p | Holm-p über W1, W5, W8 |
|---|---|---:|---:|---:|
| W1 | A1 | 14,148 | 0,719414 | 0,719414 |
| W1 | B1 | 13,991 | 0,729683 | 0,729683 |
| W1 | B1-AR1 | 7,172 | 0,988598 | 1,000000 |
| W5 | A1 | 45,010 | 0,000413093 | 0,00123928 |
| W5 | B1 | 94,018 | 2,72 · 10⁻¹² | 8,17 · 10⁻¹² |
| W5 | B1-AR1 | 21,836 | 0,239353 | 0,718060 |
| W8 | A1 | 33,838 | 0,0131893 | 0,0263787 |
| W8 | B1 | 44,247 | 0,000531880 | 0,00106376 |
| W8 | B1-AR1 | 13,097 | 0,785750 | 1,000000 |

Holm wurde **je Modell** auf dieselben drei ausgewählten Wellen angewendet. Für die vollständige A1-Testfamilie mit acht Wellen gelten die archivierten Werte **0,719414**, **0,002065** und **0,039568**. Bei 5 % sind die A1-Entscheidungen in beiden Familien für diese drei Wellen gleich. Die B1-AR1-Ergebnisse erlauben einen Sensitivitätsvergleich für die ausgewählten Wellen. Eine Acht-Wellen-Korrektur für die AR-Spezifikation liegt nicht vor. [Gespeicherte Wald-Tests](../results/Temporal_Autokorrelation/joint_age_tests.csv)

Die Validierung rekonstruierte die Kontraste aus Differenzen der Zeilen der festen Modellmatrix und bestätigte Rang 18. Die Kovarianz der festen Effekte wurde mit dem entsprechenden Block der im Fit gespeicherten Kovarianz abgeglichen. Die neun Wald-Statistiken wurden bis auf weniger als $10^{-8}$ reproduziert, die Standardfehler der Einzelkontraste bis auf höchstens $4{,}72\cdot10^{-16}$. Die Holm-Werte stimmen bis auf $10^{-9}$ überein. Damit ist die Berechnung aus den gespeicherten Fits überprüft. Die Stichprobenkalibrierung des Wald-Tests bleibt eine eigene Frage. [Kontrastmatrix](../results/Temporal_Autokorrelation/validation/wald_contrast_matrix.csv) · [Unabhängige Nachrechnung](../results/Temporal_Autokorrelation/validation/wald_validation.csv)

## 6. Vergleiche mit gleicher Dispersionsfixierung

Der direkte Vergleich des freien B1 mit B1-AR1 ändert in W1 und W5 zugleich die Kovarianzstruktur und die Dispersionsfixierung. Die archivierten **B1-Fits mit Fixierung** übernehmen von B1-AR1 exakt die bei 10.000 festgehaltenen $\theta_a$. Die übrigen $\theta_a$ werden in beiden Modellen frei geschätzt. Die festen Design- und Dispersionsmatrizen, Fallzahlen und Offsets stimmen mit B1 überein. Beide archivierten Vergleichsfits haben Code 0, positiv definite Hessematrizen und maximale Gradienten von $1{,}27\cdot10^{-9}$ in W1 bzw. $7{,}36\cdot10^{-10}$ in W5. Ihre protokollierten Laufzeiten betragen 37,0 bzw. 130,6 Sekunden. Die folgenden Kennzahlen wurden direkt aus den gespeicherten Objekten und ihren Kovarianzmatrizen extrahiert. [Fit W1](../results/Temporal_Autokorrelation/validation/W1_B1_matched.rds) · [Fit W5](../results/Temporal_Autokorrelation/validation/W5_B1_matched.rds) · [Protokoll W1](../results/Temporal_Autokorrelation/validation/W1_B1_matched_attempts.csv) · [Protokoll W5](../results/Temporal_Autokorrelation/validation/W5_B1_matched_attempts.csv) · [Spezifikation](../Scripts/Temporal_Autokorrelation/match_dispersion_b1.R)

| Welle | Wald-$\chi^2$ B1 frei | Wald-$\chi^2$ B1 fixiert | B1 fixiert, Roh-p | Holm-p mit gleicher Fixierung | Wald-$\chi^2$ B1-AR1 | ΔAIC AR1 − B1 bei gleicher Fixierung |
|---|---:|---:|---:|---:|---:|---:|
| W1 | 13,991 | 18,063 | 0,451502 | 0,451502 | 7,172 | −10.522,4 |
| W5 | 94,018 | 166,966 | 3,58 · 10⁻²⁶ | 1,07 · 10⁻²⁵ | 21,836 | ca. −943.514 |
| W8 | 44,247 | 44,247¹ | 0,000531880 | 0,00106376 | 13,097 | −11.394,5 |

¹ Für W8 geht der freie B1-Fit in die Holm-Familie der drei dispersionsgleichen B1-Vergleiche ein. Beide W8-Modelle haben freie $\theta_a$.

| Welle | Änderung der Spezifikation | Mediane absolute Δ log-IRR | Medianes SE-Verhältnis | Gleiche Entscheidung der Einzel-KI |
|---|---|---:|---:|---:|
| W1 | B1 frei → B1 fixiert | 0,0080 | 0,964 | 19/21 |
| W1 | B1 fixiert → B1-AR1 | 0,0345 | 1,178 | 19/21 |
| W5 | B1 frei → B1 fixiert | 0,0176 | 0,898 | 16/21 |
| W5 | B1 fixiert → B1-AR1 | 0,0192 | 1,897 | 5/21 |

Die Fixierung allein erhöht die Wald-Statistik in beiden Wellen und verringert im Median die Einzel-SE. Vor allem in W5 passt B1 unter dieser Restriktion erheblich schlechter. Sein AIC steigt von rund **643.742** auf **1.554.399**, in W1 von rund **112.869** auf **120.688**. Die großen AIC-Abstände zum dispersionsgleichen B1 spiegeln deshalb auch dessen starke Restriktion wider. Bei gleicher Fixierung sinkt die Wald-Statistik mit AR(1) in W5 von **166,97** auf **21,84**, während sich die Einzel-SE im Median fast verdoppeln. Zum Beispiel ergibt B1 mit Fixierung in W5 für T4 gegenüber T1 bei 80+ ein IRR von 1,102 mit SE 0,030 und 95-%-KI [1,040; 1,168]. Unter B1-AR1 liegt das IRR bei 1,085 mit SE 0,050 und 95-%-KI [0,983; 1,197]. Der Verlust des gemeinsamen W5-Befunds ist damit auch beim kontrollierten Vergleich sichtbar. In W1 bleibt die Entscheidung in allen Varianten gleich. Die Vergleiche erlauben eine Zuordnung zur AR-Erweiterung **unter den gewählten Fixierungen**. Eine überzeugend optimierte, vollständig freie AR1-Lösung für W1 und W5 steht weiterhin aus.

Die gespeicherte erste Zerlegung kombinerte Kreistyp-Kontraste und Kovarianzen aus den freien B1-Fits mit denen der akzeptierten AR1-Fits. Mit AR-Schätzern und B1-Kovarianz ergab sich $W=13{,}86$ in W1 bzw. $97{,}59$ in W5. Mit B1-Schätzern und AR-Kovarianz waren es $8{,}09$ bzw. $21{,}24$. Diese Zahlen enthalten zugleich den Wechsel der Dispersionsfixierung. Mit **fixiertem** B1 als Ausgangspunkt ergeben dieselben beiden Kombinationen **22,43 und 8,35** in W1 sowie **129,36 und 25,52** in W5. Gerade in W5 bleibt die geänderte Kovarianz der größere Beitrag zum Rückgang der Wald-Statistik. [Gespeicherte erste Zerlegung](../results/Temporal_Autokorrelation/validation/wald_attribution_screen.csv) · [Validierungsskript](../Scripts/Temporal_Autokorrelation/validate_inference.R)

## 7. Simulationsbasierte Residualdiagnostik in W8

Für W8 liegen zwei gespeicherte Simulationsserien bei 7, 14 und 28 Tagen vor. In der schnellen Serie waren **199 von 199** Wiederholungen erfolgreich, in der Serie mit erneuter Schätzung der Modi **99 von 99**. Die schnellen Referenzen stehen für zwei verschiedene Residualdefinitionen.

| Referenz | Erzeugung und Auswertung der Replikate |
|---|---|
| Feste geschätzte Modi | NB2-Ziehungen mit den angepassten Mittelwerten bei eingefrorenen Kreis- und AR-Modi. Pearson-Residuen werden mit denselben Mittelwerten berechnet. |
| Über AR marginalisiert, Kreis-Modi fest | Neue stationäre AR-Verläufe bei gegebenen Kreis-Modi, anschließend NB2-Ziehungen. Die Residuen verwenden über AR integrierte Mittelwerte und Varianzen. |
| Neu geschätzte Modi, feste Modellparameter | Neue Kreis-Faktoren und AR-Verläufe mit NB2-Ziehungen. Pro Replikat werden die Kreis- und AR-Modi erneut bestimmt. Regressionskoeffizienten, Dispersion und Kovarianzparameter bleiben auf ihren gespeicherten Werten. Die Wiederholung auf den beobachteten Daten reproduziert die angepassten log-Mittelwerte innerhalb von $10^{-4}$. |

| Referenz | Lag (Tage) | Beobachteter Altersmedian | Simulationsmedian [punktweise 95-%-Hülle] | Altersgruppen außerhalb (von 7) |
|---|---:|---:|---:|---:|
| Feste Modi | 7 | −0,303 | 0,000 [−0,010; 0,012] | 7 |
| Feste Modi | 14 | −0,040 | 0,001 [−0,011; 0,011] | 6 |
| Feste Modi | 28 | −0,032 | 0,000 [−0,011; 0,012] | 7 |
| Über AR marginalisiert | 7 | 0,464 | 0,489 [0,461; 0,515] | 4 |
| Über AR marginalisiert | 14 | 0,327 | 0,370 [0,346; 0,399] | 3 |
| Über AR marginalisiert | 28 | 0,111 | 0,212 [0,184; 0,238] | 7 |
| Modi neu geschätzt | 7 | −0,303 | −0,270 [−0,286; −0,253] | 6 |
| Modi neu geschätzt | 14 | −0,040 | −0,091 [−0,109; −0,077] | 5 |
| Modi neu geschätzt | 28 | −0,032 | −0,017 [−0,030; −0,0005] | 1 |

Die Referenz mit eingefrorenen Modi produziert nahezu null ACF und bildet den Einfluss der Modusschätzung auf die beobachtete bedingte ACF kaum ab. Bei erneuter Schätzung entstehen schon unter dem angepassten Modell deutlich negative Residualkorrelationen, insbesondere nach sieben Tagen. Das erklärt einen erheblichen Teil der beobachteten negativen ACF. Dennoch liegt der beobachtete Altersmedian bei allen drei Lags außerhalb der jeweiligen Hülle. Er ist nach 7 und 28 Tagen negativer und nach 14 Tagen weniger negativ als in der Referenz. Die entsprechenden einseitigen Monte-Carlo-Anteile in Richtung der Abweichung betragen **0,01**, **0,01** und **0,02**. In der über AR marginalisierten Diagnose liegt der Median nach sieben Tagen innerhalb der Hülle. Nach 14 und 28 Tagen fällt er unter deren Untergrenze. [Schnelle Simulationshüllen](../results/Temporal_Autokorrelation/validation/simulation_quick_W8_envelope.csv) · [Hüllen nach erneuter Modusschätzung](../results/Temporal_Autokorrelation/validation/simulation_modes_W8_envelope.csv)

Die Simulationshüllen sind punktweise und die Referenz bedingt auf die eingesetzten Modellparameter. Die NB2-Ziehungen sind ganzzahlig, während **8,56 %** der beobachteten W8-Wochenfallzahlen durch die Alterszuordnung nicht ganzzahlig sind. Die gesamte Aufbereitung und die erneute Schätzung der festen und der Varianzparameter wurden in den Replikaten nicht wiederholt. Die Simulation prüft die **Residual-ACF** in W8. Die Überdeckungswahrscheinlichkeit der IRR-KI und die Fehlerwahrscheinlichkeit der A1- oder B1-AR1-Wald-Tests wurden damit nicht geschätzt. Für W1 und W5 fehlen entsprechende Simulationsreferenzen. [Laufprotokoll der schnellen Serie](../results/Temporal_Autokorrelation/validation/simulation_quick_W8_runs.csv) · [Laufprotokoll der Modus-Serie](../results/Temporal_Autokorrelation/validation/simulation_modes_W8_runs.csv) · [Simulationsskript](../Scripts/Temporal_Autokorrelation/simulate_residual_acf.R)

## 8. Kovarianzzerlegung des Wald-Tests in W8

In W8 ist die Dispersionsformel in beiden Wochenmodellen gleich und alle $\theta_a$ werden frei geschätzt. Die Wald-Statistik wird mit den beiden Kontrastvektoren $d$ und den beiden Kovarianzmatrizen $V_C$ über Kreuz berechnet.

| Kontrastvektor | Kovarianz aus B1 | Kovarianz aus B1-AR1 |
|---|---:|---:|
| Aus B1 | 44,247 | 15,412 |
| Aus B1-AR1 | 38,729 | 13,097 |

Bei B1-Kovarianz senkt der Wechsel des Kontrastvektors $W$ von 44,25 auf 38,73. Bei unverändertem B1-Kontrastvektor senkt allein der Wechsel der Kovarianz $W$ auf 15,41. Gemittelt über beide Reihenfolgen des Austauschs entfallen **27,23 der insgesamt 31,15** Punkte Rückgang auf die Kovarianz und **3,92** auf die Kontrastschätzungen. Das entspricht rund **87 %** und **13 %** in dieser rechnerischen Zerlegung. [Gespeicherte Kreuzvergleiche](../results/Temporal_Autokorrelation/validation/wald_attribution_screen.csv)

Zusätzlich lässt sich $V_C=DRD$ in die Diagonalmatrix $D$ der Standardfehler der 18 **Altersdifferenzen** und ihre Korrelationsmatrix $R$ aufteilen. Aus den gespeicherten Objekten ergeben sich:

| Eingesetzte SE $D$ | Eingesetzte Korrelation $R$ | $W$ mit B1-Schätzern | $W$ mit B1-AR1-Schätzern |
|---|---|---:|---:|
| B1 | B1 | 44,247 | 38,729 |
| B1 | B1-AR1 | 39,330 | 32,816 |
| B1-AR1 | B1 | 17,511 | 15,629 |
| B1-AR1 | B1-AR1 | 15,412 | 13,097 |

Die SE dieser Altersdifferenzen steigen im Median auf das **1,635-Fache** (Spanne **1,495 bis 1,682**). Schon diese Änderung senkt die Statistik bei festgehaltenen B1-Schätzern und B1-Korrelationen auf 17,51. Die geänderten Korrelationen tragen zusätzlich zum Rückgang bei. Das erklärt, warum ähnliche Einzel-IRR und überlappende KI mit einem deutlich anderen gemeinsamen Test einhergehen können. Die eingesetzten Mischmatrizen dienen der rechnerischen Einordnung. Sie stammen jeweils aus Teilen zweier Fits und stellen keine eigenständigen Modellanpassungen dar. Die Zerlegung umfasst sämtliche durch die AR-Erweiterung ausgelösten Änderungen der geschätzten Kovarianz, einschließlich der neu angepassten NB2-Dispersion. [B1-Fit W8](../results/Zeitliche_Aufloesung/temporal_models/B1_W8.rds) · [B1-AR1-Fit W8](../results/Temporal_Autokorrelation/W8_B1_AR1.rds)

## 9. Einschränkungen und Modellentscheidung

| Frage | Geprüfter Befund | Geltungsbereich und offene Punkte |
|---|---|---|
| Zeitliche Abhängigkeit | B1-Residuen sind bei sieben Tagen in allen acht Wellen im Altersmedian positiv korreliert. In den drei AR-Fits liegt $\hat\rho$ zwischen 0,63 und 0,76. | In W8 bleiben Abweichungen von der Simulationsreferenz. Mit gemeinsamen stationären AR(1)-Parametern je Welle bleiben Unterschiede der zeitlichen Dynamik nach Alter oder Kreis sowie räumlich gekoppelte Zeitverläufe offen. |
| Stabilität der Effektschätzungen | Die 63 Richtungen gegenüber A1 stimmen überein, die medianen Änderungen der log-IRR sind klein. | Gezielte Auswahl von drei Wellen und ein Kovariatensatz. Äquivalenz und Übertragbarkeit auf die übrigen fünf Wellen bleiben offen. |
| Stabilität der Inferenz | W1 liefert in allen Spezifikationen wenig Evidenz für Unterschiede nach Alter. In W5 und W8 fällt die Evidenz in B1-AR1 deutlich schwächer aus. Der W5-Befund ändert sich auch bei gleicher Dispersionsfixierung. | Die absolute Kalibrierung der Wald-Tests und KI bleibt offen. W1 und W5 haben numerische Randrestriktionen. Die W8-Validierung beschränkt sich auf die Residual-ACF. |
| Direkte zeitliche Erweiterung von A1 | A1 liefert pro Kreis und Alter genau eine Wellenbeobachtung. Es passt ihre Streuung auf Wellenebene an. | Wochen-AR(1) ist auf dieser Datenstruktur nicht direkt identifizierbar. Die Analyse prüft auch keine Abhängigkeit zwischen den Wellen. |

**Empfehlung.** A1 für die wellenbezogene Hauptanalyse beibehalten und die Ergebnisse aus B1-AR1 für W1, W5 und W8 daneben berichten. A1 entspricht der Zielgröße der kumulativen Welleninzidenz, bündelt dünne Wochenzählungen und liefert in den drei Vergleichen dieselben Effektrichtungen. Die vorhandene Evidenz stützt eine explizite Berücksichtigung der zeitlichen Abhängigkeit bei **Inferenz aus Wochenmodellen**. Für A1 ist die zeitliche Sensitivitätsanalyse vor allem für die **Unsicherheit und den gemeinsamen Alterstest** entscheidend. Der W5-Altersbefund ist gegenüber der zeitlichen Spezifikation empfindlich. W8 bleibt angesichts der zeitlichen und der bereits dokumentierten räumlichen und strukturellen Sensitivität spezifikationsabhängig. Der niedrigere Wochen-AIC reicht zusammen mit den verbleibenden Diagnoseabweichungen und der beschränkten Wellenauswahl für einen Wechsel des Hauptmodells nicht aus. [Wellenbezogene Modellentscheidung](Zeitliche_Aufloesung.md#9-vorläufige-modellentscheidung) · [Räumliche und strukturelle Sensitivität von A1](modellauswahl/Modellauswahl_Gesamtbericht.md#11-modellgüte-robustheit-und-alternativen-option-d-option-iii)
