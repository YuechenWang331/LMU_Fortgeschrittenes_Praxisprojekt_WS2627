# A1: Sensitivität gegenüber dem Kovariatensatz (Task 02)

> **Archiv (01.12.2026):** Diese Analyse liegt über dem Kursniveau und gehört nicht mehr zum Hauptteil. „A1“ bezeichnet hier das frühere Hauptmodell mit Kreis-Faktor (Ladung je Altersgruppe), heute **A1_Faktor**. Das aktuelle A1 hat einen zufälligen Achsenabschnitt je Kreis ([Gesamtbericht](../Modellauswahl_Gesamtbericht.md)). Pfade in diesem Dokument zeigen auf die Archivordner.

**Stand 30.11.2026** · Teilprojekt „Modellauswahl“ · A1 bleibt ein Modellvorschlag. Die Projektgruppe legt den Kovariatensatz und das Modell fest. Alle alters- und wellenspezifischen Tests in diesem Dokument sind **explorativ**.

> Bezug: [`Modellauswahl_Gesamtbericht.md`](Modellauswahl_Gesamtbericht_ausfuehrlich_2026-12-01.md), Abschnitte 0.4 („Kovariatensatz: offen – wichtigster Punkt“), 4.3 (Tourismus 2020) und 12 (Kovariaten). Dort wurde die Empfindlichkeit nur für das Ausgangsmodell m1 geprüft. Der Gesamtbericht wurde in diesem Task **nicht** geändert.

## Kurzfassung

| Frage | Ergebnis | Abschnitt |
|---|---|---|
| Rechnung in Ordnung? | alle 56 Anpassungen konvergiert, Hessematrix positiv definit; K1 reproduziert A1 aus Skript 22 exakt (Abweichungen ≤ 5·10⁻¹⁶) | 4.1 |
| Wie stark ändern sich die Kreistyp-Effekte? | innerhalb der Confounder-Sätze wenig bis mäßig: K2 r = 0,99, K3 r = 0,88 (mittlere \|Δ log-IRR\| 0,019 bzw. 0,051). Stark ohne Kovariaten (K0 r = 0,57) und mit allen 26 Merkmalen (K5 r = 0,63) | 4.2 |
| Was ändert sich, Niveau oder Altersmuster? | vor allem das **Niveau** (Mittel über die Altersgruppen) des Kreistyp-Effekts: 81–91 % der Änderung in K2/K3. Das **Altersmuster** bleibt in K2/K3 fast gleich (r = 0,995 bzw. 0,93) | 4.3 |
| Haupttest Kreistyp × Alter | in K0–K4 durchgehend signifikant in **W2–W6** (Holm), nie in W1; W7 und W8 hängen vom Satz ab. Mit allen 26 Merkmalen nur noch W3 und W6 | 4.4 |
| Ist A1 robuster als m1? | **nein**: gleiche Empfindlichkeit (alle 26 Merkmale: r = 0,63 in A1 gegen 0,68 in m1; 6 Hauptkomponenten: 0,89 gegen 0,89). Der Kreis-Faktor fängt die Kovariatenwahl nicht ab | 4.5 |
| Tourismus 2020 ergänzt (Task 04) | ohne Bedeutung: größte Änderung eines Kreistyp-Koeffizienten 0,0007, Holm-p ändern sich um höchstens 0,0009 → **Task 04 erledigt** | 4.6 |

**Für die Gruppe:** Die Kernaussage „der Kreistyp-Effekt unterscheidet sich zwischen den Altersgruppen“ ist in W2–W6 gegenüber allen Confounder-Sätzen (K1–K3) robust. Wie hoch der Kreistyp-Effekt selbst ist („Stadt oder Land?“), hängt dagegen deutlich von der Adjustierung ab und muss immer mit dem Kovariatensatz berichtet werden. Die großen Änderungen entstehen erst mit Sätzen, die mögliche Mediatoren enthalten (K4, K5). Ob diese Merkmale Confounder oder Mediatoren sind, ist eine inhaltliche Entscheidung (DAG), die diese Rechnung nicht abnimmt.

---

## 1. Fragestellung

Im Ausgangsmodell m1 (ein NB-Modell je Welle und Altersgruppe) korrelieren die Kreistyp-Effekte mit drei Kovariaten und mit allen 26 Strukturmerkmalen nur mit r = 0,68; die Zahl der signifikanten Kreistyp-Koeffizienten sinkt von 54 auf 24 (Gesamtbericht 12.2). Für A1 war das noch nicht geprüft. A1 schätzt alle sieben Altersgruppen einer Welle gemeinsam und enthält einen Kreis-Faktor; ein Teil der Unterschiede zwischen Kreisen, den in m1 die Kovariaten aufnehmen, kann in A1 auch der Kreis-Faktor aufnehmen.

**Zentrale Fragen:**

1. Wie stark ändern sich die 168 Kreistyp-Koeffizienten (8 Wellen × 7 Altersgruppen × 3 Kreistypen gegen die Großstadt) von A1, wenn der Kovariatensatz wechselt?
2. Ändert sich der Haupttest „Kreistyp × Alter“ (Wald-Test, df 18 je Welle, Holm über 8 Wellen)?
3. Ist A1 dabei ähnlich empfindlich wie m1?
4. Nebenbei (Task 04): Was ändert die Ergänzung der fehlenden Tourismuswerte 2020?

## 2. Kovariatensätze

Die Sätze sind **inhaltlich** begründet und nicht nach Kreuzvalidierung oder AIC ausgewählt. Grundlage ist der Vorschlag aus Gesamtbericht 12.3: Confounder sind Merkmale, die sowohl den Kreistyp als auch die Inzidenz beeinflussen (soziale Lage, Altersstruktur). Merkmale, die selbst Urbanisierung messen oder auf dem Weg „Urbanisierung → Merkmal → Inzidenz“ liegen (Pendler, Zentralität, Kita-Personal), sind mögliche **Mediatoren**; ihre Adjustierung nimmt dem Kreistyp einen Teil des gesuchten Effekts (Überadjustierung).

| Satz | Kovariaten (z-standardisiert, je Altersgruppe eigener Koeffizient) | Rolle |
|---|---|---|
| K0 | keine (nur Kreistyp, Bundesland, Offset) | Untergrenze: Wie viel macht Adjustierung aus? |
| **K1** | SGB-II je 1.000, Anteil 65+, log Übernachtungen je Einwohner | **bisheriges A1, Referenz** |
| K1t | wie K1; Tourismus 2020 für 25 Kreise ergänzt | Task 04 |
| K2 | SGB-II je 1.000, Anteil 65+ | Kern-Confounder (soziale Lage, Altersstruktur), ohne Tourismus |
| K3 | PC1 + PC2 der 26 Strukturmerkmale | dieselben zwei Confounder-Dimensionen, breiter gemessen (Vorschlag 12.3) |
| K4 | 6 Hauptkomponenten (= S2 in m1) | zusätzlich Zentralität/Pendler, Pflege, Gewerbe/Tourismus, Asyl: enthält mögliche Mediatoren |
| K5 | alle 26 Strukturmerkmale (= S3 in m1) | obere Grenze der Adjustierung |

- **PCA** identisch zu [`19_covariates_pca_cv.R`](../../../Scripts/modellauswahl/archiv/19_covariates_pca_cv.R) (26 Merkmale, Mittelwerte 2020–2023, fehlende Werte durch den Median des Landes, Kaiser-Kriterium; die Ladungen stimmen mit [`pca_loadings.csv`](../../../results/modellauswahl/archiv/tables/pca_loadings.csv) überein). PC1 (27 %): soziale Lage/Benachteiligung; PC2 (19 %): Altersstruktur (alt vs. jung). Die Komponenten werden für das Modell z-standardisiert.
- **Tourismus 2020 (K1t):** Für 25 Kreise fehlt 2020; ihr Mittel stammt bisher nur aus 2021–2023 und ist zu hoch, weil 2020 das Tiefjahr war. Ergänzt wird der 2021-Wert des Kreises mal dem Median-Verhältnis 2020/2021 der übrigen 375 Kreise (0,966).
- **K5:** Pendlersaldo ist genau Einpendler − Auspendler (je 1.000) und damit linear abhängig; `glmmTMB` entfernt die Spalte. K5 enthält deshalb faktisch **25** Merkmale. In m1 (S3) gilt dasselbe.

## 3. Methode

A1 wird je Welle **exakt wie in [`22_main_model_tmb.R`](../../../Scripts/modellauswahl/archiv/22_a1faktor_model_tmb.R)** angepasst; nur der Kovariatenblock wechselt:

```
cases ~ grp + grp:kt + grp:state + grp:(Kovariaten) + rr(0 + grp | ags, d = 1) + offset(log Bevölkerung)
Familie NB2, dispformula ~ 0 + grp (θ je Altersgruppe), ML (Laplace), Randregel θ ≤ 10⁴
```

7 Sätze × 8 Wellen = 56 Anpassungen. Verglichen werden je Satz mit K1:

- **Kreistyp-Koeffizienten:** Korrelation der 168 log-IRR, mittlere und größte absolute Änderung, gleiche Richtung, Zahl der Koeffizienten mit 95-%-KI ohne 1 (unkorrigiert, nur zur Einordnung) und Verhältnis der Standardfehler.
- **Haupttest Kreistyp × Alter** wie in 22: Wald-Test „Kreistyp-Effekt in allen Altersgruppen gleich“ (18 Kontraste je Welle), Holm-Korrektur über die 8 Wellen je Satz.
- **Vergleich mit m1:** dieselben Kennzahlen für S0, S2, S3 aus [`cv_kt_sensitivity.csv`](../../../results/modellauswahl/archiv/tables/cv_kt_sensitivity.csv).
- **Kreis-Faktor:** Standardabweichung des Kreis-Faktors je Altersgruppe; zeigt, wie viel der Unterschiede zwischen Kreisen die Kovariaten statt des Zufallseffekts erklären.
- **AIC:** nur deskriptiv. Für die Wahl der Confounder ist es nicht das Kriterium (Gesamtbericht 12.3).

---

## 4. Ergebnisse

### 4.1 Konvergenz und Reproduktion

Alle 56 Anpassungen sind konvergiert, die Hessematrix ist überall positiv definit, der größte absolute Gradient liegt bei 0,12. Die Randregel θ(40–59) = 10⁴ greift wie in A1 in W4–W6; ohne Kovariaten (K0) nur in W4 und W6. K1 reproduziert alle 168 Kreistyp-Koeffizienten, Standardfehler und Wald-Statistiken von A1 aus Skript 22 exakt (Abweichungen ≤ 5·10⁻¹⁶). [Konvergenz je Satz und Welle](../../../results/modellauswahl/archiv/tables/a1kov_konvergenz.csv)

### 4.2 Kreistyp-Effekte im Vergleich zu K1

![Kreistyp-Effekte je Kovariatensatz gegen K1](../../../results/modellauswahl/archiv/figures/fig36_a1_kovsets_vergleich_k1.png)

**Was die Abbildung zeigt:** Je Panel ein alternativer Satz. Jeder Punkt ist einer der 168 Kreistyp-Koeffizienten; x = IRR in K1, y = IRR im alternativen Satz. Auf der gestrichelten Linie ändert sich nichts.

| Satz | r mit K1 | mittlere \|Δ\| | größte \|Δ\| | gleiche Richtung | signifikant (K1: 54) | verloren / neu | SE-Verhältnis (Median) |
|---|---:|---:|---:|---:|---:|---|---:|
| K0 ohne | 0,57 | 0,085 | 0,29 | 113 | 63 | 26 / 35 | 0,75 |
| K1t Tourismus ergänzt | 1,00 | 0,0002 | 0,0007 | 166 | 54 | 0 / 0 | 1,00 |
| K2 SGB-II + 65+ | 0,99 | 0,019 | 0,08 | 155 | 62 | 5 / 13 | 1,00 |
| K3 PC1 + PC2 | 0,88 | 0,051 | 0,26 | 128 | 41 | 26 / 13 | 0,95 |
| K4 6 Hauptkomponenten | 0,89 | 0,042 | 0,21 | 143 | 33 | 27 / 6 | 1,00 |
| K5 alle Merkmale | 0,63 | 0,075 | 0,36 | 106 | 22 | 38 / 6 | 1,11 |

Δ auf der log-IRR-Skala; „signifikant“ = 95-%-KI ohne 1, unkorrigiert, nur zur Einordnung. „Gleiche Richtung“ zählt auch Koeffizienten nahe 0 mit, deren Vorzeichen zufällig wechselt. [Tabelle](../../../results/modellauswahl/archiv/tables/a1kov_vergleich.csv) · [je Welle](../../../results/modellauswahl/archiv/tables/a1kov_vergleich_welle.csv) · [je Kreistyp](../../../results/modellauswahl/archiv/tables/a1kov_vergleich_typ.csv)

- **Tourismus ist für die Kreistyp-Effekte fast bedeutungslos.** Ohne Tourismus (K2) ändern sich die Koeffizienten im Mittel um 0,019, und die Zahl signifikanter Koeffizienten steigt leicht (54 → 62).
- **Breiter gemessene Confounder (K3)** verschieben die Effekte stärker (mittlere |Δ| 0,051), am meisten in W1 (0,128) und W8 (0,060). Beispiel dünn besiedelte Kreise (T4), geometrisches Mittel über die Altersgruppen: W1 0,78 → 0,90, W2 1,10 → 1,04. Die Zahl signifikanter T4-Koeffizienten sinkt von 23 auf 13.
- **Alle Merkmale (K5)** verändern die Effekte in einzelnen Wellen fast vollständig: In W3 und W4 korrelieren die Koeffizienten mit K1 nur noch mit r = 0,02 bzw. 0,10. Der „ländliche Überschuss“ von T4 in W3/W4 (1,13/1,09 in K1) verschwindet (0,93/0,94). Ein Teil des Signifikanzverlusts kommt von breiteren Standardfehlern (Median +11 %, Kollinearität von 25 Merkmalen).
- **Ohne Kovariaten (K0)** sind die Standardfehler der Kreistyp-Koeffizienten um rund 25 % kleiner. Die Strukturmerkmale hängen mit dem Kreistyp zusammen und erhöhen dessen Schätzunsicherheit, sobald sie im Modell sind.

![Dünn besiedelte Kreise gegen Großstädte mit vier Kovariatensätzen](../../../results/modellauswahl/archiv/figures/fig38_a1_kovsets_t4_alter.png)

**Was die Abbildung zeigt:** IRR dünn besiedelter Kreise gegen kreisfreie Großstädte je Altersgruppe und Welle für K0, K1, K3 und K5; Linie: 95-%-KI von K1. Innerhalb einer Welle verschieben sich die Punkte eines Satzes meist gemeinsam (Niveau), die Form über das Alter bleibt ähnlich, z. B. 0–5 in W5–W8 unter den übrigen Altersgruppen und 80+ in W2/W3 am höchsten. Ausnahme ist K5 in W3/W4.

### 4.3 Niveau oder Altersmuster?

Die Änderung je Welle und Kreistyp wird zerlegt in das **Niveau** (ungewichtetes Mittel der sieben altersspezifischen log-IRR, „Stadt oder Land insgesamt“) und das **Altersmuster** (Abweichung jeder Altersgruppe von diesem Mittel, „Kreistyp × Alter“).

| Satz | Anteil des Niveaus an Σ Δ² | mittlere \|Δ\| Niveau | mittlere \|Δ\| Altersmuster | r Altersmuster mit K1 | r Niveau mit K1 |
|---|---:|---:|---:|---:|---:|
| K0 ohne | 73 % | 0,077 | 0,041 | 0,73 | 0,44 |
| K2 SGB-II + 65+ | 91 % | 0,019 | 0,005 | 0,995 | 0,98 |
| K3 PC1 + PC2 | 81 % | 0,049 | 0,019 | 0,93 | 0,87 |
| K4 6 Hauptkomponenten | 66 % | 0,037 | 0,022 | 0,91 | 0,90 |
| K5 alle Merkmale | 63 % | 0,063 | 0,041 | 0,70 | 0,59 |

[Tabelle](../../../results/modellauswahl/archiv/tables/a1kov_zerlegung.csv)

Die Kovariaten verschieben vor allem das Niveau. Das ist plausibel: Ein Strukturmerkmal, das mit dem Kreistyp zusammenhängt, verändert den Vergleich Stadt gegen Land in allen Altersgruppen ähnlich. Innerhalb der Confounder-Sätze K2/K3 bleibt das Altersmuster fast unverändert (r = 0,995 bzw. 0,93). Erst mit allen Merkmalen ändert sich auch das Muster deutlich (r = 0,70).

### 4.4 Haupttest Kreistyp × Alter

![Haupttest je Kovariatensatz und Welle](../../../results/modellauswahl/archiv/figures/fig37_a1_kovsets_haupttest.png)

| Welle | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 |
|---|---|---|---|---|---|---|---|---|
| signifikant (Holm < 0,05) in … von 7 Sätzen | 0 | 6 | 7 | 6 | 6 | 7 | 2 | 5 |
| davon in K1–K3 (Confounder-Sätze) | 0 von 3 | 3 | 3 | 3 | 3 | 3 | 1 (K3) | 3 |

[Wald-Tests je Satz und Welle](../../../results/modellauswahl/archiv/tables/a1kov_tests.csv) · [Holm-p](../../../results/modellauswahl/archiv/tables/a1kov_tests_holm.csv)

- **Robust:** W3 und W6 sind in allen sieben Sätzen signifikant, W2, W4 und W5 in allen außer K5. W1 ist in keinem Satz signifikant.
- **Satzabhängig:** W7 nur in K0 und K3 (K1: 0,11). W8 in K0–K3 (0,014–0,040), nicht in K4/K5 (0,97 bzw. 1,0). Das bestätigt den bisherigen Vorschlag, W8 als „spezifikationsabhängig“ zu berichten; für W7 gilt dasselbe. W2 hängt hier nur an K5. Gegenüber Rang 2 und INLA war W2 bereits als spezifikationsabhängig eingestuft (Gesamtbericht 0.3).
- Der Haupttest ist robuster als die einzelnen Koeffizienten, weil er nur Unterschiede **zwischen** den Altersgruppen prüft und damit vom Niveau (4.3) nicht abhängt. In K3 steigt die Wald-Statistik in W5/W6 sogar (χ² 45 → 58 bzw. 93 → 123).

### 4.5 Ist A1 weniger empfindlich als m1?

| Satz in A1 / in m1 | r mit Referenz A1 | r mit Referenz m1 | mittlere \|Δ\| A1 | mittlere \|Δ\| m1 | signifikant A1 | signifikant m1 |
|---|---:|---:|---:|---:|---:|---:|
| K0 / S0 ohne | 0,57 | 0,49 | 0,085 | 0,094 | 63 | 60 |
| K4 / S2 6 Hauptkomponenten | 0,89 | 0,89 | 0,042 | 0,045 | 33 | 36 |
| K5 / S3 alle Merkmale | 0,63 | 0,68 | 0,075 | 0,075 | 22 | 24 |

Referenz jeweils K1 bzw. S1 mit 54 signifikanten Koeffizienten. [Tabelle](../../../results/modellauswahl/archiv/tables/a1kov_m1_vergleich.csv)

**Nein.** A1 reagiert praktisch genauso auf den Kovariatensatz wie m1. Der Kreis-Faktor ändert daran nichts: Seine Standardabweichung (Median über Altersgruppen) bleibt über die Sätze fast gleich, z. B. W1 0,42 (K0), 0,41 (K1), 0,38 (K5), W5 0,089 / 0,085 / 0,084. Die Strukturmerkmale erklären also nur einen kleinen Teil der Kreis-Unterschiede, die nach Kreistyp und Bundesland übrig bleiben. Sie verändern aber den Kreistyp-Kontrast, weil sie mit dem Kreistyp zusammenhängen. [Kreis-Faktor je Satz](../../../results/modellauswahl/archiv/tables/a1kov_kreisfaktor.csv)

**AIC (Summe über 8 Wellen, nur deskriptiv)** gegenüber K1: K0 +696, K2 +56, K3 −83 (mit weniger Parametern), K4 −544, K5 −1.087. Mehr Merkmale verbessern die Anpassung, ändern aber die Größe, die wir schätzen wollen. Für die Wahl der Confounder ist das AIC kein Kriterium (Gesamtbericht 12.3). [AIC](../../../results/modellauswahl/archiv/tables/a1kov_aic.csv)

### 4.6 Tourismus 2020 (Task 04)

Mit ergänztem Tourismus 2020 (K1t) ändert sich kein Kreistyp-Koeffizient um mehr als 0,0007 (Mittel 0,0002), die Holm-p-Werte um höchstens 0,0009. Die Tourismus-Koeffizienten selbst bleiben gleich (−0,10 bis 0,02 je SD). Die Verzerrung durch die fehlenden Werte 2020 ist für A1 **ohne Bedeutung**; Task 04 ist damit erledigt. Wird ein Satz ohne Tourismus gewählt (K2, K3), entfällt die Frage ganz.

---

## 5. Folgerungen für die Gruppe

1. **Kernaussage robust:** Der Haupttest Kreistyp × Alter ist in W2–W6 unter allen Confounder-Sätzen (K1–K3) signifikant, das Altersmuster bleibt nahezu gleich. Die Wahl zwischen K1, K2 und K3 ändert die Antwort auf die Kernfrage nicht.
2. **Niveau mit Satz berichten:** Wie stark Stadt und Land sich insgesamt unterscheiden, hängt vom Kovariatensatz ab (z. B. T4 in W1: 0,78 mit K1, 0,90 mit K3). Solche Aussagen nur zusammen mit dem Kovariatensatz und als Bandbreite über K1–K3 berichten.
3. **Wahl zwischen K1, K2, K3 (inhaltlich):** Tourismus spielt für die Kreistyp-Effekte keine Rolle (K1 ≈ K2). K3 misst soziale Lage und Altersstruktur breiter, verschiebt das Niveau stärker und passt nach AIC mit weniger Parametern etwas besser. PC1 enthält allerdings auch Auspendler (Ladung −0,33), also ein Mobilitätsmerkmal. Einzelmerkmale (K1/K2) sind leichter zu interpretieren.
4. **K4/K5 nur als Sensitivität:** Sie enthalten mögliche Mediatoren (Pendler, Zentralität, Kita). Ihre großen Änderungen sind deshalb nicht einfach „robuster adjustiert“, sondern können Überadjustierung sein. Ob ein Merkmal Confounder oder Mediator ist, entscheidet der DAG.
5. **Folgen für andere Analysen:** Option D, Option III (INLA), Rang 2 und B1-AR1 verwenden K1. Bleibt K1 der Hauptsatz und K2/K3 die Sensitivität, muss nichts neu gerechnet werden. Wird K3 Hauptsatz, wären diese Analysen mit K3 zu wiederholen.
6. **Task 04 (Tourismus 2020)** ist erledigt (4.6).

## 6. Einschränkungen

- Die Sätze sind ein begründeter Vorschlag, kein in der Gruppe abgestimmter DAG.
- Die Strukturmerkmale sind Mittelwerte 2020–2023 und enthalten damit Pandemiejahre; Werte von 2019 liegen nicht vor.
- Die PCA verwendet dieselben Imputationen wie Skript 19 und ist auf allen 400 Kreisen bestimmt.
- Alle Tests sind modellbasiert. Die Residualkorrelation zwischen Altersgruppen desselben Kreises (Task 01) und die räumliche Autokorrelation sind hier nicht berücksichtigt und können die Kalibrierung des Wald-Tests beeinflussen. Holm korrigiert innerhalb eines Satzes über die Wellen, nicht über die Sätze; die Sätze dienen der Sensitivität, nicht der Auswahl.
- Die Zahl signifikanter Koeffizienten mischt Änderungen der Schätzer und der Standardfehler und dient nur zur Einordnung.

## 7. Reproduzierbarkeit

| Skript | Inhalt | Laufzeit (macOS, aarch64, 10 Kerne) |
|---|---|---|
| [`28_a1_kovsets_01_fit.R`](../../../Scripts/modellauswahl/archiv/28_a1_kovsets_01_fit.R) | Kovariaten und PCA, A1 je Satz und Welle (wie Skript 22), kompakte Ergebnisse; fortsetzbar | 3,5 min mit 9 Kernen (Einzelfit 13–130 s, K5 am längsten) |
| [`28_a1_kovsets_02_auswertung.R`](../../../Scripts/modellauswahl/archiv/28_a1_kovsets_02_auswertung.R) | Reproduktion, Vergleiche, Zerlegung, Wald-Tests, m1-Vergleich, fig36–fig38 | ca. 15 s |

```bash
KOV_CORES=9 Rscript Scripts/modellauswahl/archiv/28_a1_kovsets_01_fit.R
```

```bash
LANG=de_DE.UTF-8 Rscript Scripts/modellauswahl/archiv/28_a1_kovsets_02_auswertung.R
```

Das Auswertungsskript bricht ohne UTF-8-Locale ab, weil sonst Umlaute in den Abbildungen zerstört werden. Einstellungen für 01: `KOV_CORES` (Standard 8), `KOV_SETS`, `KOV_WAVES` (Teilmengen), `KOV_REFIT=1` (vorhandene Anpassungen neu rechnen). Die Skripte sind **nicht** in `run_all.R` eingetragen. Die Anpassungen sind deterministisch (keine Zufallszahlen).

**Erzeugte Dateien:**

- **Abbildungen** (`results/modellauswahl/figures/`): `fig36_a1_kovsets_vergleich_k1.png`, `fig37_a1_kovsets_haupttest.png`, `fig38_a1_kovsets_t4_alter.png`.
- **Tabellen** (`results/modellauswahl/tables/`, Präfix `a1kov_`): `konvergenz`, `kt_coef`, `vergleich`, `vergleich_welle`, `vergleich_typ`, `zerlegung`, `tests`, `tests_holm`, `m1_vergleich`, `kreisfaktor`, `kov_coef`, `aic`.
- **Kompakte Objekte** (`data_processed/modellauswahl/archiv/kovsets/`, 544 KB): `kovariaten.rds` (Kreis-Kovariaten aller Sätze), `fit_<Satz>_<Welle>.rds` (Koeffizienten, Kovarianz des Kreistyp-Blocks, Tests, θ, Kreis-Faktor). Sie enthalten keine Fallzahlen.

**Paketversionen:** R 4.5.1 (aarch64-apple-darwin20) · glmmTMB 1.1.15.2 (Hinweis beim Laden: „unter R 4.5.2 erstellt“) · TMB 1.9.25 · data.table 1.17.8 · ggplot2 4.0.1 · ragg 1.5.2 · scales 1.4.0 · parallel (Basis-R, `mclapply`).

### KI-Unterstützung (Dokumentation nach den LMU-Hinweisen)

- **Werkzeug:** Claude (Anthropic), Modell Claude Opus 5.5, in der Claude-Code-Desktop-App, am 30.11.2026.
- **Umfang der Unterstützung:** Lesen der vorhandenen Skripte und Berichte; Vorschlag der Kovariatensätze; Programmierung der Skripte `28_a1_kovsets_01` und `02`; Ausführen der Rechnungen; Entwurf der Abbildungen und dieses Berichts einschließlich der Interpretation.
- **Datenverarbeitung:** Alle Rechnungen liefen **lokal** in R. Die Rohdatendateien wurden nicht an den KI-Dienst übertragen. Der KI-Assistent hat aggregierte Ausgaben der lokalen Rechnungen gelesen (Koeffizienten, Teststatistiken, Kennzahlen, Namen der vier Kreise mit Kreistyp-Wechsel aus der Vorprüfung zu Task 05).
- **Verantwortung:** Die fachliche Bewertung, die Festlegung des Kovariatensatzes und die Modellentscheidung liegen bei der Projektgruppe.
