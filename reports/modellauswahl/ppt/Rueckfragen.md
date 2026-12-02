# Rückfragen · Modellteil A1

Kurzantworten mit Zahlen. Quelle sind, wenn nicht anders angegeben, `reports/modellauswahl/Modellauswahl_Gesamtbericht.md` und `results/modellauswahl/tables/`.

## Zu den Schritten

**Notation.** i = Kreis (400), a = Altersgruppe (7), k = Kreistyp mit k₀ = Großstadt (Referenz), k₁ = städtisch, k₂ = ländlich mit Verdichtung, k₃ = dünn besiedelt. In den Tabellen und Skripten heißen die Typen T1–T4 (T1 = k₀, T4 = k₃); die Dateien wurden nicht umbenannt.

**Warum Offset und nicht die Inzidenz als Zielgröße?**
Die Zielgröße bleibt eine Zählung, damit die Verteilung (NB2) stimmt. Der Offset log(Bevölkerung) mit Koeffizient 1 rechnet sie in eine Rate um. Ein Koeffizient ungleich 1 hieße, die Inzidenz hinge von der Kreisgröße ab.

**Warum NB2 und nicht Poisson?**
Poisson hat in allen 56 Einzelmodellen eine Pearson-Dispersion über 2 (Median 28,04), NB2 im Median 1,10. Die Kreistyp-Standardfehler sind mit NB2 im Median 4,9-mal größer als mit Poisson (`poisson_nb2_m1_*.csv`); mit Poisson wäre die Unsicherheit viel zu klein.

**Wie groß ist der Stadt–Land-Effekt?**
Meist IRR 0,6–1,3, also moderat. 56 von 168 Koeffizienten sind unkorrigiert signifikant. Die Richtung ist Land ÷ Großstadt, in der Einführung ist es der Kehrwert.

**Warum Bundesland und Strukturmerkmale, und warum je Altersgruppe eigene Koeffizienten?**
Bundesland: Der Osten hat mehr dünn besiedelte Kreise (48 % gegen 20 %), Ost–West stecke sonst im Kreistyp-Effekt. Begründung ausführlich in `reports/modellauswahl/Kovariaten_Stellungnahme.md`.
Das Altersprofil wechselt von Welle zu Welle stark; ein gemeinsamer Koeffizient wäre eine starke Annahme. Folge sind 154 feste Koeffizienten je Welle bei 2.800 Beobachtungen.

**Warum ein zufälliger Intercept?**
Ohne ihn wären die sieben Zeilen eines Kreises unabhängig angenommen. Der Haupttest vergleicht Koeffizienten aus denselben Kreisen; ohne den gemeinsamen Kreis-Effekt wäre der Test nicht korrekt. Ein einfacher Intercept `(1 | ags)` ist Kursstoff (Lineare Modelle, GLMM).

**Was ist die SGB-II-Quote?**
Bürgergeld-Empfänger (SGB II, bis 2022 Hartz IV bzw. ALG II) je 1.000 Einwohner des Kreises. Quelle GENESIS 22811 „Sozialberichterstattung“, Merkmal „Gesamtregelleistung (Bürgergeld) n. d. SGB II“, Stichtag 31.12.; Mittel 2020–2023, z-standardisiert (Skript `04_clean_structural.R`, Variable `sgb2_je1000`). Sie dient als Indikator für die soziale Lage des Kreises. Anteil 65+ ist der Anteil der Einwohner ab 65 Jahren.

**Ist θ je Altersgruppe nötig?**
LR-Test (6 Freiheitsgrade): 621–1.614 je Welle. In W4–W6 ist θ bei 40–59 Jahren bei 10⁴ festgehalten, dort ist die χ²-Näherung nur grob. Die Kreistyp-Koeffizienten ändern sich dadurch um höchstens 0,001.

## Zum Test

**Was testet der Haupttest genau?**
Nicht, ob der Kreistyp wirkt, sondern ob sein Effekt in allen Altersgruppen gleich ist. H₀: β₁ₐ,ₖ = β₁,ₖ für alle a; LR-Test, 18 Freiheitsgrade (3 Typen × 6 Differenzen zur Referenzgruppe), Holm über 8 Wellen. Der Wald-Test führt zu denselben Entscheidungen.

**Warum Holm?**
Acht Wellen, acht Tests. Holm hält die Fehlerrate für die Familie ein und ist nie schlechter als Bonferroni. W8: Holm 0,025, Bonferroni 0,066.

**Die Sterne in der Tabelle?**
Unkorrigiertes 95-%-Intervall je Koeffizient. Nur der Haupttest je Welle ist für mehrfaches Testen korrigiert.

## Zu den offenen Punkten (auf Folie 12 nur der Punkt Kovariaten)

**Kovariaten (Folie 12).** A1 ohne SGB-II-Quote, Anteil 65+ und Tourismus, nur Bundesland (Skript `32_a1_ohne_strukturmerkmale.R`, Tabellen `a1_ohne_strukturmerkmale_*.csv`). Haupttest (Holm-p): W2–W8 unter 0,001, W1 0,31; mit A1: W3–W6 deutlich, W2 0,004, W8 0,025, W7 0,097. Die 168 Kreistyp-Koeffizienten korrelieren mit A1 nur mit r = 0,58; signifikant 63 statt 56. W5, 0–5 Jahre, T4 ÷ Großstadt: 0,99 statt 0,90. (Die Zahlen r = 0,49 und 60 gegen 54 im Gesamtbericht stammen aus einem einfacheren Modell je Welle × Altersgruppe.) Ein DAG-Entwurf liegt in `reports/modellauswahl/Kovariaten_DAG.md`; er legt „nur Bundesland“ als Hauptspezifikation nahe. Entscheidung in der Gruppe offen.

**Welche der drei Merkmale verändert am meisten?** Für W6, 0–5 Jahre, k₃ ÷ k₀ (Skript 33, `a1_kovariaten_zerlegung_w6*.csv`, Gesamtbericht Abschnitt 6): nur Bundesland 0,839, alle drei 0,688. Einzeln hinzugefügt: SGB-II 0,745, Anteil 65+ 0,818, Tourismus 0,849. Als letztes hinzugefügt (die anderen zwei schon im Modell): SGB-II 0,825 → 0,688, Anteil 65+ 0,749 → 0,688, Tourismus 0,695 → 0,688. Mittel über alle sechs Reihenfolgen: Die 15,1 Prozentpunkte Abstand zu Gunsten der Großstadt verteilen sich auf SGB-II 11,4, Anteil 65+ 4,0 und Tourismus −0,3. Gilt nur für diese Welle und Altersgruppe.

**Raum (Frage 2).** Moran's I der Kreis-Residuen 0,05–0,21, signifikant in W2–W8. A1 hat keinen Raumeffekt. Die Variante mit räumlichem Effekt (MRF) gibt ähnliche Kreistyp-Effekte (r = 0,97). Standardfehler können etwas zu klein sein.

**Ein Intercept für alle Altersgruppen (Frage 3).** Benachbarte Altersgruppen hängen vermutlich stärker zusammen, der Test kann etwas zu liberal sein. Deshalb W2 und W8 vorsichtig berichten.

**Wellen (Frage 4).** Acht getrennte Modelle; Unterschiede zwischen Wellen werden beschrieben, nicht getestet. Ein gemeinsames Modell über die Wellen („Option D“) ist nicht Teil von A1.

## Zu den Daten

- Offset-Bevölkerung: RKI-Nenner; mit GENESIS ändern sich die log-IRR im Mittel um 0,002 (max. 0,016).
- 33.042 Fälle ohne Altersangabe (0,085 %) sind proportional verteilt; log-IRR ändern sich um höchstens 0,009.
- Wellengrenzen nach RKI (Epidemiologisches Bulletin 38/2022), 132 von 209 Wochen, 98 % der Fälle.
- Gemeldete Inzidenz ist nicht die Infektionshäufigkeit; Testverhalten ist nicht gemessen. Ökologische Daten: nur Zusammenhänge zwischen Kreisen, keine Ursachen.

## Zahlen auf den Folien

| Folie | Zahl | Quelle |
|---|---|---|
| 2 | München 18.046 / 92.822, Eichsfeld 1.481 / 5.591 (W5, 0–5) | aus der bisherigen Modellfolie übernommen, nicht neu geprüft |
| 3 | Dispersion 28,04 → 1,10; Standardfehler 4,9× | `poisson_nb2_m1_dispersion_summary.csv`, `poisson_nb2_m1_kreistyp_se.csv` |
| 4 | Fälle je 100.000 in W5, Großstädte (kumulativ, roh); 6–17 gegen 0–5 etwa 2,0× | `urban_kreistyp_wave_age.csv` |
| 5 | W5, k₃ ÷ k₀, nur Kreistyp: 1,05 bis 1,18 | `a1_aufbau_nur_kreistyp_kt_coef.csv` (Skript 34) |
| 6 | 0–5: 1,12 → 0,99; 18–39: 1,18 → 1,14; 48 % gegen 20 % dünn besiedelt | `a1_aufbau_nur_kreistyp_kt_coef.csv`, `a1_ohne_strukturmerkmale_kt_coef.csv` |
| 7 | 0–5: 0,99 → 0,90; 80+: 1,09 → 1,15 | `a1_ohne_strukturmerkmale_kt_coef.csv`, `main_kt_coef.csv` |
| 8 | σ je Welle 0,08–0,42 | `main_dispersion.csv` (`sd_kreis`) |
| 9 | Relative Streuung bei μ = 1.000: √(1/μ + 1/θₐ); θₐ aus W5 | `main_dispersion.csv` |
| 11 | Heatmap, Holm-p | `main_kt_coef.csv`, `main_tests.csv` |
| 12 | Heatmap ohne Strukturmerkmale, Holm-p, r = 0,58, 63 gegen 56 | `a1_ohne_strukturmerkmale_*.csv` (Skript 32) |

Nach Änderungen an den Tabellen: `python3 reports/modellauswahl/ppt/build_folien.py` erzeugt die Folien neu. Die Zahlen des Beispiels auf Folie 2 sind fest im Skript eingetragen, alle anderen kommen aus den Tabellen. Die Schrittfolge der Folien 5–7 (nur Kreistyp, + Bundesland, + Strukturmerkmale = A1) ist eine Beschreibung der Veränderung, keine Aussage, welche Variante richtig ist.
