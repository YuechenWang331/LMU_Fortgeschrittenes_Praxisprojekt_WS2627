# Rückfragen · Modellteil A1

Kurzantworten mit Zahlen. Foliennummern beziehen sich auf den Modellteil (1–12, dazu ein Anhang A); im Gruppen-Deck `results/Zwischenpräsentation/Zwischenpräsentation_final_neu.html` sind das die Folien 10–21 (Foliennummer hier + 9), der Anhang ist Folie 22 und wird nur bei Nachfrage gezeigt. Quelle sind, wenn nicht anders angegeben, `reports/modellauswahl/Modellauswahl_Gesamtbericht.md` und `results/modellauswahl/tables/`.

## Zu den Schritten

**Notation.** i = Kreis (400), a = Altersgruppe (7), k = Kreistyp mit k₀ = Großstadt (Referenz), k₁ = städtisch, k₂ = ländlich mit Verdichtung, k₃ = dünn besiedelt. In den Tabellen und Skripten heißen die Typen T1–T4 (T1 = k₀, T4 = k₃); die Dateien wurden nicht umbenannt.

**Warum Offset und nicht die Inzidenz als Zielgröße?**
Die Zielgröße bleibt eine Zählung, damit die Verteilung (NB2) stimmt. Der Offset log(Bevölkerung) mit Koeffizient 1 rechnet sie in eine Rate um. Ein Koeffizient ungleich 1 hieße, die Inzidenz hinge von der Kreisgröße ab.

**Warum NB2 und nicht Poisson?**
Poisson hat in allen 56 Einzelmodellen eine Pearson-Dispersion über 2 (Median 28,04), NB2 im Median 1,10. Die Kreistyp-Standardfehler sind mit NB2 im Median 4,9-mal größer als mit Poisson (`poisson_nb2_m1_*.csv`); mit Poisson wäre die Unsicherheit viel zu klein.

**Wie groß ist der Stadt–Land-Effekt?**
Meist IRR 0,6–1,3, also moderat. 56 von 168 Koeffizienten sind unkorrigiert signifikant. Die Richtung ist Land ÷ Großstadt, in der Einführung ist es der Kehrwert.

**Warum Kreistyp in vier Stufen und nicht die Bevölkerungsdichte als stetige Variable?** Der BBSR-Kreistyp ist eine etablierte Einteilung, die Ergebnisse sind direkt als Vergleich zur Großstadt lesbar, und die Einführung nutzt dieselbe Einteilung. Eine stetige Dichte müsste eine Form des Zusammenhangs annehmen (linear oder Spline) und wäre schwerer zu erklären. Mit 18 Freiheitsgraden im Haupttest ist der Kreistyp so schon flexibel genug.

**Warum die Großstadt als Referenz?** Die IRR sind dann als „Land ÷ Großstadt“ zu lesen, passend zur Fragestellung Stadt gegen Land. Eine andere Referenz ändert nur, womit verglichen wird; der Haupttest (gleicher Kreistyp-Effekt in allen Altersgruppen) bleibt derselbe.

**Wie liest man z. B. IRR 1,31 (80+, W3)?** In derselben Altersgruppe, im selben Bundesland und bei gleichen Strukturmerkmalen ist die gemeldete Inzidenz der über 80-Jährigen in dünn besiedelten Kreisen rund 31 % höher als in Großstädten. Das ist ein Zusammenhang zwischen Kreisen, keine Aussage über einzelne Personen.

**Warum diese sieben Altersgruppen?** Wir nutzen die Altersgruppen der RKI-Meldedaten, zusammengefasst zu sieben Gruppen, damit jede Zelle (Kreis × Altersgruppe) genug Fälle hat.

**Warum Bundesland und Strukturmerkmale, und warum je Altersgruppe eigene Koeffizienten?**
Bundesland: Der Osten hat mehr dünn besiedelte Kreise (48 % gegen 20 %), Ost–West stecke sonst im Kreistyp-Effekt. Begründung ausführlich in `reports/modellauswahl/Kovariaten_Stellungnahme.md`.
Das Altersprofil wechselt von Welle zu Welle stark; ein gemeinsamer Koeffizient wäre eine starke Annahme. Folge sind 154 feste Koeffizienten je Welle bei 2.800 Beobachtungen.

**Was ist mit den Stadtstaaten, wenn Bundesland im Modell ist?**
Berlin und Hamburg (je ein Kreis), Bremen (Bremen und Bremerhaven) sind nur Großstadt (k₀), das Saarland hat nur städtische Kreise (6 × k₁). In diesen vier Ländern gibt es keinen Vergleich zwischen Kreistypen; ihr Bundesland-Koeffizient nimmt sie ganz auf. Der Kreistyp-Effekt kommt also aus den übrigen 12 Ländern mit 390 Kreisen. Das ist gewollt: Wir vergleichen nur Kreise im selben Land (`struct_kreis_const.rds`, `kreistyp_code`).

**Was bedeuten die Pfeile im Schema auf Folie 6 und 7?**
Die Schemata sind Annahmen, keine Ergebnisse. Bundesland → Kreistyp heißt: Die Länder unterscheiden sich in der Siedlungsstruktur (Ost 48 % dünn besiedelte Kreise, West 20 %); der Kreistyp ist eine BBSR-Einteilung, die das Bundesland nicht „verursacht“, aber die Verteilung hängt am Bundesland. Bundesland → Inzidenz: Maßnahmen und Testregeln der Länder. Auf Folie 7 ist Kreistyp → Strukturmerkmale die Mediator-Annahme (Querschnitt, keine zeitliche Ordnung). Unbeobachtete Größen (Testverhalten, Impfquote, Einkommen, Grenznähe) fehlen im Schema und sind eine Einschränkung.

**Sind SGB-II-Quote, Anteil 65+ und Tourismus nicht Mediatoren? Dann dürften sie nicht ins Modell.** (Folie 7)
Möglich, und das ist eine Annahme: Kreistyp und Merkmale liegen nur als Querschnitt vor, es gibt keine zeitliche Ordnung. Wenn die Merkmale überwiegend Folgen des Kreistyps sind, nimmt ihre Adjustierung dem Kreistyp einen Teil seines Effekts (Überadjustierung); dann wäre „nur Bundesland“ die Hauptspezifikation und A1 die Sensitivität. Die SGB-II-Quote lässt sich auch als Störgröße sehen (soziale Lage beeinflusst Wohnort und Kontakte zugleich), dann gehört sie ins Hauptmodell. Deshalb zeigt Folie 7 beides, die Veränderung der Zahlen und das Mediator-Schema, der Anhang (Folie 22 im Deck) zeigt das Modell ohne die Merkmale, und Folie 13 stellt die Frage. Beispiel W6, 0–5 Jahre, k₃: 0,84 nur mit Bundesland, 0,69 mit allen drei; die SGB-II-Quote trägt am meisten bei (11,4 von 15,1 Prozentpunkten), das gilt nur für diese Zelle. Ausführlich: `reports/modellauswahl/Kovariaten_DAG.md`, `Kovariaten_Stellungnahme.md`.

**Warum ein zufälliger Intercept?**
Ohne ihn wären die sieben Altersgruppen eines Kreises unabhängig angenommen. Der Haupttest vergleicht Koeffizienten aus denselben Kreisen; ohne den gemeinsamen Kreis-Effekt wäre der Test nicht korrekt. Ein einfacher Intercept `(1 | ags)` ist Kursstoff (Lineare Modelle, GLMM).

**Was ist der Unterschied zwischen NB2 (②) und γᵢ (⑦)?**
NB2 gibt jeder Altersgruppe in jedem Kreis (Kreis × Altersgruppe) einen eigenen, unabhängigen Gamma-Faktor. γᵢ ist ein Faktor je Kreis, den alle sieben Altersgruppen des Kreises teilen; er erzeugt die Korrelation innerhalb des Kreises. NB2 allein würde diese Korrelation nicht abbilden.

**In welche Richtung wäre der Test ohne γᵢ falsch?**
Erwartung nach der Logik der Split-Plot-Anlage (nicht nachgerechnet): Der Kreistyp ist ein Merkmal des Kreises, die Altersgruppe variiert innerhalb des Kreises. Der Haupttest vergleicht Altersgruppen innerhalb desselben Kreises, dabei fällt γᵢ heraus. Ohne γᵢ stünde die Streuung zwischen Kreisen als unabhängiges Rauschen in jeder Altersgruppe jedes Kreises; der Haupttest wäre dann eher zu konservativ. Die einzelnen IRR (Kreistyp k gegen k₀) sind dagegen Vergleiche zwischen Kreisen; ohne γᵢ wären ihre Intervalle eher zu schmal, die Sterne zu optimistisch.

**Was ist die SGB-II-Quote?**
Bürgergeld-Empfänger (SGB II, bis 2022 Hartz IV bzw. ALG II) je 1.000 Einwohner des Kreises. Quelle GENESIS 22811 „Sozialberichterstattung“, Merkmal „Gesamtregelleistung (Bürgergeld) n. d. SGB II“, Stichtag 31.12.; Mittel 2020–2023, z-standardisiert (Skript `04_clean_structural.R`, Variable `sgb2_je1000`). Sie dient als Indikator für die soziale Lage des Kreises. Anteil 65+ ist der Anteil der Einwohner ab 65 Jahren.

**Ist θ je Altersgruppe nötig?**
LR-Test (6 Freiheitsgrade): 621–1.614 je Welle. In W4–W6 ist θ bei 40–59 Jahren bei 10⁴ festgehalten, dort ist die χ²-Näherung nur grob. Die Kreistyp-Koeffizienten ändern sich dadurch um höchstens 0,001.

**Wie haben Sie das Modell geprüft?** Für jede Welle mit glmmTMB (Skript `Scripts/Modellvergleich/diagnose_models.R`): Pearson-Dispersion je Altersgruppe (mit eigenem θ etwa 1), Moran's I der Residuen mit 999 Permutationen (0,05–0,21, siehe Frage 3) und QQ-Plots der Residuen (`results/Modellvergleich/residual_plots.pdf`).

## Zum Test

**Gibt es überhaupt einen Stadt–Land-Unterschied?** Deskriptiv ja: altersstandardisiert melden Großstädte rund 12 % weniger (Einführung). Im Modell sind viele einzelne IRR signifikant (Sterne in der Tabelle). Einen Gesamttest auf „alle β₁ₐ,ₖ = 0“ haben wir nicht gemacht. Der Haupttest fragt einen Schritt weiter: ob dieser Unterschied vom Alter abhängt. Das ist der Teil der Fragestellung, um den es uns geht.

**Was testet der Haupttest genau?**
Nicht, ob der Kreistyp wirkt, sondern ob sein Effekt in allen Altersgruppen gleich ist. H₀: β₁ₐ,ₖ = β₁,ₖ für alle a; LR-Test, 18 Freiheitsgrade (3 Typen × 6 Differenzen zur Referenzgruppe), Holm über 8 Wellen. Der Wald-Test führt zu denselben Entscheidungen. Der Test umfasst k₁–k₃; die Tabelle auf Folie 11 zeigt nur k₃.

**Warum Holm?**
Acht Wellen, acht Tests. Holm hält die Fehlerrate für die Familie ein und ist nie schlechter als Bonferroni. W8: Holm 0,025, Bonferroni 0,066; deshalb steht W8 auf Folie 11 als „knapp“.

**Im Gesamtbericht steht „deutlich in W3–W6, Hinweis in W2 und W8“. Warum auf den Folien „signifikant in W2–W6 und W8“?**
Der Gesamtbericht nennt „deutlich“, wenn Holm-p < 0,003. W2 liegt mit 0,004 knapp darüber, W5 mit 0,002 knapp darunter; eine zweite Grenze neben 5 % wirkt willkürlich. Die Folien nutzen deshalb nur die 5-%-Grenze und markieren W8 als knapp, weil es mit Bonferroni nicht mehr signifikant wäre. Holm-p (LR): W1 0,62 · W2 0,004 · W3 < 0,001 · W4 < 0,001 · W5 0,002 · W6 < 0,001 · W7 0,097 · W8 0,025.

**Welche Effekte sind robust gegenüber den Strukturmerkmalen?**
Zellen (k₃ ÷ k₀) mit Stern in A1 und ohne Strukturmerkmale, in derselben Richtung: 0–5 Jahre in W1, W6, W8 (Großstadt höher); 18–39 in W1 (Großstadt höher); 80+ in W3 (Land, 1,31 bzw. 1,30); W4 18–39 und 70–79 (Land); W5 alle Gruppen ab 6 Jahren (Land, 1,05–1,15). Nicht robust ist z. B. 80+ in W2 (1,30 in A1, 1,06 ohne). Auf Folie 11 stehen nur die ersten, dritten und letzten Punkte.

**Die Sterne in der Tabelle?**
Unkorrigiertes 95-%-Intervall je Koeffizient. Nur der Haupttest je Welle ist für mehrfaches Testen korrigiert.

## Zu den offenen Fragen (Folie 12)

**Kovariaten (Frage 1; Zahlen im Anhang A, Folie 22 im Deck).** A1 ohne SGB-II-Quote, Anteil 65+ und Tourismus, nur Bundesland (Skript `32_a1_ohne_strukturmerkmale.R`, Tabellen `a1_ohne_strukturmerkmale_*.csv`). Haupttest (Holm-p): W2–W8 unter 0,001, W1 0,31; mit A1: W2–W6 und W8 signifikant (W2 0,004, W8 0,025), W7 0,097. Die 168 Kreistyp-Koeffizienten korrelieren mit A1 nur mit r = 0,58; signifikant 63 statt 56. W5, 0–5 Jahre, T4 ÷ Großstadt: 0,99 statt 0,90. (Die Zahlen r = 0,49 und 60 gegen 54 im Gesamtbericht stammen aus einem einfacheren Modell je Welle × Altersgruppe.) Ein DAG-Entwurf liegt in `reports/modellauswahl/Kovariaten_DAG.md`; er legt „nur Bundesland“ als Hauptspezifikation nahe. Entscheidung in der Gruppe offen.

**Welche der drei Merkmale verändert am meisten?** Für W6, 0–5 Jahre, k₃ ÷ k₀ (Skript 33, `a1_kovariaten_zerlegung_w6*.csv`, Gesamtbericht Abschnitt 6): nur Bundesland 0,839, alle drei 0,688. Einzeln hinzugefügt: SGB-II 0,745, Anteil 65+ 0,818, Tourismus 0,849. Als letztes hinzugefügt (die anderen zwei schon im Modell): SGB-II 0,825 → 0,688, Anteil 65+ 0,749 → 0,688, Tourismus 0,695 → 0,688. Mittel über alle sechs Reihenfolgen: Die 15,1 Prozentpunkte Abstand zu Gunsten der Großstadt verteilen sich auf SGB-II 11,4, Anteil 65+ 4,0 und Tourismus −0,3. Gilt nur für diese Welle und Altersgruppe.

**Wellen (Frage 2).** Getrennte Modelle für jede Welle zeigen den zeitlichen Verlauf: Jede Welle hat ihre eigenen IRR, und wir vergleichen sie (z. B. Haupttest signifikant in 6 von 8 Wellen). Ein gemeinsames Modell ohne Welle-Interaktion würde den Verlauf verwischen; ein gemeinsames Modell mit Welle × Kreistyp × Alter („Option D“) gäbe ähnliche Schätzer und zusätzlich einen Test, ob sich die Effekte zwischen den Wellen unterscheiden. Option D ist nicht Teil von A1; Unterschiede zwischen den Wellen sind also beschreibend, nicht getestet.

**Raum (Frage 3).** Moran's I der Kreis-Residuen 0,05–0,21, signifikant in W2–W8 (W1: p = 0,06). A1 hat keinen Raumeffekt. Die Variante mit räumlichem Effekt (MRF) gibt ähnliche Kreistyp-Effekte (r = 0,97). Standardfehler können etwas zu klein sein.

**Ein Intercept für alle Altersgruppen (nicht auf der Folie).** Benachbarte Altersgruppen hängen vermutlich stärker zusammen, der Test kann etwas zu liberal sein. Deshalb W8 (Holm 0,025, Bonferroni 0,066) vorsichtig berichten.

## Zu den Daten

- Offset-Bevölkerung: RKI-Nenner; mit GENESIS ändern sich die log-IRR im Mittel um 0,002 (max. 0,016).
- 33.042 Fälle ohne Altersangabe (0,085 %) sind proportional verteilt; log-IRR ändern sich um höchstens 0,009.
- Wellengrenzen nach RKI (Epidemiologisches Bulletin 38/2022), 132 von 209 Wochen, 98 % der Fälle.
- Gemeldete Inzidenz ist nicht die Infektionshäufigkeit; Testverhalten ist nicht gemessen. Ökologische Daten: nur Zusammenhänge zwischen Kreisen, keine Ursachen.

**Warum 383 Kreise auf Folie 4 (Einführung), aber 400 im Modell?** Folie 4 rechnet mit den Altersnennern aus der Aufbereitung der Einführung (`Scripts/Altsgruppen_ZeitlicheEntwicklung/05_andre_age_time_eda.R`). Dort fehlen für 17 Kreise in einzelnen Jahren Nenner einzelner Altersgruppen, deshalb das balancierte Sample. Das Modell nutzt die RKI-Bevölkerung, die für alle 400 Kreise vollständig ist. Mit allen 400 Kreisen hätte die Kurve auf Folie 4 Lücken (6–17 Jahre ganz 2020 und 2023, 70–79 in 2020, 0–5 und 18–39 in 2023). Wo beide Werte vorliegen, weichen die Wocheninzidenzen in einzelnen Wochen um höchstens 4 % (80+) ab, sonst unter 2,5 %; die Spitzenwerte um weniger als 0,2 % (`national_all400_7.rds` gegen `national_balanced_7.rds`, geprüft am 2026-12-02).

**Folie 9 nennt schrittweise Aufnahme und AIC/BIC. Wurden die drei Strukturmerkmale so ausgewählt?** Nein. Vorläufig wurde aus stark korrelierten Merkmalen je ein Vertreter genommen: SGB-II statt Arbeitslosenquote (ρ = 0,94), Anteil 65+ statt Anteil 18–39 (ρ = −0,83), dazu Tourismus mit geringer Korrelation zu den anderen. Das entspricht Schritt 3 auf Folie 9 (Korrelationen, VIF). Eine AIC-Selektion gab es für A1 nicht: Wir wollen den Kreistyp-Effekt deuten, nicht die Vorhersage verbessern. Welche Merkmale hineingehören, soll inhaltlich entschieden werden (DAG-Entwurf, `reports/modellauswahl/Kovariaten_DAG.md`); genau das ist unsere offene Frage. Quelle: Langfassung des Gesamtberichts, Abschnitt „Kovariatenwahl (vorläufig)“.

## Zahlen auf den Folien

| Folie | Zahl | Quelle |
|---|---|---|
| 2 | München 18.046 / 92.822, Eichsfeld 1.481 / 5.591 (W5, 0–5) | fest im Skript; am 2026-12-02 geprüft gegen `data_processed/modellauswahl/covid_wave_kreis.rds` (München 18.045,7 Fälle, Inzidenz 19.441; Eichsfeld 1.481,0 Fälle, 26.492) |
| 3 | Dispersion 28,04 → 1,10; Standardfehler 4,9× | `poisson_nb2_m1_dispersion_summary.csv`, `poisson_nb2_m1_kreistyp_se.csv` |
| 4 | Fälle je 100.000 in W5, Großstädte (kumulativ, roh); 6–17 gegen 0–5 etwa 2,0× | `urban_kreistyp_wave_age.csv` |
| 5 | W5, k₃ ÷ k₀, nur Kreistyp: 1,05 bis 1,18 | `a1_aufbau_nur_kreistyp_kt_coef.csv` (Skript 34) |
| 6 | 0–5: 1,12 → 0,99; 18–39: 1,18 → 1,14; 48 % gegen 20 % dünn besiedelt; Schema Bundesland als Confounder (Annahme, `Kovariaten_DAG.md`) | `a1_aufbau_nur_kreistyp_kt_coef.csv`, `a1_ohne_strukturmerkmale_kt_coef.csv` |
| 7 | 0–5: 0,99 → 0,90; 80+: 1,09 → 1,15; Beispiel W6, 0–5 Jahre: 0,84 → 0,69 (SGB-II allein 0,74, 65+ 0,82, Tourismus 0,85) | `a1_ohne_strukturmerkmale_kt_coef.csv`, `main_kt_coef.csv`, `a1_kovariaten_zerlegung_w6.csv` (Skript 33) |
| 8 | σ je Welle 0,08–0,42 | `main_dispersion.csv` (`sd_kreis`) |
| 9 | Relative Streuung bei μ = 1.000: √(1/μ + 1/θₐ); θₐ aus W5 | `main_dispersion.csv` |
| 11 | Heatmap, Holm-p; „knapp“ = Holm < 0,05, Bonferroni (8 × p_LR) ≥ 0,05; Satz zu robusten Effekten | `main_kt_coef.csv`, `main_tests.csv`; robust: zusätzlich `a1_ohne_strukturmerkmale_kt_coef.csv` |
| 12 | 12 % weniger (altersstandardisiert, Verhältnis 0,884); 6 von 8 Wellen; IRR 0,6–1,3; r = 0,58; Moran's I 0,05–0,21 | 12 %: Einführung, Folie 7 im Gruppen-Deck; sonst `main_tests.csv` (Spalte `I_resid`), `main_kt_coef.csv`, `a1_ohne_strukturmerkmale_vergleich.csv`; alles außer den 12 % rechnet das Skript aus den Tabellen |
| A (Anhang) | Heatmap ohne Strukturmerkmale, Holm-p, r = 0,58, 63 gegen 56 | `a1_ohne_strukturmerkmale_*.csv` (Skript 32) |

Im Gruppen-Deck stehen die Modellfolien in `results/Zwischenpräsentation/Modell_A1/modell_a1.qmd`, eingebunden per include in `Zwischenpräsentation_final_neu.qmd` (Stil in `Modell_A1/modell_a1.css`). Dort können alle direkt ändern; danach im Ordner `results/Zwischenpräsentation` `quarto render Zwischenpräsentation_final_neu.qmd` ausführen. Die Zahlen dort sind fest eingetragen (Stand 2026-12-02) und ändern sich nicht mehr automatisch mit den Tabellen. `python3 reports/modellauswahl/ppt/build_folien.py` erzeugt nur noch das eigenständige `A1_Modellfolien.html` aus den Tabellen; Textänderungen im Gruppen-Deck kommen dort nicht an. Die Zahlen des Beispiels auf Folie 2 sind fest im Skript eingetragen, alle anderen kommen aus den Tabellen. Der Satz zu robusten Effekten auf Folie 11 ist von Hand formuliert; `assert`-Zeilen im Skript prüfen ihn bei jedem Neubau und brechen ab, wenn er nicht mehr stimmt. Die Schrittfolge der Folien 5–7 (nur Kreistyp, + Bundesland, + Strukturmerkmale = A1) ist eine Beschreibung der Veränderung, keine Aussage, welche Variante richtig ist.
