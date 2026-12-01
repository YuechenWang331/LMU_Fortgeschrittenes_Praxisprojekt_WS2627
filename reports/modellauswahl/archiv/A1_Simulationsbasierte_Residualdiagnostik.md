# A1: Simulationsbasierte Residualdiagnostik (Task 01)

> **Archiv (01.12.2026):** Diese Analyse liegt über dem Kursniveau und gehört nicht mehr zum Hauptteil. „A1“ bezeichnet hier das frühere Hauptmodell mit Kreis-Faktor (Ladung je Altersgruppe), heute **A1_Faktor**. Das aktuelle A1 hat einen zufälligen Achsenabschnitt je Kreis ([Gesamtbericht](../Modellauswahl_Gesamtbericht.md)). Pfade in diesem Dokument zeigen auf die Archivordner.

**Stand 30.11.2026** · Teilprojekt „Modellauswahl“ · **Fassung mit eingearbeiteten Rückmeldungen aus der unabhängigen Prüfung.** A1 bleibt ein Modellvorschlag. Die Projektgruppe trifft die Modellentscheidung. Alle alters- und wellenspezifischen Tests in diesem Dokument sind **explorativ**.

> Bezug: [`Modellauswahl_Gesamtbericht.md`](Modellauswahl_Gesamtbericht_ausfuehrlich_2026-12-01.md), Abschnitte 9 (A1), 11.1 (Modellgüte), 14 (Annahmen), 15 (offene Fragen, Punkt 2). Der Gesamtbericht wurde in diesem Task **nicht** geändert.

## Kurzfassung

| Frage | Ergebnis | Abschnitt |
|---|---|---|
| Ausgangszustand reproduziert? | ja, exakt (Abweichungen ≤ 4·10⁻¹⁵); Pearson-Dispersion = Mittel der **bedingten** Pearson-Residuen², Nenner 400 ohne Freiheitsgrade | 2 |
| Ist die niedrige Dispersion von 40–59 unter A1 plausibel? | **ja**: in allen 8 Wellen im 95-%-Bereich eines parametrischen Bootstraps mit Neuanpassung (500 je Welle, p↓ 0,19–0,78) | 5.1 |
| Warum ist sie niedrig? | 40–59 liefert 47–68 % der Information über den Kreis-Faktor (wegen des großen θ, nicht wegen der Fallzahl); ihre bedingten Residuen werden dadurch strukturell kleiner. Marginal ist 40–59 nicht unterdispers | 5.3, 5.4, 8 |
| Hinweise auf Fehlspezifikation? | Die Residualkorrelation innerhalb eines Kreises liegt für benachbarte Altersgruppen höher als unter A1. Für 0–5 und 6–17 in W2 beträgt sie 0,71 bei einem 95-%-Referenzintervall von −0,12 bis 0,09. Das Muster ist mit der Hypothese eines zweiten Kreis-Faktors vereinbar. Zudem liegt die Dispersion der übrigen Gruppen in 30 von 48 Zellen über der A1-Referenz und W1 ist marginal überdispers. | 5.2, 5.3, 5.4 |
| Numerik | alle 4.000 Neuanpassungen konvergiert, Hessematrix positiv definit; Randregel in der Referenz enthalten; Pilot- und Hauptlauf identisch | 6 |
| DHARMa | nicht installiert; Algorithmus offen nachgebaut. `glmmTMB`-bedingte Simulation (`set_simcodes("fix")`) für die Rang-1-Struktur nicht verlässlich → eigene Simulation | 3 |

Die niedrige bedingte Pearson-Dispersion bei 40–59 ist unter A1 erwartbar. Die beobachteten Residualkorrelationen geben Anlass, Rang 2 anhand einer eigenen Simulationsreferenz zu prüfen. Offen bleibt, ob und in welchem Ausmaß die Abweichungen die Standardfehler und den Wald-Test Kreistyp × Alter beeinflussen.

---

## 1. Motivation und Fragestellung

Im Modellvorschlag A1 liegt die Pearson-Dispersion der Altersgruppe 40–59 in allen acht Wellen deutlich unter 1 (0,31–0,56; [`main_dispersion.csv`](../../../results/modellauswahl/archiv/tables/a1faktor_dispersion.csv)), in allen anderen Altersgruppen bei 0,85–1,08. Die bisherige Erklärung im Gesamtbericht (11.1) lautet: Der gemeinsame Kreis-Faktor u_k wird vor allem aus den großen Fallzahlen der 40- bis 59-Jährigen geschätzt; deshalb sind deren Residuen *gegeben u_k* klein. Diese Erklärung war bisher nicht geprüft.

**Zentrale Frage:** Ist die beobachtete niedrige Pearson-Dispersion unter dem angepassten A1 plausibel, oder gibt es Hinweise auf eine verbleibende Fehlspezifikation?

Dazu wurde (1) der Ausgangszustand exakt reproduziert, (2) eine simulationsbasierte Residualdiagnostik nach dem DHARMa-Prinzip gerechnet (bedingt und unbedingt), (3) ein parametrischer Bootstrap **mit Neuanpassung** von A1 gerechnet, der die Referenzverteilung der Pearson-Dispersion unter A1 liefert, und (4) der Einfluss der Altersgruppen auf den Kreis-Faktor untersucht.

Kurz zur Begrifflichkeit: A1 ist je Welle ein NB2-GLMM über alle sieben Altersgruppen,

```
y_ka ~ NB2(μ_ka, θ_a),  log μ_ka = log Bev_ka + x_k'β_a + λ_a·u_k,  u_k ~ N(0, 1)
```

mit altersspezifischen festen Effekten (Kreistyp, Bundesland, drei Kovariaten), einem Rang-1-Kreis-Faktor u_k mit Ladung λ_a je Altersgruppe und θ_a je Altersgruppe (`22_main_model_tmb.R`).

---

## 2. Reproduktion der bisherigen Diagnostik

Skript [`26_a1_diag_01_reproduce.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_01_reproduce.R); Tabellen [`a1diag_reproduktion.csv`](../../../results/modellauswahl/archiv/tables/a1diag_reproduktion.csv), [`a1diag_konvergenz.csv`](../../../results/modellauswahl/archiv/tables/a1diag_konvergenz.csv), [`a1diag_theta_profil.csv`](../../../results/modellauswahl/archiv/tables/a1diag_theta_profil.csv), [`a1diag_gerundet.csv`](../../../results/modellauswahl/archiv/tables/a1diag_gerundet.csv).

### 2.1 Datenbasis und Modell

- **Gleiche Daten:** `covid_wave_kreis.rds` (W1–W8, 400 Kreise × 7 Altersgruppen = 2.800 Zeilen je Welle), Kovariaten aus `model_covariates()` (`00_setup.R`), Aufbereitung des Datensatzes zeilengleich wie in `22_main_model_tmb.R`.
- **Gleiche Spezifikation:** Formel, `family = nbinom2`, `dispformula = ~ 0 + grp`, Optimierer (`iter.max = 5000`, `eval.max = 10000`) und Randregel θ ≤ 10⁴ sind wörtlich aus Skript 22 übernommen (`fit_tmb()`, `fit_main()` in [`26_a1_diag_00_funs.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_00_funs.R)).
- **Vorhandene Modellobjekte:** `main_models.rds` enthält nur die Ergebnistabellen (Koeffizienten, Tests, Dispersion), **keine** `glmmTMB`-Objekte. A1 wurde deshalb je Welle neu angepasst (ca. 15–30 s je Welle). Für die weiteren Schritte wird eine kompakte Fassung gespeichert (`data_processed/modellauswahl/archiv/a1diag/a1_fits.rds`: linearer Prädiktor mit und ohne Kreis-Faktor, Ladungen, θ, bedingte Modi u_k, feste Effekte, Konvergenzangaben).

**Ergebnis: exakte Reproduktion.** Pearson-Dispersion, θ und Kreis-SD aller 56 Zellen weichen höchstens um 3,8·10⁻¹⁵ von `main_dispersion.csv` ab, die 168 Kreistyp-Koeffizienten und Standardfehler um höchstens 4,9·10⁻¹⁶ von `main_kt_coef.csv`; die Zahl der |r| > 3 ist identisch. Es gab keine Abweichungen, deren Ursache zu klären war.

| Altersgruppe | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 |
|---|---|---|---|---|---|---|---|---|
| 40–59, reproduziert | 0,55 | 0,51 | 0,50 | 0,31 | 0,38 | 0,34 | 0,56 | 0,40 |
| 40–59, bisher dokumentiert | 0,55 | 0,51 | 0,50 | 0,31 | 0,38 | 0,34 | 0,56 | 0,40 |

### 2.2 Wie die bisherige Pearson-Dispersion berechnet ist

| Aspekt | Befund (geprüft) |
|---|---|
| Residuentyp | `residuals(m, type = "pearson")` aus `glmmTMB`: r = (y − μ̂)/√(μ̂ + μ̂²/θ̂_a) |
| bedingt oder marginal? | **bedingt auf die geschätzten Kreis-Faktoren:** μ̂ = exp(η̂) enthält λ̂_a·û_k (Standard `re.form = NULL`). Nachgerechnet: eigene Berechnung mit bedingtem μ̂ stimmt bis 8,9·10⁻¹⁶ mit `glmmTMB` überein; û_k mit eigenem Fisher-Scoring bei festen Parametern bis 3,3·10⁻¹¹ |
| Nenner | **Zahl der Kreise (400) je Altersgruppe**, d. h. `mean(r²)`; **kein Abzug von Freiheitsgraden** (je Altersgruppe 22 feste Effekte: Achsenabschnitt, 3 Kreistyp, 15 Bundesland, 3 Kovariaten; dazu θ_a, λ_a und die 400 u_k, die sich alle Gruppen teilen) |
| Modellebene | in Skript 22 nicht berechnet |

Mit dem klassischen Nenner n − p (400 − 22) wären alle Werte um den Faktor 400/378 = 1,058 größer; für 40–59 ergäbe das 0,33–0,59 (Spalte `disp_c_df` in [`a1diag_dispersion_beob.csv`](../../../results/modellauswahl/archiv/tables/a1diag_dispersion_beob.csv)). Der Unterschied ändert also nichts am Befund. Für alle Vergleiche in diesem Bericht wird **dieselbe Definition wie in Skript 22** verwendet (beobachtet und simuliert).

**Wichtig für die Interpretation:** Bei bedingten Residuen ist ein Wert < 1 auch bei richtigem Modell zu erwarten, weil der aus denselben Daten geschätzte Kreis-Faktor einen Teil jeder Abweichung „erklärt“. Wie groß dieser Anteil je Altersgruppe ist, hängt davon ab, wie viel Information die Gruppe über u_k liefert (Abschnitt 8). Ob 0,31–0,56 dazu passt, lässt sich deshalb nicht am Referenzwert 1 ablesen, sondern nur an einer Referenzverteilung unter A1 (Abschnitt 4).

### 2.3 Konvergenz, Gradienten, Hessematrix, Randregel

| Welle | freie Anpassung: Konvergenz / Hessematrix pos. def. / θ̂(40–59) | Randregel | Endmodell: Konvergenz / pos. def. | max. \|Gradient\| | kleinster Eigenwert der Hessematrix |
|---|---|---|---|---:|---:|
| W1 | ja / ja / 308 | – | ja / ja | 0,017 | 0,43 |
| W2 | ja / ja / 1.170 | – | ja / ja | 0,022 | 1,5 |
| W3 | ja / ja / 1.580 | – | ja / ja | 0,017 | 1,4 |
| W4 | ja / **nein** / 1,2·10⁸ | θ(40–59) = 10⁴ | ja / ja | 0,021 | 1,7 |
| W5 | ja / ja / 11.350 | θ(40–59) = 10⁴ | ja / ja | 0,031 | 11 |
| W6 | ja / ja / 4,0·10⁴ | θ(40–59) = 10⁴ | ja / ja | 0,054 | 3,6 |
| W7 | ja / ja / 1.860 | – | ja / ja | 0,028 | 3,6 |
| W8 | ja / ja / 4.480 | – | ja / ja | 0,013 | 1,4 |

- **Gradienten:** Die Restgradienten (0,013–0,054; in W1 und W6 bei einem festen Effekt) sind numerisch unerheblich: Ein Neustart von `nlminb` ab dem Optimum mit Toleranz 10⁻¹⁴ verbessert die negative Loglikelihood in allen Wellen nur um ≤ 7,4·10⁻⁷, die Parameter ändern sich um ≤ 5,3·10⁻⁴, die Kreistyp-Koeffizienten um ≤ 1,5·10⁻⁵ (Spalten `restart_*` in `a1diag_konvergenz.csv`).
- **Hessematrix:** In allen Endmodellen positiv definit (Standardfehler vorhanden).
- **Randregel:** Ausgelöst nur bei 40–59 in W4–W6 – in **drei verschiedenen Situationen**:
  - W4: θ̂ läuft gegen unendlich (1,2·10⁸), Hessematrix nicht positiv definit → echter Randfall.
  - W5: Die freie Anpassung ergibt θ̂ ≈ 11.350 bei positiv definiter Hessematrix. Die Randregel greift wegen θ̂ > 10⁴.
  - W6: θ̂ = 4,0·10⁴, Loglikelihood ab 10⁴ fast flach.

**Profil der Loglikelihood in θ(40–59)** (übrige θ frei; [`a1diag_theta_profil.csv`](../../../results/modellauswahl/archiv/tables/a1diag_theta_profil.csv)):

| θ(40–59) | 10³ | 3·10³ | **10⁴** | 10⁵ | 10⁶ |
|---|---:|---:|---:|---:|---:|
| W4: logLik − logLik(10⁴) | −15,2 | −2,9 | 0 | +0,8 | +0,9 |
| W5 | −53,7 | −8,4 | 0 | −1,5 | −2,0 |
| W6 | −29,8 | −4,8 | 0 | +0,37 | +0,35 |
| Bedingte Pearson-Dispersion 40–59, W4 / W5 / W6 | 0,367 / 0,434 / 0,385 | 0,343 / 0,486 / 0,390 | **0,313 / 0,383 / 0,342** | 0,296 / 0,271 / 0,301 | 0,294 / 0,256 / 0,296 |

Im ausgewerteten Profil beträgt der größte Gewinn gegenüber θ = 10⁴ rund 0,9 Loglikelihood-Punkte. Zwischen θ = 10⁴ und θ = 10⁶ ändern sich die Kreistyp-Koeffizienten um höchstens 2,3·10⁻⁴.

In W5 beträgt die bedingte Pearson-Dispersion für 40–59 im Endmodell mit θ = 10⁴ **0,383**. Die im Review dokumentierte freie Anpassung ergibt bei θ̂ ≈ 11.350 eine Dispersion von **0,372**. Der Wert **0,256** gehört zum Profilszenario mit auf 10⁶ fixiertem θ. Die niedrige Dispersion tritt somit auch bei frei geschätztem θ auf.

### 2.4 Nicht ganzzahlige beobachtete Fallzahlen

Nach der proportionalen Verteilung von Fällen ohne Altersangabe sind rund 30 % der beobachteten Fallzahlen nicht ganzzahlig. Die mittlere Abweichung zur nächsten ganzen Zahl beträgt 0,04–0,09 Fälle je Zeile. Die simulierten NB2-Fallzahlen sind ganzzahlig.

- **Neuanpassung nach einfacher Rundung:** Die maximale absolute Änderung der bedingten Pearson-Dispersion über alle 56 Zellen beträgt rund **0,00082**. Die Kreistyp-Koeffizienten ändern sich um höchstens rund 0,0008. Die Randregel greift in denselben Wellen. [Rundungssensitivität](../../../results/modellauswahl/archiv/tables/a1diag_gerundet.csv)
- **Skalierte Residuen (PIT):** Hauptvariante mit `round(y)` und Sensitivitätsvergleich mit `floor(y)` und `ceiling(y)` (Abschnitt 3.3).

Die Ergebnisse beziehen sich auf die einfache Rundung der bereits aufbereiteten Fallzahlen. Der Einfluss der proportionalen Fallverteilung auf die Abhängigkeit zwischen Altersgruppen bleibt zu prüfen.

---

## 3. Methodik der Simulation (simulationsbasierte Residuen)

Skript [`26_a1_diag_02_sim_residuals.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_02_sim_residuals.R); Tabellen [`a1diag_simres_tests.csv`](../../../results/modellauswahl/archiv/tables/a1diag_simres_tests.csv), [`a1diag_simres_rundung.csv`](../../../results/modellauswahl/archiv/tables/a1diag_simres_rundung.csv), [`a1diag_simres_ausreisser.csv`](../../../results/modellauswahl/archiv/tables/a1diag_simres_ausreisser.csv), [`a1diag_simcheck.csv`](../../../results/modellauswahl/archiv/tables/a1diag_simcheck.csv).

### 3.1 Was die installierten Pakete können

| Option | Befund (R 4.5.1, `glmmTMB` 1.1.15.2) | verwendet? |
|---|---|---|
| **DHARMa** | **nicht installiert**. Nicht nachinstalliert (keine Downloads ohne Rückfrage); stattdessen der DHARMa-Algorithmus offen nachgebaut (3.3) | Algorithmus ja, Paket nein |
| `simulate.glmmTMB()` (Standard) | **unbedingte** Simulation: Zufallseffekte neu gezogen. Mittel und Varianz je Zeile stimmen mit den theoretischen Momenten der NB2-Lognormal-Mischung überein (Median der Verhältnisse über 2.800 Zeilen 0,999–1,001 bzw. 0,987–1,001; 300 Simulationen je Welle) | nur als Kontrolle |
| `simulate(..., re.form = NA)` | „conditional simulation is not currently implemented“ (Fehlermeldung im Paketcode) | nein |
| `set_simcodes(m$obj, "fix")` (bedingt, Zufallseffekte fest) | **liefert für die Rang-1-Struktur nicht die bedingten Erwartungswerte**: in W1 Median der Verhältnisse simuliertes Mittel / bedingtes μ̂ je Altersgruppe 0,95–1,06 (alle Wellen, über alle Zeilen: 0,991–1,023). Ursache nicht weiter geklärt | **nein** |
| eigene Simulation `sim_a1()` | unbedingt: u_k ~ N(0, 1), η = η_fest + λ̂_a·u_k; bedingt: η = η̂ mit û_k; dann NB2(μ, θ̂_a). Momente stimmen in beiden Varianten mit der Theorie überein (Median der Verhältnisse: Mittel 0,999–1,003, Varianz 0,993–0,999) und unbedingt auch mit `simulate.glmmTMB` | **ja** |

### 3.2 Bedingte und unbedingte Simulation: was jeweils geprüft wird

| Variante | was simuliert wird | was sie prüft | Grenze |
|---|---|---|---|
| **unbedingt** | neue u_k ~ N(0, 1) je Simulation, dann NB2 | das ganze hierarchische Modell: feste Effekte, Rang-1-Faktor (Normalverteilung, Ladungen) und NB2-Streuung zusammen (marginale Verteilung je Zeile) | Residuen derselben Kreise sind korreliert (gemeinsames u_k) → Tests über alle 2.800 Zeilen nur näherungsweise; je Altersgruppe (400 Kreise) gilt das nicht |
| **bedingt** | u_k fest auf û_k, nur NB2-Zufall | nur die NB2-Streuung um die bedingte Vorhersage (θ_a, Form der Verteilung) | û_k ist aus denselben Daten geschätzt → beobachtete Residuen sind systematisch zu „gut“, am stärksten bei Gruppen mit viel Information über u_k. **Unterdispersion in dieser Variante ist allein kein Beleg gegen A1** |
| **parametrischer Bootstrap mit Neuanpassung** (Abschnitt 4) | neue u_k und NB2-Fallzahlen, **A1 neu angepasst** | jede Kennzahl genau so, wie sie an den Beobachtungen berechnet wird (inkl. Schätzung von û_k, θ, festen Effekten) | aufwendig (Neuanpassung je Replikation) |

Beide Simulationsvarianten verwenden die geschätzten Parameter als wahr und passen **nicht** neu an. Die Bootstrap-Variante entspricht DHARMa mit `refit = TRUE`.

### 3.3 Algorithmus und Einstellungen

- **1.000 Simulationen je Welle und Variante** (Pilotlauf mit 100). Seeds: 30000 + 100·(Nummer der Welle) + Variante; Randomisierung des PIT: 40000 + ….
- **Skaliertes Residuum je Zeile** wie DHARMa (`method = "PIT"`, ganzzahlige Antwort): u = U(a, b) mit a = Anteil simulierter Werte < y, b = Anteil ≤ y. Bei richtigem Modell gleichverteilt auf (0, 1).
- **Tests je Welle (2.800 Zeilen) und je Welle × Altersgruppe (400 Kreise):**
  - Uniformität: Kolmogorov-Smirnov gegen U(0, 1);
  - Dispersion: T(y) = Σ (y_i − m_i)²/v_i mit m_i, v_i = Mittel und Varianz der Simulationen in Zeile i; Verhältnis T(y_beob)/Mittel T(y_sim), zweiseitiger p-Wert aus den Simulationen (Abhängigkeiten innerhalb der Kreise sind in der simulierten Referenz enthalten). Zusätzlich die DHARMa-Standardstatistik var(y − m) (ungewichtet);
  - auffällige Beobachtungen mit skaliertem Residuum 0 oder 1 liegen außerhalb der Spanne der 1.000 Simulationen. Die NB2-Fallzahlen sind diskret und können an den Extremwerten Bindungen aufweisen. Zudem sind Altersgruppen desselben Kreises abhängig. Die Anzahl auffälliger Zeilen wird deskriptiv berichtet.
  - Nullen: Zahl der Fallzahlen 0 gegen die simulierte Verteilung (nur W1 relevant: 93 Nullen, davon 71 bei 0–5; sonst keine).
- **Residuen gegen Vorhersage:** Rang der Vorhersage (unbedingt: feste Effekte + Offset; bedingt: mit û_k), Quartile der Residuen in Zehntelklassen.
- **Rundung:** Mit `floor(y)` bzw. `ceiling(y)` statt `round(y)` ändern sich je Welle und Variante 0,7–23 % bzw. 3,8–41 % der skalierten Residuen. Die größte Einzeländerung liegt je nach Welle und Variante zwischen 0,01 und 0,22. Die KS-Statistiken verändern sich um höchstens 0,005. Für 40–59 in der bedingten Simulation in W4 betragen sie beispielsweise 0,163, 0,164 und 0,159 für `round`, `floor` und `ceiling`.

---

## 4. Methodik des parametrischen Bootstraps

Skript [`26_a1_diag_03_bootstrap.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_03_bootstrap.R) (Rechnung), Zusammenfassung in [`26_a1_diag_05_figures.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_05_figures.R); Tabellen [`a1diag_boot_dispersion.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_dispersion.csv), [`a1diag_boot_kennzahlen.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_kennzahlen.csv), [`a1diag_boot_fits.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_fits.csv), [`a1diag_boot_modellebene.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_modellebene.csv), [`a1diag_boot_residkorrelation.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_residkorrelation.csv).

**Ablauf je Welle und Replikation r:**
1. Seed 20261130 + 100000·(Nummer der Welle) + r. Der Seed hängt nur von Welle und r ab, nicht vom Rechenkern → jede Replikation ist einzeln reproduzierbar.
2. Gleiche Datenstruktur: dieselben 400 Kreise × 7 Altersgruppen, Kreistypen, Bundesländer, Kovariaten und Offsets; der feste Teil η_fest = Offset + x_k'β̂_a stammt aus dem angepassten A1.
3. Zufallseffekte gemäß der angepassten Rang-1-Struktur: u_k ~ N(0, 1) unabhängig für die 400 Kreise, Kreis-Anteil λ̂_a·u_k.
4. Fallzahlen y_ka ~ NB2(μ = exp(η_fest + λ̂_a·u_k), θ̂_a) mit den angepassten θ̂_a (in W4–W6 θ(40–59) = 10⁴, wie im angepassten Modell festgehalten).
5. **A1 vollständig neu anpassen**, mit derselben Formel, demselben Optimierer und derselben Randregel (`fit_main()` aus Skript 22, Standardstartwerte).
6. Kennzahlen exakt wie bei den Beobachtungen (`pearson_disp_stats()`): Pearson-Dispersion je Altersgruppe (Definition aus Skript 22), zusätzlich mit Nenner 378, getrimmt (ohne die 4 größten r², d. h. 1 % der Kreise), Median von r², marginale und leave-group-out-Dispersion (Abschnitt 8), Informationsanteil am Kreis-Faktor, Korrelation u_k mit den Residuen, θ̂, λ̂, Residualkorrelationen zwischen den Altersgruppen eines Kreises, Kreistyp-Koeffizienten.
7. Fehlgeschlagene Anpassungen (Fehler, keine Konvergenz, Hessematrix nach Randregel nicht positiv definit) werden gezählt und – soweit Kennzahlen vorhanden – mit gespeichert, damit eine Selektion durch ausgeschlossene Fits prüfbar ist.

**Umfang:** Pilotlauf mit 40 Replikationen je Welle (alle 320 Anpassungen erfolgreich, 16–29 s je Anpassung). Weil im Pilotlauf bei den übrigen Altersgruppen viele beobachtete Werte am Rand oder außerhalb der Referenz lagen (Abschnitt 5.2), wurde der Hauptlauf auf **500 Replikationen je Welle** erhöht (9 Rechenkerne). Der Pilotlauf ist mit denselben Seeds Teil des Hauptlaufs; beide wurden getrennt gerechnet und verglichen (Abschnitt 10).

**Kennzahlen je Welle × Altersgruppe:** beobachteter Wert, Median sowie 2,5- und 97,5-%-Quantil der Replikationen; empirische Tail-p-Werte
p↓ = (1 + #{T* ≤ T_beob})/(B + 1), p↑ = (1 + #{T* ≥ T_beob})/(B + 1), zweiseitig min(1, 2·min(p↓, p↑));
Monte-Carlo-Standardfehler √(p(1 − p)/B) und 95-%-Monte-Carlo-Intervalle der Quantile über Ordnungsstatistiken. Holm-Korrektur über die 56 Zellen nur als Orientierung (die 56 Tests sind nicht unabhängig: sie teilen je Welle dieselbe Anpassung).

**Was der Bootstrap prüft und was nicht:** Er beantwortet „Erzeugt A1 mit den geschätzten Parametern Daten, an denen dieselbe Kennzahl so ausfällt wie an den Beobachtungen?“. Er berücksichtigt die Schätzung von û_k, θ und den festen Effekten. Er prüft A1 nur gegen Abweichungen, auf die die jeweilige Kennzahl reagiert; „innerhalb der Referenz“ heißt nicht „A1 ist richtig“.

---

## 5. Ergebnisse und Abbildungen

Alle Bootstrap-Zahlen: 500 erfolgreiche Neuanpassungen je Welle (4.000 von 4.000; Abschnitt 6).

### 5.1 Pearson-Dispersion 40–59: Bootstrap-Referenz (Abbildung 1)

![Pearson-Dispersion 40–59: beobachtet vs. Bootstrap-Referenz unter A1](../../../results/modellauswahl/archiv/figures/fig30_a1_bootstrap_dispersion_40_59.png)

**Was die Abbildung zeigt:** je Welle die Verteilung der Pearson-Dispersion von 40–59 in 500 Datensätzen, die aus dem angepassten A1 simuliert und mit A1 neu angepasst wurden (Box 25–75 %, Linie 2,5–97,5 %), und den beobachteten Wert (rot). Gestrichelt der Referenzwert 1; \* = Wellen mit θ(40–59) = 10⁴.

| Welle | beobachtet | Median (Bootstrap) | 2,5 % | 97,5 % | p↓ (MC-SE) | p↑ |
|---|---:|---:|---:|---:|---:|---:|
| W1 | 0,547 | 0,510 | 0,407 | 0,600 | 0,78 (0,02) | 0,23 |
| W2 | 0,509 | 0,476 | 0,371 | 0,568 | 0,75 (0,02) | 0,25 |
| W3 | 0,502 | 0,476 | 0,381 | 0,571 | 0,69 (0,02) | 0,32 |
| W4 | 0,313 | 0,337 | 0,286 | 0,432 | 0,19 (0,02) | 0,81 |
| W5 | 0,383 | 0,395 | 0,340 | 0,478 | 0,37 (0,02) | 0,64 |
| W6 | 0,342 | 0,351 | 0,297 | 0,447 | 0,39 (0,02) | 0,62 |
| W7 | 0,556 | 0,542 | 0,450 | 0,621 | 0,61 (0,02) | 0,40 |
| W8 | 0,405 | 0,388 | 0,323 | 0,504 | 0,61 (0,02) | 0,39 |

- **In allen acht Wellen liegt der beobachtete Wert innerhalb des 95-%-Referenzbereichs**, meist nahe am Median (p↓ 0,19–0,78). Auch unter Berücksichtigung der Monte-Carlo-Unsicherheit der Quantile ist der Abstand groß (knappster Fall W4: beobachtet 0,313, 2,5-%-Quantil 0,286 mit MC-Intervall [0,279; 0,292]).
- A1 selbst erzeugt also für 40–59 Pearson-Dispersionen von rund 0,3–0,6, **obwohl die Daten nach Konstruktion exakt aus A1 stammen**. Die niedrigen Werte sind eine Eigenschaft der bedingten Residuen in diesem Modell, kein Zeichen einer Fehlanpassung.
- Auch die Wellenunterschiede (W4–W6 niedriger als W1–W3, W7) werden von A1 reproduziert: Die Bootstrap-Mediane folgen demselben Muster.

### 5.2 Pearson-Dispersion aller Altersgruppen (Abbildung 2)

![Pearson-Dispersion je Altersgruppe und Welle: beobachtet vs. Bootstrap-Referenz](../../../results/modellauswahl/archiv/figures/fig31_a1_bootstrap_dispersion_alle.png)

**Was die Abbildung zeigt:** dasselbe für alle sieben Altersgruppen; rote Dreiecke = beobachteter Wert außerhalb des 95-%-Referenzbereichs. Alle Werte in [`a1diag_boot_dispersion.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_dispersion.csv).

- **Unerwarteter Befund:** In den **übrigen sechs Altersgruppen liegt die beobachtete Pearson-Dispersion in 30 von 48 Zellen über dem 97,5-%-Quantil**, in keiner darunter (0–5: 4 von 8, 6–17: 7, 18–39: 3, 60–69: 4, 70–79: 7, 80+: 5). Die Abstände sind klein (meist 0,03–0,10), aber einseitig: Die Bootstrap-Mediane liegen bei 0,82–0,99, die beobachteten Werte bei 0,85–1,08.
- **Modellebene** (alle 2.800 Zeilen): Die beobachtete bedingte Pearson-Dispersion (0,87–0,92) liegt **in allen acht Wellen über allen 500 Replikationen** (Median 0,85–0,86; [`a1diag_boot_modellebene.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_modellebene.csv)).
- **Lesart des bisherigen Werts „≈ 1“:** Für bedingte Residuen ist 1 nicht der Sollwert. Werte um 1 bei 0–5 oder 80+ bedeuten unter A1 schon **etwas mehr Streuung, als das Modell erwartet**.
- **Wo der Überschuss sitzt** ([`a1diag_boot_kennzahlen.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_kennzahlen.csv)):

  | Kennzahl (je Altersgruppe) | über 97,5 % | unter 2,5 % | von 56 |
  |---|---:|---:|---:|
  | Pearson-Dispersion (Definition Skript 22) | 30 | 0 | 56 |
  | ohne die 4 größten r² (1 % der Kreise) | 14 | 2 | 56 |
  | Median von r² | 1 | 2 | 56 |
  | Anteil der 4 größten r² an Σ r² | 17 | 0 | 56 |

  Der **typische Kreis** wird gut beschrieben (Median von r² fast immer im Referenzbereich); der Überschuss kommt **aus wenigen Kreisen mit großen Residuen**, also aus den Rändern der Verteilung. Das passt zu den gehäuften Kreis-Extremen der unbedingten Simulation (5.3).
- **Mehrfachtests:** Holm über 56 Zellen ergibt nirgends p < 0,05. Das ist hier **kein Beleg für eine gute Anpassung**: Mit 500 Replikationen ist der kleinste erreichbare zweiseitige p-Wert 2/501 = 0,004 und damit größer als die Holm-Schwelle 0,05/56 = 0,0009. Aussagekräftiger ist das Muster (30 von 48 Zellen auf derselben Seite, Modellebene in 8 von 8 unabhängig angepassten Wellen über allen Replikationen). Die Einzelzellen bleiben explorativ.

### 5.3 Simulationsbasierte Residuen (Abbildung 3)

![Q-Q-Plots der simulationsbasierten Residuen](../../../results/modellauswahl/archiv/figures/fig32_a1_simres_qq.png)

![Residuen gegen Vorhersage und je Altersgruppe](../../../results/modellauswahl/archiv/figures/fig33_a1_simres_vorhersage_alter.png)

**Was die Abbildungen zeigen:** fig32 je Welle (W1, W4, W5, W6, W8) den Q-Q-Plot der skalierten Residuen gegen U(0, 1), oben unbedingt, unten bedingt, eine Linie je Altersgruppe (40–59 rot). fig33 a) die Residuen gegen den Rang der Vorhersage mit Quartilen in Zehntelklassen, b) Boxplots je Altersgruppe. Bei richtigem Modell liegen die Linien auf der Diagonale bzw. die Quartile bei 0,25/0,5/0,75. Alle acht Wellen stehen in [`a1diag_simres_tests.csv`](../../../results/modellauswahl/archiv/tables/a1diag_simres_tests.csv).

**Unbedingte Simulation (prüft das ganze Modell):**
- **Uniformität je Altersgruppe:** In 1 von 56 Zellen KS-p < 0,05 (70–79 in W7, p = 0,041) – nicht mehr als zufällig zu erwarten. Die Q-Q-Linien liegen auf der Diagonale, **auch für 40–59**.
- **Dispersion:** Verhältnis beobachtet/simuliert je Welle 0,98–1,08 außer **W1 (1,22; p = 0,044)**. In W1 liegen 40–59 (1,36; p = 0,010), 60–69 (1,33; p = 0,020) und 70–79 (1,46; p = 0,012) über der Simulation, in den übrigen 53 Zellen nicht (p ≥ 0,05). **Marginal ist 40–59 nicht unterdispers** (Verhältnis 0,97–1,36).
- **Residuen gegen Vorhersage:** keine systematischen Muster; die Quartile schwanken um 0,25/0,5/0,75 (fig33 a).
- **Beobachtungen außerhalb der simulierten Spanne:** In W2 und W6 waren es **je 15 Zeilen**, in W5 **27 Zeilen** und in W1, W3, W4, W7 und W8 jeweils 7–9. Die Zählung ist deskriptiv (Abschnitt 3.3). In W5 waren 13 Kreise betroffen, darunter Vechta, Borken und Solingen mit hohen sowie Duisburg und Mecklenburgische Seenplatte mit niedrigen Werten. In W6 verteilten sich die Auffälligkeiten auf 6 Kreise, darunter Olpe mit niedrigen und Eichsfeld mit hohen Werten. In W1 war Tirschenreuth in fünf Altersgruppen auffällig. Ob Meldeartefakte zu den Häufungen beitragen, bleibt offen. In Vechta waren in W5 16 % der Fälle ohne Altersangabe (Gesamtbericht 4.1). [Liste der auffälligen Beobachtungen](../../../results/modellauswahl/archiv/tables/a1diag_simres_ausreisser.csv)
- **Nullen:** nur in W1 relevant: 93 beobachtete Nullen gegen 87,7 simulierte (p = 0,57), bei 0–5 71 gegen 70,1 (p = 0,98) → **kein Hinweis auf Zero-Inflation**.

**Bedingte Simulation (u_k fest):**
- **40–59:** in allen acht Wellen deutlich zu wenig Streuung (Verhältnis 0,31–0,55, p = 0,002 = kleinster möglicher Wert bei 1.000 Simulationen; KS-p 1·10⁻⁹ bis 0,0024). Das Q-Q-Bild ist S-förmig (Residuen zu nahe bei 0,5). Das ist **genau der Befund der Pearson-Dispersion** in anderer Form – und wie in 3.2 erklärt kein Beleg gegen A1, weil û_k aus denselben Daten geschätzt ist.
- übrige Altersgruppen: 18–39 leicht unter 1 (0,85–1,00), alle anderen 0,87–1,07.

**DHARMa-Standardstatistik var(y − m):** Verhältnisse 0,18–1,02 (unbedingt 0,29–0,88), also scheinbar starke Unterdispersion. Diese ungewichtete Statistik wird von den größten Kreisen dominiert; Berlin und Hamburg sind jeweils der einzige Kreis ihres Bundeslands, ihre Abweichung wird von den Bundesland × Alter-Effekten vollständig aufgenommen (bedingte Residuen ≈ 0, geprüft). **Für dieses Modell ist die Standardstatistik nicht aussagekräftig**; verwendet wird die gewichtete Pearson-Statistik.

### 5.4 Einfluss der Altersgruppen auf den Kreis-Faktor (Abbildung 4)

Skript [`26_a1_diag_04_kreisfaktor.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_04_kreisfaktor.R); Tabellen [`a1diag_info_verteilung.csv`](../../../results/modellauswahl/archiv/tables/a1diag_info_verteilung.csv), [`a1diag_kreisfaktor_loao.csv`](../../../results/modellauswahl/archiv/tables/a1diag_kreisfaktor_loao.csv).

![Einfluss der Altersgruppen auf den Kreis-Faktor](../../../results/modellauswahl/archiv/figures/fig34_a1_kreisfaktor_einfluss.png)

**Was die Abbildung zeigt:** a) den Anteil jeder Altersgruppe an der Information über u_k (Laplace-Näherung, Mittel über Kreise; gestrichelt der Anteil an allen Fällen der Welle für 18–39 und 40–59); b) beobachtete Pearson-Dispersion gegen den Bootstrap-Median für alle 56 Zellen; c) wie stark sich der geschätzte Kreis-Faktor ändert, wenn A1 ohne die jeweilige Altersgruppe neu angepasst wird.

**Informationsanteil (empirisch, aus dem angepassten Modell):**

| | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 40–59: Anteil an der Information über u_k | 51 % | 53 % | 53 % | 68 % | 64 % | 67 % | 47 % | 62 % |
| 40–59: Anteil an den Fällen | 35 % | 31 % | 31 % | 27 % | 28 % | 35 % | 36 % | 35 % |
| 18–39: Anteil an der Information | 13 % | 15 % | 19 % | 12 % | 9 % | 14 % | 17 % | 19 % |
| 18–39: Anteil an den Fällen | 30 % | 33 % | 35 % | 32 % | 36 % | 35 % | 29 % | 30 % |
| θ̂(40–59) / θ̂(18–39) | 308 / 26 | 1.170 / 225 | 1.580 / 270 | 10⁴ / 233 | 10⁴ / 876 | 10⁴ / 607 | 1.860 / 501 | 4.480 / 416 |

- 40–59 liefert in jeder Welle **die Hälfte bis zwei Drittel der Information** über u_k, obwohl 18–39 ähnlich viele Fälle hat. Der Grund ist nicht die Fallzahl, sondern das große θ: Die Information einer Zeile ist λ²·μθ/(θ + μ) und wird bei großen Fallzahlen durch θ begrenzt. 40–59 hat kaum Streuung über den Kreis-Faktor hinaus und ist deshalb der „genaueste Messwert“ für u_k.
- **Leave-one-age-group-out:** Ohne 40–59 ändert sich der geschätzte Kreis-Faktor am stärksten (RMSD 0,15–0,29 SD-Einheiten von u; Korrelation mit dem vollen Faktor 0,954–0,989), gefolgt von 18–39 (0,05–0,21; 0,977–0,999); ohne 0–5, 70–79 oder 80+ praktisch nicht (Korrelation ≥ 0,995). Alle 56 Neuanpassungen konvergierten mit positiv definiter Hessematrix.
- **Aber:** Auch ohne 40–59 bleibt der Faktor im Wesentlichen derselbe (Korrelation ≥ 0,954), und der ohne 40–59 geschätzte Faktor sagt die marginalen Abweichungen der 40- bis 59-Jährigen sehr gut vorher (Korrelation 0,86 in W1, 0,93–0,98 in W2–W8). 40–59 **dominiert die Schätzung** von u_k, **definiert** den Faktor aber nicht allein: Die Abweichungen dieser Gruppe sind fast vollständig das, was alle Erwachsenengruppen eines Kreises gemeinsam haben.
- Die Kreistyp-Koeffizienten der übrigen Gruppen ändern sich ohne eine Altersgruppe um höchstens 0,044 (W1, ohne 40–59), in W2–W8 um höchstens 0,006.

**Mit Bootstrap-Referenz** ([`a1diag_boot_kennzahlen.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_kennzahlen.csv), [`a1diag_boot_residkorrelation.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_residkorrelation.csv)):
- **Informationsanteil und Hebelwirkung** liegen in allen 56 Zellen im Referenzbereich: Die Dominanz von 40–59 ist genau so, wie A1 sie bei diesen Parametern erzeugt.
- **Korrelation zwischen u_k und den bedingten Residuen** von 40–59: 0,10–0,21, in 7 von 8 Wellen im Referenzbereich (W8 darüber: 0,21 gegen Median 0,16).
- **Leave-group-out-Dispersion** (u_k ohne die Gruppe geschätzt, Parameter fest; „wie gut sagen die anderen Gruppen diese Gruppe vorher?“): 40–59 1,89–3,03, in 7 von 8 Wellen im Referenzbereich (W5 darüber). Bei den übrigen Gruppen liegt sie in 25 von 48 Zellen darüber: Die anderen Altersgruppen eines Kreises sagen eine Gruppe schlechter vorher, als A1 erwartet.
- **Residualkorrelationen zwischen den Altersgruppen eines Kreises:** **126 von 168** Paaren × Wellen liegen außerhalb des Referenzbereichs, mit klarem Muster:
  - **benachbarte Altersgruppen stärker korreliert als unter A1**, in **allen acht Wellen** über der Referenz: 0–5 mit 6–17 0,24–0,71 (Referenz-Median ≈ −0,02, 95 % zwischen −0,15 und 0,09), 70–79 mit 80+ 0,41–0,63 (Median ≈ −0,03), 60–69 mit 70–79 0,07–0,62 (Median −0,14 bis −0,05); ebenso 18–39 mit 40–59 (−0,40 bis −0,05 gegenüber Medianen von −0,57 bis −0,35, also weniger negativ als erwartet); in 7 von 8 Wellen auch 6–17/18–39 und 60–69/80+;
  - **weit entfernte Altersgruppen negativer** als erwartet (z. B. 18–39 mit 60+ und 40–59 mit 80+ in allen Wellen unter der Referenz).
  - Für W2 und das Paar 0–5 mit 6–17 beträgt die beobachtete Korrelation 0,71. Das wellen- und paarspezifische 95-%-Bootstrap-Referenzintervall von A1 reicht ungefähr von −0,12 bis 0,09. Die externe Prüfung fand einen ähnlichen Referenzbereich von −0,11 bis 0,08.
  
  Das beobachtete Muster ist mit der Hypothese eines zweiten Kreis-Faktors für einen Jung-Alt-Kontrast vereinbar. Ob Rang 2 die Korrelationen besser reproduziert, muss anhand seiner **eigenen Simulationsreferenz** geprüft werden. Dafür werden Daten unter dem angepassten Rang-2-Modell simuliert und erneut mit Rang 2 angepasst. Die Korrelationen von 40–59 mit 60–69 liegen in allen Wellen im A1-Referenzbereich.

---

## 6. Konvergenz und numerische Einschränkungen

Tabelle [`a1diag_boot_fits.csv`](../../../results/modellauswahl/archiv/tables/a1diag_boot_fits.csv) (eine Zeile je Replikation).

| Welle | Replikationen | erfolgreich | fehlgeschlagen | Randregel θ(40–59) ausgelöst | Randregel andere Gruppen | Median Rechenzeit je Anpassung |
|---|---:|---:|---:|---:|---:|---:|
| W1 | 500 | 500 | 0 | 42 (8 %) | 0 | 15 s |
| W2 | 500 | 500 | 0 | 2 (0,4 %) | 0 | 17 s |
| W3 | 500 | 500 | 0 | 53 (11 %) | 0 | 17 s |
| W4 | 500 | 500 | 0 | 312 (62 %) | 0 | 37 s |
| W5 | 500 | 500 | 0 | 303 (61 %) | 0 | 38 s |
| W6 | 500 | 500 | 0 | 315 (63 %) | 0 | 37 s |
| W7 | 500 | 500 | 0 | 0 | 0 | 18 s |
| W8 | 500 | 500 | 0 | 203 (41 %) | 0 | 19 s |

- **Konvergenz:** Alle 4.000 Neuanpassungen konvergierten mit positiv definiter Hessematrix (nach Randregel). Es wurde **keine Replikation ausgeschlossen**, eine Selektionsverzerrung durch fehlgeschlagene Fits gibt es daher nicht.
- **Randregel:** In W4–W6 ist der simulierte Wert θ(40–59) = 10⁴ selbst der Rand; die Regel greift dort in rund 60 % der Replikationen, in W8 (θ = 4.480) in 41 %. Sie ist in Beobachtung und Bootstrap identisch umgesetzt, die Referenz enthält ihre Wirkung also.
- **Schätzeigenschaften (Nebenbefund):** In den Replikationen liegt θ̂ im Median 6–24 % über dem simulierten Wert für die Gruppen außer 40–59. Bei 40–59 sind es in W8 bis zu +52 % unter der Randregel. Die Ladungen λ̂ liegen rund 3 % unter den simulierten Werten. Die Referenzverteilung enthält diese Schätzeigenschaften durch die erneute Anpassung. Ihre Bedeutung für die Standardfehler bleibt zu prüfen.
- **Monte-Carlo-Unsicherheit:** Standardfehler der Tail-p-Werte ≤ 0,022; kleinster erreichbarer einseitiger p-Wert 1/501 = 0,002. 95-%-MC-Intervalle der Quantile stehen in den Tabellen (Spalten `q025_mc_*`, `q975_mc_*`); für 40–59 ist das 2,5-%-Quantil auf etwa ±0,01–0,02 genau.
- **Reproduzierbarkeit:** Pilotlauf und Hauptlauf wurden getrennt gerechnet; die 2.240 überlappenden Werte (40 Replikationen × 8 Wellen × 7 Altersgruppen) sind identisch (max. Abweichung 0). Die A1-Anpassungen sind bei erneutem Lauf bitgleich (`a1_fits.rds`, gleiche MD5-Prüfsumme).
- **Laplace-Näherung:** wird in Beobachtung und Bootstrap gleich verwendet; ihre Güte wurde nicht gesondert geprüft.
- **Nicht ganzzahlige Fallzahlen:** Die einfache Rundung verändert die bedingte Pearson-Dispersion um maximal rund 0,00082. Der Einfluss der proportionalen Fallverteilung auf die Abhängigkeit zwischen Altersgruppen bleibt offen (Abschnitt 2.4).
- **Was der Bootstrap nicht enthält:** räumliche Abhängigkeit der u_k (in A1 nicht modelliert, Moran's I 0,04–0,24) und Unsicherheit über die Parameter selbst (die Referenz gilt für „A1 mit den geschätzten Parametern“; kein doppelter Bootstrap).

---

## 7. Vergleich mit der bisherigen Diagnostik

| Punkt | bisher (Gesamtbericht) | jetzt |
|---|---|---|
| Pearson-Dispersion 40–59 (0,31–0,56) | „zu prüfen“, Erklärung ungeprüft | exakt reproduziert; **im Referenzbereich von A1 in allen 8 Wellen** (Referenz 0,29–0,62) |
| Pearson-Dispersion übrige Gruppen (0,85–1,08) | als passend gelesen (≈ 1) | gegenüber der A1-eigenen Referenz (Median 0,82–0,99) **systematisch etwas zu hoch**: 30 von 48 Zellen über 97,5 %; getrieben von wenigen Kreisen mit großen Residuen |
| Definition | `mean(r²)` je Altersgruppe | bestätigt: bedingte Pearson-Residuen, Nenner 400 ohne Freiheitsgrade; mit Nenner 378 um 5,8 % größer, gleicher Befund |
| Randregel θ(40–59) = 10⁴ | numerische Obergrenze, Effekte ±0,001 | In W5 beträgt die bedingte Dispersion bei θ = 10⁴ **0,383**, bei freier Schätzung (θ̂ ≈ 11.350) **0,372** und bei θ = 10⁶ im Profil **0,256**. Die Kreistyp-Koeffizienten ändern sich zwischen den beiden fixierten Szenarien um höchstens 2,3·10⁻⁴. |
| Restkorrelation benachbarter Altersgruppen | externe Prüfung W2: 0,71 gegen −0,11 bis 0,08 | 126 von 168 Paaren × Wellen liegen außerhalb der A1-Referenz. Für 0–5 und 6–17 in W2 beträgt die Korrelation 0,71 bei einem 95-%-Referenzintervall von −0,12 bis 0,09. |
| Modell- vs. robuste SE | robust/A1 bei Erwachsenen 1,09–1,13 | passt in der Richtung zu „mehr Streuung als modelliert“ bei den übrigen Gruppen und zur leichten Unterschätzung durch ML; nicht direkt geprüft |
| Zero-Inflation | nicht geprüft | kein Hinweis (nur W1 relevant) |
| marginale Prüfung | nicht vorhanden | In W1 zeigt die unbedingte Simulation mehr beobachtete Streuung als unter A1 erwartet. Zeilen außerhalb der simulierten Spanne häufen sich deskriptiv in W2, W5 und W6. |

---

## 8. Evidenz für die bisherige Erklärung

**Bisherige Erklärung:** Der Kreis-Faktor wird vor allem aus 40–59 geschätzt; deshalb sind deren bedingte Residuen klein.

**Empirische Befunde (in diesem Task berechnet):**

| Befund | Zahl | Quelle |
|---|---|---|
| 40–59 trägt den größten Teil der Information über u_k | 47–68 % je Welle (18–39: 9–19 %) bei ähnlichem Fallanteil (27–36 % vs. 29–36 %) | 5.4, `a1diag_info_verteilung.csv` |
| daraus abgeleitete erwartete Dispersion von 40–59 (lineare Näherung, mittleres 1 − h) | 0,33–0,54 | `a1diag_dispersion_beob.csv` (`exp_disp_c`) |
| Bootstrap-Median der Dispersion von 40–59 | 0,34–0,54 | 5.1 |
| beobachtete Dispersion von 40–59 | 0,31–0,56, in allen Wellen im 95-%-Referenzbereich | 5.1 |
| 40–59 marginal (unbedingte Simulation, u_k integriert) | nicht unterdispers (Verhältnis 0,97–1,36) | 5.3 |
| Leave-one-age-group-out | ohne 40–59 die größte Änderung von u_k (RMSD 0,15–0,29), Faktor bleibt aber erhalten (r ≥ 0,954) | 5.4 |

Die drei Werte für 40–59 – Näherung 1 − h, Bootstrap-Median und Beobachtung – liegen je Welle höchstens 0,04 auseinander (meist < 0,03). Die Näherung erklärt den Mechanismus: Für eine Zeile mit hoher Information λ_a²·w_ka über u_k wird der bedingte Modus û_k fast vollständig aus dieser Zeile „abgelesen“, sodass ihr eigenes Residuum zum großen Teil verschwindet (E r² ≈ 1 − h, h ≈ λ_a²w_ka / (1 + Σ_a' λ_a'²w_ka'); für 40–59 im Mittel h = 0,46–0,68).

**Bewertung:**
- **Gestützt:** Die niedrige Pearson-Dispersion von 40–59 ist eine erwartbare Folge davon, dass diese Altersgruppe die Schätzung des Kreis-Faktors dominiert. A1 erzeugt sie bei den geschätzten Parametern selbst, in der beobachteten Größenordnung und mit demselben Wellenmuster.
- **Präzisierung der bisherigen Erklärung:** Nicht die großen Fallzahlen an sich machen 40–59 dominant (18–39 hat ähnlich viele Fälle), sondern das **große θ** (kaum Streuung über den Kreis-Faktor hinaus). Weil die Information je Zeile bei großen Fallzahlen durch θ begrenzt ist, ist 40–59 der genaueste „Messwert“ für u_k.
- **Nicht gezeigt:** dass 40–59 den Faktor inhaltlich „bestimmt“. Ohne 40–59 bleibt der Faktor im Wesentlichen derselbe (r ≥ 0,954), und er sagt die Abweichungen von 40–59 gut vorher (r = 0,86–0,98). Plausibel, aber nicht prüfbar ist, **warum** 40–59 so eng dem gemeinsamen Kreis-Muster folgt (z. B. weil Erwachsene mittleren Alters das allgemeine Melde- und Testgeschehen eines Kreises am direktesten abbilden).
- **Einschränkung:** Der Bootstrap zeigt, dass der Wert mit A1 vereinbar ist. Er zeigt nicht, dass A1 richtig ist; dieselben Simulationen zeigen andere Abweichungen (Abschnitt 9).

---

## 9. Verbleibende offene Fragen

### 9.1 Evidenz zu den Leitfragen des Tasks

Keine der folgenden Aussagen ist eine Annahme oder Ablehnung von A1; die Bewertung trifft die Gruppe.

1. **Ist die niedrige Pearson-Dispersion von 40–59 unter A1 erwartbar?** Ja. A1 erzeugt bei den geschätzten Parametern Werte von 0,29–0,62 mit Medianen 0,34–0,54; die beobachteten 0,31–0,56 liegen in allen Wellen darin (p↓ 0,19–0,78). Der Mechanismus (Informationsanteil 47–68 %) ist quantifiziert (Abschnitt 8).
2. **Liegen die beobachteten Werte innerhalb der Referenzverteilungen?** Für 40–59 in 8 von 8 Wellen. Für die übrigen Gruppen in 18 von 48 Zellen; 30 liegen darüber, keine darunter. Auf Modellebene liegt der beobachtete Wert in allen Wellen über allen 500 Replikationen.
3. **Hinweise auf Fehlspezifikation** (alle aus Simulationen mit A1 als Referenz):
   - **Abhängigkeit zwischen Altersgruppen eines Kreises:** Benachbarte Altersgruppen korrelieren stärker und entfernte Gruppen negativer als unter A1 erwartet. 126 von 168 Kombinationen aus Paar und Welle liegen außerhalb der Referenz. Das Muster ist mit der Hypothese eines zweiten Kreis-Faktors vereinbar.
   - **Ränder:** Die größten Residuen tragen zur erhöhten Pearson-Dispersion der übrigen Gruppen bei. In der unbedingten Simulation häufen sich Beobachtungen außerhalb der simulierten Spanne deskriptiv in W2, W5 und W6.
   - **W1 (und schwächer W2, W4):** marginal mehr Streuung zwischen Kreisen als A1 erzeugt (Modellebene 1,22 gegen 95 %-Bereich bis 1,12; W2 1,07 und W4 1,07 knapp darüber).
   - **Kein Hinweis** auf Zero-Inflation, auf Muster der Residuen gegen die Vorhersage oder auf ein Problem, das speziell 40–59 betrifft.
4. **Beeinflusst 40–59 den Kreis-Faktor besonders stark?** Ja, im Sinne der Information (47–68 %) und der LOAO-Änderung (größte Änderung von u_k ohne diese Gruppe). Der Faktor bleibt ohne 40–59 aber weitgehend gleich (r ≥ 0,954); er ist ein gemeinsames Muster der Erwachsenengruppen.
5. **Welche Modellvariante soll weiter geprüft werden?** Die niedrige Dispersion von 40–59 ist unter A1 erklärbar. Ob die vorhandene Rang-2-Variante (Skript 25) die Residualkorrelationen besser reproduziert, ist mit ihrer eigenen Simulationsreferenz zu prüfen (Abschnitt 9.2).
6. **Verbleibende Einschränkungen der Inferenz:** Offen bleibt, ob und in welchem Ausmaß die altersgruppenübergreifende Residualkorrelation innerhalb eines Kreises die modellbasierten Standardfehler und den Wald-Test Kreistyp × Alter beeinflusst. Moran's I misst die räumliche Restautokorrelation zwischen Kreisen.
7. **Robust vs. unsicher:**
   - robust: 40–59 im Referenzbereich (8/8 Wellen, weit weg von den MC-Grenzen); Mechanismus über den Informationsanteil; Residualkorrelation benachbarter Altersgruppen außerhalb der Referenz (alle Wellen, große Abstände); Modellebene über allen Replikationen (8/8).
   - unsicher: einzelne Zellen am Rand (p↑ zwischen 0,01 und 0,05), die Erklärung der erhöhten Dispersion und der Residualkorrelationen in den übrigen Gruppen, die mögliche Rolle eines zweiten Kreis-Faktors sowie die Bedeutung von Kreis-Extremen und der marginalen Befunde in W2 und W4.
8. **Fragen für die Zwischenpräsentation:** siehe 9.2 und 11.

### 9.2 Offene Fragen

1. **Reproduziert Rang 2 die Residualkorrelationen besser?** Dazu ist das gleiche Diagnoseverfahren mit einer Rang-2-eigenen Referenz anzuwenden. Beobachtete Korrelationen aus dem Rang-2-Fit werden mit Korrelationen nach Simulation und Neuanpassung unter Rang 2 verglichen. Lokale Optima und Randfälle bei θ sind dabei mitzuerfassen.
2. **Beeinflusst die Residualkorrelation den Haupttest?** Zu prüfen ist, ob und wie die Abhängigkeit der Altersgruppen innerhalb eines Kreises den Wald-Test Kreistyp × Alter und die zugehörigen Standardfehler beeinflusst. Infrage kommen eine simulationsbasierte Kalibrierung des Tests und ein Vergleich mit robusten Standardfehlern.
3. **Extreme Kreise:** Sind Kreise wie Tirschenreuth (W1), Vechta, Borken, Duisburg (W5), Olpe, Eichsfeld (W6) inhaltlich erklärbar (Ausbrüche, Meldeartefakte, Fälle ohne Altersangabe)? Sensitivitätsanalyse ohne sie?
4. **Verteilung von u_k:** In W1 ist die marginale Streuung zwischen Kreisen größer als unter dem angepassten A1 erwartet. Würde eine Verteilung des Kreis-Faktors mit stärkeren Rändern den Befund besser reproduzieren?
5. **Berichtsform der Dispersion:** Statt „Pearson-Dispersion ≈ 1“ künftig die A1-eigene Referenz (Bootstrap-Intervall) berichten, weil 1 für bedingte Residuen nicht der Sollwert ist.
6. **Gesamtbericht:** Die aktualisierten Befunde dienen der Überarbeitung der Abschnitte 0.4, 11.1, 14 und 15 (Punkt 2) durch die Projektgruppe.

---

## 10. Reproduzierbarkeit und verwendete Paketversionen

### 10.1 Skripte und Ausführung

Alle Skripte aus dem Wurzelordner des Gruppen-Repos; sie sind **nicht** in `run_all.R` eingetragen (die Pipeline bleibt unverändert).

| Skript | Inhalt | Laufzeit (macOS, aarch64, 10 Kerne) |
|---|---|---|
| [`26_a1_diag_00_funs.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_00_funs.R) | gemeinsame Funktionen: Daten und A1 wie Skript 22, kompakte Modelldarstellung, Kennzahlen, Simulation | – (wird geladen) |
| [`26_a1_diag_01_reproduce.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_01_reproduce.R) | Reproduktion, Definition der Dispersion, Konvergenz, θ-Profil, Rundung, Simulationsabgleich | ca. 2–3 min |
| [`26_a1_diag_02_sim_residuals.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_02_sim_residuals.R) | simulationsbasierte Residuen (DHARMa-Algorithmus), bedingt und unbedingt | ca. 10 s |
| [`26_a1_diag_03_bootstrap.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_03_bootstrap.R) | parametrischer Bootstrap mit Neuanpassung, fortsetzbar | ca. 3,5 h für 8 × 500 |
| [`26_a1_diag_04_kreisfaktor.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_04_kreisfaktor.R) | leave-one-age-group-out (56 Neuanpassungen) | ca. 2 min |
| [`26_a1_diag_05_figures.R`](../../../Scripts/modellauswahl/archiv/26_a1_diag_05_figures.R) | Bootstrap-Zusammenfassung, Tabellen, fig30–fig34 | ca. 30 s |

```bash
Rscript Scripts/modellauswahl/archiv/26_a1_diag_01_reproduce.R
A1D_NSIM=1000 Rscript Scripts/modellauswahl/archiv/26_a1_diag_02_sim_residuals.R
A1D_BOOT_B=500 A1D_CORES=9 A1D_CHUNK=45 Rscript Scripts/modellauswahl/archiv/26_a1_diag_03_bootstrap.R
Rscript Scripts/modellauswahl/archiv/26_a1_diag_04_kreisfaktor.R
Rscript Scripts/modellauswahl/archiv/26_a1_diag_05_figures.R
```

Einstellungen über Umgebungsvariablen: `A1D_CORES` (Standard 8), `A1D_NSIM` (Standard 1000), `A1D_BOOT_B` (Standard 200; hier 500), `A1D_WAVES` (Teilmenge der Wellen), `A1D_CHUNK` (Replikationen je Speicherpunkt). Der Bootstrap speichert nach jedem Block (`data_processed/modellauswahl/archiv/a1diag/boot/boot_W*.rds`); ein erneuter Aufruf mit größerem `A1D_BOOT_B` rechnet nur die fehlenden Replikationen mit den passenden Seeds.

**Seeds:** Bootstrap 20261130 + 100000·Welle + r; simulationsbasierte Residuen 30000/40000 + 100·Welle + Variante; Simulationsabgleich 1000–4000 + Welle. Alle Ergebnisse hängen nicht von der Zahl der Rechenkerne ab.

### 10.2 Erzeugte Dateien

- **Abbildungen** (`results/modellauswahl/figures/`): `fig30_a1_bootstrap_dispersion_40_59.png`, `fig31_a1_bootstrap_dispersion_alle.png`, `fig32_a1_simres_qq.png`, `fig33_a1_simres_vorhersage_alter.png`, `fig34_a1_kreisfaktor_einfluss.png`.
- **Tabellen** (`results/modellauswahl/tables/`, Präfix `a1diag_`): `reproduktion`, `konvergenz`, `theta_profil`, `gerundet`, `simcheck`, `dispersion_beob`, `simres_tests`, `simres_rundung`, `simres_ausreisser`, `boot_fits`, `boot_dispersion`, `boot_kennzahlen`, `boot_modellebene`, `boot_residkorrelation`, `boot_pilot_vergleich`, `kreisfaktor_loao`, `info_verteilung`.
- **Kompakte Objekte** (`data_processed/modellauswahl/archiv/a1diag/`): `a1_fits.rds`, `simres_residuals.rds`, `loao.rds`, `boot/boot_W1.rds` … `boot_W8.rds`, `boot_pilot/` (Pilotlauf, nur zum Reproduzierbarkeitsvergleich). `a1_fits.rds` und `simres_residuals.rds` enthalten die Fallzahlen je Kreis × Altersgruppe × Welle (wie das per `.gitignore` ausgeschlossene `covid_wave_kreis.rds`); ob sie ins Repo sollen, entscheidet die Gruppe.

### 10.3 Paketversionen

R 4.5.1 (aarch64-apple-darwin20) · glmmTMB 1.1.15.2 (Hinweis beim Laden: „unter R 4.5.2 erstellt“, ohne erkennbare Folgen) · TMB 1.9.25 · Matrix 1.7-3 · data.table 1.17.8 · ggplot2 4.0.1 · patchwork 1.3.2 · ragg 1.5.2 · scales 1.4.0 · parallel (Basis-R, `mclapply`). **DHARMa: nicht installiert.**

### 10.4 KI-Unterstützung (Dokumentation nach den LMU-Hinweisen)

- **Werkzeug:** Claude (Anthropic), Modell Claude Opus 5.5, in der Claude-Code-Desktop-App, am 30.11.2026. Codex (OpenAI) wurde für die redaktionelle Einarbeitung der Review-Hinweise und die Aktualisierung von Folie 07 eingesetzt.
- **Umfang der Unterstützung:** Lesen der vorhandenen Skripte und Berichte; Entwurf und Programmierung der Skripte `26_a1_diag_00` bis `05`; Ausführen der Rechnungen; Entwurf der Abbildungen und dieses Berichts einschließlich der Interpretation und des Folienvorschlags.
- **Datenverarbeitung:** Alle Rechnungen liefen **lokal** in R auf dem Projektrechner. Die Rohdatendateien wurden nicht an den KI-Dienst übertragen. Im Arbeitsverlauf hat der KI-Assistent jedoch **aggregierte Ausgaben** der lokalen Rechnungen gelesen (Modellparameter, Kennzahlen, Teststatistiken, Bootstrap-Zusammenfassungen) und für die auffälligen Beobachtungen auch die gemeldeten Fallzahlen einzelner Kreise × Altersgruppe × Welle mit Kreisnamen (öffentliche, aggregierte RKI-Daten). Ob das mit den Projektvorgaben vereinbar ist, sollte die Gruppe prüfen.
- **Verantwortung:** Die Rückmeldungen aus der unabhängigen Prüfung sind in dieser Fassung eingearbeitet. Die fachliche Bewertung und die Modellentscheidung liegen bei der Projektgruppe. Die Analysen sind in den genannten Skripten dokumentiert.

---

## 11. Modellgüte und Modelldiagnostik in Folie 07

Die Heatmap zeigt die beobachtete bedingte Pearson-Dispersion mit einer deskriptiven Farbskala um 1. Die Beurteilung der Dispersion erfolgt anhand der wellenspezifischen Bootstrap-Referenzintervalle von A1. [Folienquelle](../../../results/Zwischenpräsentation/Modellierung/07_Modelldiagnostik.qmd)

- **Dispersion bei 40–59.** Die Werte von 0,31 bis 0,56 liegen in allen acht Wellen im jeweiligen 95-%-Bootstrap-Referenzintervall. Der hohe Informationsanteil dieser Altersgruppe am Kreis-Faktor erklärt die niedrigen bedingten Werte unter A1. [Bootstrap-Referenz in Abbildung 1](../../../results/modellauswahl/archiv/figures/fig30_a1_bootstrap_dispersion_40_59.png)
- **Residualkorrelation innerhalb eines Kreises.** In W2 korrelieren die bedingten Pearson-Residuen der Gruppen 0–5 und 6–17 mit 0,71. Das 95-%-Simulationsreferenzintervall von A1 reicht ungefähr von −0,12 bis 0,09. Moran's I beschreibt räumliche Restautokorrelation zwischen Kreisen. [Residualkorrelationen](../../../results/modellauswahl/archiv/tables/a1diag_boot_residkorrelation.csv)
- **Diskussionsfrage.** Beeinflusst diese Residualkorrelation den Wald-Test Kreistyp × Alter? Für Rang 2 ist zu prüfen, ob es die Korrelationen anhand seiner eigenen Simulationsreferenz besser reproduziert.
