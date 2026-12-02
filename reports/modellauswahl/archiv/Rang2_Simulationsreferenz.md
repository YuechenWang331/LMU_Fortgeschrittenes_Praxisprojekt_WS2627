# Rang 2 mit eigener Simulationsreferenz

> **Archiv (01.12.2026):** Diese Analyse liegt über dem Kursniveau und gehört nicht mehr zum Hauptteil. „A1“ bezeichnet hier das frühere Hauptmodell mit Kreis-Faktor (Ladung je Altersgruppe), heute **A1_Faktor**. Das aktuelle A1 hat einen zufälligen Achsenabschnitt je Kreis ([Gesamtbericht](../Modellauswahl_Gesamtbericht.md)). Pfade in diesem Dokument zeigen auf die Archivordner.

**Stand 01.12.2026** · Teilprojekt „Modellauswahl“ · Rang 2 ist ein Kandidat neben A1; die Modellentscheidung trifft die Projektgruppe. Alle alters- und wellenspezifischen Tests in diesem Dokument sind **explorativ**.

> **Bezug:** [`A1_Simulationsbasierte_Residualdiagnostik.md`](A1_Simulationsbasierte_Residualdiagnostik.md), 9.2 Punkt 1; [`Modellauswahl_Gesamtbericht.md`](Modellauswahl_Gesamtbericht_ausfuehrlich_2026-12-01.md), Abschnitte 11.5 (Rang 2) und 15. Ergänzt [`A1_Kalibrierung_Haupttest.md`](A1_Kalibrierung_Haupttest.md). Der Gesamtbericht wurde in diesem Task **nicht** geändert.

## Kurzfassung

| Frage | Ergebnis | Abschnitt |
|---|---|---|
| Rechnung in Ordnung? | Alle 800 Neuanpassungen sind konvergiert. Beide Startwerte erreichen jedes Mal dieselbe Lösung (\|ΔlogLik\| ≤ 0,1) | 3.1 |
| Bildet Rang 2 die Abhängigkeit zwischen den Altersgruppen ab? | **teilweise.** 91 von 168 Residualkorrelationen liegen außerhalb der eigenen Referenz (A1: 126), bei benachbarten Altersgruppen 29 von 48 (A1: 39). Bei einem passenden Modell wären etwa 8–12 zu erwarten | 3.2 |
| Wo passt Rang 2, wo nicht? | gut in W1, W4 und W8 (5–9 von 21 Paaren außerhalb), schlecht in W2, W3 und W5–W7 (13–17 von 21). Die Kinder (0–5 mit 6–17) passen nur in W2 und W3, die Älteren (60–69 mit 70–79 und 70–79 mit 80+) zusammen nur in W4 und W8 | 3.2 |
| Dispersion je Altersgruppe | besser als A1: 17 von 56 außerhalb (A1: 30), jeweils nur knapp | 3.3 |
| Ist der Haupttest von Rang 2 kalibriert, wenn Rang 2 stimmt? | annähernd: 6,9 % Ablehnungen bei nominal 5 % (95-%-Intervall 5,3–8,8 %). Das entspricht A1 unter der A1-Wahrheit (7,1 %) | 3.4 |
| Lokale Optima | Auf simulierten Rang-2-Daten gibt es keine; auf den echten Daten schon (Gesamtbericht 11.5). Das spricht für eine Struktur, die zwei Faktoren nicht eindeutig abbilden | 3.1 |

**Für die Gruppe:** Rang 2 ist eine echte Verbesserung gegenüber A1: AIC, Residualkorrelationen und Dispersion sind besser. Die Abhängigkeit zwischen den Altersgruppen eines Kreises beschreibt Rang 2 aber nicht vollständig. Kinder und Ältere bilden je einen eigenen Block, und zwei Faktoren reichen nicht für beide Blöcke und das Gesamtniveau des Kreises zugleich. Die Kalibrierungsfrage aus Task 1 stellt sich deshalb auch für Rang 2. Inhaltlich ändert sich nichts: Rang 2 bestätigt W3–W6, W2 ist auch dort nicht signifikant.

---

## 1. Fragestellung

Nach A1 liegen 126 von 168 Residualkorrelationen (21 Paare von Altersgruppen × 8 Wellen) außerhalb dessen, was A1 selbst erzeugt (Task 01). Rang 2 (A1 mit zwei statt einem Kreis-Faktor, [`25_rank2_tmb.R`](../../../Scripts/modellauswahl/archiv/25_rank2_tmb.R)) senkt die rohen Residualkorrelationen deutlich, zum Teil bis ins Negative. Das allein zeigt noch keine bessere Anpassung: Bedingte Residuen sind auch bei richtigem Modell nicht unkorreliert, und mit mehr Zufallseffekten werden sie stärker negativ korreliert (Schrumpfung). Rang 2 braucht deshalb eine eigene Referenz aus Simulation und Neuanpassung, so wie A1 in Task 01.

**Zentrale Fragen:**

1. Liegen die beobachteten Residualkorrelationen von Rang 2 in dem Bereich, den Rang 2 selbst erzeugt?
2. Gilt das auch für die Pearson-Dispersion je Altersgruppe?
3. Ist der Wald-Test Kreistyp × Alter von Rang 2 kalibriert, wenn Rang 2 das richtige Modell ist?

## 2. Methode

**Modell:** Rang 2 wie in Skript 25:

```
cases ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + rr(0 + grp | ags, d = 2) + offset(log Bevölkerung)
Familie NB2, dispformula ~ 0 + grp, ML (Laplace), Randregel θ ≤ 10⁴
```

Je Welle wird der in 25 gewählte Startwert verwendet ([`rank2_starts.csv`](../../../results/modellauswahl/archiv/tables/rank2_starts.csv), Spalte `gewaehlt`). Das Skript bricht ab, wenn die Loglikelihood um mehr als 10⁻³ abweicht.

**Simulation (100 Replikationen je Welle):**

1. Wahrheit = das an die echten Daten angepasste Rang 2, mit allen Kreistyp-Effekten wie geschätzt (anders als in Task 1 keine H0).
2. Seed 40261201 + 100.000 × Nummer der Welle + r. Kreis-Effekte ~ N(0, L Lᵀ) mit der geschätzten Ladungsmatrix L (7 × 2), Fallzahlen ~ NB2 mit den geschätzten θ.
3. Rang 2 neu anpassen mit zwei Startwerten: (a) die Ladungen der beobachteten Anpassung, (b) der Standardstart von `glmmTMB`. Gewählt wird wie in 25 die Lösung mit der höchsten Loglikelihood unter denen mit Konvergenz und positiv definiter Hessematrix. In Skript 25 waren es 5 Starts, hier aus Zeitgründen 2.
4. Kennzahlen wie auf den echten Daten:
   - Korrelation der bedingten Pearson-Residuen zwischen den Altersgruppen eines Kreises (21 Paare);
   - Pearson-Dispersion je Altersgruppe (Definition aus 22);
   - Wald-Test der 18 Kreistyp-Kontraste gegen ihre wahren Werte (prüft die Kalibrierung des Tests).

**Vergleich:** Je Kennzahl wird geprüft, ob der beobachtete Wert im 95-%-Bereich (2,5- bis 97,5-%-Quantil) der Replikationen liegt. Für A1 stammt die Referenz aus Task 01 (500 Replikationen je Welle aus dem angepassten A1, [`a1diag_boot_residkorrelation.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_residkorrelation.csv)). Bei 168 Paaren und einem passenden Modell wären etwa 8 außerhalb zu erwarten. Mit nur 100 Replikationen sind die Quantile unsicherer; das erhöht die Zahl etwas, auf geschätzt bis zu 12.

## 3. Ergebnisse

### 3.1 Konvergenz und Startwerte

- **Konvergenz:** Alle 800 Neuanpassungen sind mit beiden Startwerten konvergiert und haben eine positiv definite Hessematrix ([`r2ref_konvergenz.csv`](../../../results/modellauswahl/archiv/tables/r2ref_konvergenz.csv)).
- **Startwerte:** Beide Starts erreichen in allen 800 Fällen dieselbe Loglikelihood (\|ΔlogLik\| ≤ 0,1). Gewählt wurde je etwa zur Hälfte der eine oder der andere; die Unterschiede liegen in der Rechengenauigkeit.
- **Randregel:** Sie greift in 10–98 von 100 Replikationen je Welle, häufiger als bei A1.

**Lokale Optima nur auf echten Daten:** Auf den echten Daten hatte Rang 2 lokale Optima. In W2 lieferte der Standardstart eine andere Lösung (Holm 0,017 statt 0,12; Gesamtbericht 11.5). Auf Daten, die tatsächlich aus Rang 2 stammen, tritt das nicht auf. Die Mehrdeutigkeit kommt also von den echten Daten: Dort gibt es mehrere, ähnlich gute Zwei-Faktor-Näherungen an eine reichere Struktur.

### 3.2 Residualkorrelationen

![Residualkorrelation gegen eigene Referenz](../../../results/modellauswahl/archiv/figures/fig41_rang2_residkor_referenz.png)

*Abbildung 1 ([`fig41_rang2_residkor_referenz.png`](../../../results/modellauswahl/archiv/figures/fig41_rang2_residkor_referenz.png)): Beobachtete Residualkorrelation je Welle für vier Paare (Punkt; Dreieck = außerhalb) und 95-%-Bereich der eigenen Simulationsreferenz (Balken). Blau: A1, orange: Rang 2.*

**Gesamt** ([`r2ref_residkor_zusammenfassung.csv`](../../../results/modellauswahl/archiv/tables/r2ref_residkor_zusammenfassung.csv)):

| Modell | außerhalb (von 168) | oberhalb | unterhalb | benachbarte Altersgruppen außerhalb (von 48) |
|---|---|---|---|---|
| A1 | 126 | 55 | 71 | 39 |
| Rang 2 | **91** | 46 | 45 | **29** |
| erwartet bei passendem Modell | ca. 8–12 | | | ca. 2–4 |

**Je Welle** (Paare außerhalb, von 21; [`r2ref_residkor.csv`](../../../results/modellauswahl/archiv/tables/r2ref_residkor.csv)):

| | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 |
|---|---|---|---|---|---|---|---|---|
| A1 | 18 | 18 | 17 | 13 | 17 | 15 | 16 | 12 |
| Rang 2 | 9 | 14 | 13 | **6** | 17 | 13 | 14 | **5** |

**Die zwei Blöcke** (Abbildung 1):

- **Kinder (0–5 mit 6–17):**
  - In W2 und W3 fängt Rang 2 diesen Block auf; die beobachtete Korrelation liegt knapp außerhalb bzw. innerhalb der Referenz (W2: −0,59 gegen −0,72 bis −0,62; W3: −0,52 gegen −0,64 bis −0,48).
  - In W1 und W4–W8 bleibt die Korrelation positiv (0,17–0,52), während Rang 2 Werte um 0 erzeugt (oberes Quantil ≤ 0,09).
- **Ältere (60–69 mit 70–79, 70–79 mit 80+):**
  - 60–69 mit 70–79 liegt in W1 und W4–W8 in der Referenz, in W2 und W3 darüber.
  - 70–79 mit 80+ passt nur in W4 und W8. In W2, W3 und W5 liegt es mit 0,25–0,45 weit über der Referenz (obere Grenze −0,03 bis −0,01), in W1, W6 und W7 um 0,01–0,09 darüber.
- **Muster:** Rang 2 nutzt seinen zweiten Faktor in W2/W3 für die Kinder und in W4–W8 überwiegend für die Älteren. Beides zugleich gelingt in keiner Welle. Am schlechtesten passt W5 (17 von 21 außerhalb, wie bei A1). Dort ist der Kinder-Block stark (0,52), und auch 70–79 mit 80+ passt nicht.

### 3.3 Pearson-Dispersion je Altersgruppe

| Modell | außerhalb (von 56) | oberhalb | unterhalb |
|---|---|---|---|
| A1 | 30 | 30 | 0 |
| Rang 2 | **17** | 16 | 1 |

Quelle: [`r2ref_dispersion.csv`](../../../results/modellauswahl/archiv/tables/r2ref_dispersion.csv).

Rang 2 überschreitet die obere Grenze seltener als A1, aber ähnlich knapp: im Median um 0,02 bei beiden Modellen, höchstens um 0,045 (A1: 0,075). Die einzige Unterschreitung ist W7 70–79 (0,396 gegen die untere Grenze 0,398). Das ist die Altersgruppe, deren θ in W7 durch die Randregel festgehalten wird.

### 3.4 Kalibrierung des Rang-2-Haupttests

Wald-Test der 18 Kreistyp-Kontraste gegen ihre wahren Werte, wenn Rang 2 das richtige Modell ist ([`r2ref_wald_kalibrierung.csv`](../../../results/modellauswahl/archiv/tables/r2ref_wald_kalibrierung.csv)):

| | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | alle |
|---|---|---|---|---|---|---|---|---|---|
| p < 0,05 | 5 % | 6 % | 4 % | 4 % | 11 % | 8 % | 7 % | 10 % | **6,9 %** (5,3–8,8 %) |
| p < 0,01 | 1 % | 1 % | 1 % | 1 % | 3 % | 2 % | 3 % | 1 % | 1,6 % |
| Mittel χ² / 18 | 1,05 | 1,08 | 1,02 | 1,04 | 1,06 | 1,05 | 1,07 | 1,10 | 1,06 |

- Mit richtig spezifiziertem Modell ist der Test leicht liberal (6,9 %), wie A1 unter der A1-Wahrheit (7,1 %, Task 1). Das ist eine Eigenschaft der endlichen Stichprobe mit 400 Kreisen und der Laplace-Näherung, kein Problem von Rang 2.
- Je Welle (n = 100) ist die Schwankung groß; W5 und W8 (11 % bzw. 10 %) sind mit Zufall vereinbar.
- **Auf den echten Daten** ist Rang 2 nach 3.2 nicht richtig spezifiziert. Sein nominaler Test ist dort deshalb vermutlich ebenfalls etwas liberal, wie A1 in Task 1.
- Die Rang-2-Ergebnisse auf den echten Daten (Holm, aus [`a1kal_beobachtet.csv`](../../../results/modellauswahl/archiv/tables/a1kal_beobachtet.csv)): W3–W6 ≤ 0,002, W8 0,024, W2 0,12, W7 0,12, W1 0,56.

## 4. Folgerungen für die Gruppe

1. **Rang 2 ist besser als A1, aber nicht ausreichend.** Es verringert die Fehlanpassung (Residualkorrelationen außerhalb: 126 → 91 von 168; Dispersion: 30 → 17 von 56), erreicht aber nicht das Niveau eines passenden Modells (ca. 10 von 168).
2. **Die Abhängigkeit hat mindestens drei Dimensionen:** das Gesamtniveau des Kreises, einen Kinder-Block und einen Älteren-Block. Ein Modell, das das abbildet, bräuchte drei Faktoren (`rr(…, d = 3)`) oder eine unstrukturierte Kovarianz (`us(0 + grp | ags)`, 28 Parameter). Beides ist nicht gerechnet. Rang 2 zeigt schon lokale Optima, mit mehr Faktoren wird die Schätzung eher schwieriger.
3. **Für die Kernaussage reicht das bisherige Vorgehen.** A1 und Rang 2 liefern dieselben Wellen mit deutlichem Altersmuster (W3–W6). Nach Task 1 bleiben diese auch nach Kalibrierung signifikant. Ein reicheres Modell für den Kreis-Effekt würde vor allem die Grenzfälle W2 und W8 klären.
4. **Vorschlag:** A1 als Arbeitsmodell behalten, Rang 2 als Robustheitsprüfung berichten und die Grenzen beider Modelle (Restabhängigkeit, leicht liberaler Test) offen nennen.

## 5. Einschränkungen

- **100 Replikationen je Welle:** Die 95-%-Bereiche aus 100 Replikationen sind unsicherer als die aus 500 für A1. Bei einem passenden Modell lägen deshalb etwas mehr als 5 % der Paare außerhalb. Am Befund ändert das nichts: 91 von 168 liegen weit darüber.
- **2 statt 5 Startwerte:** Da beide Starts immer dieselbe Lösung finden, ist das hier unkritisch.
- **Gleicher Datensatz für Wahrheit und Vergleich:** Die Referenz wird aus dem auf denselben Daten angepassten Rang 2 erzeugt. Das ist dasselbe Vorgehen wie bei A1 in Task 01.
- **Die Paare sind nicht unabhängig:** Die 21 Paare einer Welle hängen zusammen; die Zahl „außerhalb“ ist eine Beschreibung und kein formaler Test.

## 6. Reproduzierbarkeit

| Skript | Inhalt | Laufzeit (macOS, aarch64, 10 Kerne) |
|---|---|---|
| [`30_rang2_ref_01_sim.R`](../../../Scripts/modellauswahl/archiv/30_rang2_ref_01_sim.R) | Setup (Rang 2 auf den echten Daten, Kontrolle gegen 25) und Replikationen; fortsetzbar. Nutzt die Funktionen aus [`29_kalib_00_funs.R`](../../../Scripts/modellauswahl/archiv/29_kalib_00_funs.R) | ca. 2 h 15 min mit 9 Kernen (je Replikation 38–109 s, W4–W6 am längsten) |
| [`30_rang2_ref_02_auswertung.R`](../../../Scripts/modellauswahl/archiv/30_rang2_ref_02_auswertung.R) | Vergleich mit der A1-Referenz aus Task 01, Tabellen, fig41 | ca. 10 s |

```bash
R2R_B=100 R2R_CORES=9 R2R_CHUNK=27 Rscript Scripts/modellauswahl/archiv/30_rang2_ref_01_sim.R
```

```bash
LANG=de_DE.UTF-8 Rscript Scripts/modellauswahl/archiv/30_rang2_ref_02_auswertung.R
```

**Einstellungen für 01:** `R2R_B` (Replikationen je Welle, Standard 100), `R2R_CORES` (Standard 8), `R2R_WAVES` (Teilmenge der Wellen), `R2R_CHUNK` (Größe der Pakete). Ein erneuter Aufruf mit größerem `R2R_B` rechnet nur die fehlenden Replikationen; jede Replikation hat ihren eigenen Seed.

Das Auswertungsskript braucht die Task-01-Tabellen `a1diag_boot_residkorrelation.csv` und `a1diag_boot_dispersion.csv` und bricht ohne UTF-8-Locale ab. Die Skripte sind **nicht** in `run_all.R` eingetragen.

**Erzeugte Dateien:**

- **Abbildung** (`results/modellauswahl/figures/`): `fig41_rang2_residkor_referenz.png`.
- **Tabellen** (`results/modellauswahl/tables/`, Präfix `r2ref_`): `konvergenz`, `residkor`, `residkor_zusammenfassung`, `dispersion`, `wald_kalibrierung`.
- **Objekte** (`data_processed/modellauswahl/archiv/rang2ref/`, 0,7 MB):
  - `setup.rds`: Wahrheit je Welle und beobachtete Kennzahlen.
  - `sim/sim_<Welle>.rds`: je Replikation Kennzahlen, Kreistyp-Koeffizienten und Loglikelihood beider Starts.
  - Die Objekte enthalten keine Fallzahlen.

**Paketversionen:** R 4.5.1 (aarch64-apple-darwin20) · glmmTMB 1.1.15.2 (Hinweis beim Laden: „unter R 4.5.2 erstellt“) · TMB 1.9.25 · data.table 1.17.8 · ggplot2 4.0.1 · ragg 1.5.2 · parallel (Basis-R, `mclapply`).

### KI-Unterstützung (Dokumentation nach den LMU-Hinweisen)

- **Werkzeug:** Claude (Anthropic), Modell Claude Opus 5.5, in der Claude-Code-Desktop-App, am 01.12.2026.
- **Umfang der Unterstützung:**
  - Lesen der vorhandenen Skripte und Berichte.
  - Vorschlag des Designs.
  - Programmierung der Skripte `30_rang2_ref_01` und `02` und Ausführen der Rechnungen.
  - Entwurf der Abbildung und dieses Berichts einschließlich der Interpretation.
- **Datenverarbeitung:** Alle Rechnungen liefen **lokal** in R. Die Rohdatendateien wurden nicht an den KI-Dienst übertragen. Der KI-Assistent hat nur aggregierte Ausgaben der lokalen Rechnungen gelesen (Kennzahlen, Teststatistiken).
- **Verantwortung:** Die fachliche Bewertung und die Modellentscheidung liegen bei der Projektgruppe.
