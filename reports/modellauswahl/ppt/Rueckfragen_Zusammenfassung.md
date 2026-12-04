# Rückfragen – Zusammenfassung (Frage & Antwort)

Zusammenfassung der Vorbereitung auf mögliche Rückfragen zum Modellteil (A1).
Hinweis: Zahlen (400 Kreise, Moran's I, σ, θ usw.) vor der Präsentation an den echten Ergebnissen prüfen. Ergänzend zu `Rueckfragen.md`.

---

## 1. Allgemeine Fragen zur Modellierung

| Frage | Kurzantwort |
|---|---|
| **Implizite Annahmen in der Datenaufbereitung?** | Jede Bereinigung/Transformation enthält Annahmen: Ausreißer sind Fehler, Kategorien sind ähnlich, Schlüssel sind eindeutig, Stichprobe ist repräsentativ, Beobachtungen im selben Kreis sind abhängig (→ Kreis-Intercept). 2–3 konkrete Beispiele aus den eigenen Daten nennen. |
| **Fehlende Werte?** | Erst Anteil, Variablen und Mechanismus klären (MCAR / MAR / MNAR). Complete-Case bei MCAR, multiple Imputation bei MAR, Sensitivitätsanalyse bei MNAR. MCAR/MAR lässt sich nicht sicher testen. |
| **Passt das Modell zu 100 %?** | Nein, nie. Problematisch nur bei systematischen Abweichungen. Prüfen: Residuen, QQ-Plot, Posterior-/Prediction-Checks, einflussreiche Beobachtungen, AIC/BIC, Robustheit, Cross-Validation. |
| **Zusätzliche Variablen?** | Möglich (Transformationen, Interaktionen, abgeleitete Größen), aber fachlich begründet. Risiken: Overfitting, Kollinearität, Data Snooping. Ehrlich sagen, dass Vollständigkeit nicht garantiert ist. |
| **Variablenselektion?** | Hängt vom Ziel ab: Inferenz → theoriegeleitet; Prognose → Regularisierung/CV. Beachten: VIF, kein Stepwise, Hierarchieprinzip, Stabilität, Confounder immer behalten. |

**Antwortschema:** Annahme → Prüfung → Konsequenz → nächster Schritt.

---

## 2. Die drei offenen Fragen (Folie „Offene Fragen“)

### 2.1 Strukturmerkmale: Confounder oder Mediator?
- Entscheidung ist inhaltlich (DAG), nicht statistisch.
- Confounder → ins Hauptmodell. Mediator → Adjustierung nimmt dem Kreistyp einen Teil seines Effekts (Overadjustment).
- Einordnung: überwiegend Folgen des Kreistyps (Mediator-Verdacht), aber auch Confounder-Anteile möglich → Sensitivitätsanalyse mit und ohne.

> „Die Einordnung ist eine inhaltliche Annahme. Als Robustheitscheck rechnen wir zusätzlich ein Modell ohne diese Variablen und vergleichen die Schätzer.“

Mögliche Nachfragen: Multikollinearität (VIF), ökologischer Fehlschluss (Aussagen gelten für Kreise, nicht für Individuen).

### 2.2 Wellen: acht getrennte Modelle oder Unterschiede testen?
- Getrennte Modelle: einfach, flexibel, aber kein formaler Test der Unterschiede; Abhängigkeit über die Zeit (gleiche Kreise) wird ignoriert.
- Besser für Tests: gemeinsames Modell mit Interaktion Exposition × Welle, globaler Test (LR/Wald), Random Intercept pro Kreis.
- Multiples Testen: globaler Test statt acht Einzeltests, Holm/Bonferroni, Effektgrößen mit KI.

> „Für die deskriptive Fragestellung genügen getrennte Modelle. Für Aussagen über Unterschiede bräuchten wir ein gemeinsames Modell mit Interaktion. Das wäre der nächste Schritt.“

### 2.3 Raum: Reicht der Kreis-Intercept, wenn die Residuen räumlich korreliert sind?
- Moran's I 0,05–0,21 = schwach bis moderat positive räumliche Autokorrelation.
- Folge: Standardfehler eher zu klein (KI zu schmal), Punktschätzer meist wenig verzerrt.
- Kreis-Intercept fängt zeitkonstante Kreisunterschiede ab, aber **keine Nachbarschaft**.
- Erweiterungen: Bundesland-Effekt, CAR/ICAR, SAR/SEM, Splines auf Koordinaten, robuste Standardfehler.
- Als Limitation ausweisen. Nachbarschaftsmatrix und Signifikanz (Permutationstest) nennen können.

> „Der Kreis-Intercept fängt zeitkonstante Unterschiede ab, aber keine Nachbarschaftsstruktur. Die verbleibende Korrelation ist schwach bis moderat. Wir weisen das als Limitation aus.“

**Formulierung auf Folie/Sprechtext (neu):** „Reicht der Kreis-Intercept, wenn die Residuen räumlich korreliert sind?“ (statt „obwohl“; „wenn“ ist neutraler und klingt nicht defensiv).

---

## 3. Variablenauswahl

### Warum nicht die anderen Variablen?

**Kurzfassung (2–3 Sätze):**
> Wir haben aus jedem Themenbereich die Variable genommen, die am direktesten erklärt, was wir erwarten. Die anderen Variablen messen größtenteils dasselbe, sind nur absolute Zahlen, die vor allem die Kreisgröße abbilden, oder haben fehlende Werte. Außerdem wollten wir das Modell einfach und gut verständlich halten.

Fünf Gründe: (1) Redundanz/Multikollinearität, (2) absolute Zahlen statt Anteile (messen Kreisgröße), (3) inhaltliche Relevanz, (4) Datenverfügbarkeit/Qualität, (5) Sparsamkeit.
Konkretes Beispiel nennen, z. B. Altenquotient statt Durchschnittsalter. Nur sagen, dass VIF/Korrelationen geprüft wurden, wenn es stimmt.

Weitere Nachfragen: Lasso (eher Prognose, mögliche Erweiterung), Subjektivität (theoriegeleitet ist Absicht; „schrittweise Aufnahme“ ≠ automatische Stepwise-Regression), fehlender Confounder (Limitation, Sensitivitätsanalyse).

### Warum Kreistyp und nicht Location Type?
| | Kreistyp (`KTU2023`) | Location Type (`RLK2023`) |
|---|---|---|
| Misst | Siedlungsstruktur: Dichte, Urbanität | Lage/Zentralität: Erreichbarkeit |
| Klassen | Kreisfreie Großstadt, städtischer Kreis, ländlicher Kreis mit Verdichtungsansätzen, dünn besiedelter ländlicher Kreis | sehr zentral, zentral, peripher, sehr peripher |

> „Kreistyp bildet Dichte und Urbanität direkt ab, das ist der plausible Mechanismus für die Ausbreitung. Der Location Type misst Lage und Erreichbarkeit, überschneidet sich stark mit dem Kreistyp und würde bei gleichzeitiger Aufnahme Multikollinearität erzeugen.“

Belege: in `results/locationtype_comparison` ist die Rangfolge der Location Types in den relativen Raten nicht einheitlich; die Lage ist „nicht automatisch alleiniger Treiber“. Idee: Kreuztabelle Kreistyp × Location Type (Cramér's V) berechnen und als Zahl nennen. Als Sensitivität: Location Type statt Kreistyp einsetzen.

---

## 4. Modellbestandteile (Folien zu A1)

Modell (je Welle): `cases ~ grp + grp:kt + grp:state + grp:(z_sgb2 + z_p65 + z_ltour) + (1 | ags) + offset(log pop)`; NB2 mit θ je Altersgruppe.

### σ (Kreis-Intercept)
- σ ist die **Standardabweichung** des Kreis-Intercepts auf der Log-Skala, **kein Standardfehler**.
- „≈ x % Abweichung“ = exp(σ) − 1 (W1: σ = 0,42 → ≈ 52 %; W5: σ = 0,08 → ≈ 8 %): ein typischer Kreis (±1 σ) weicht so stark vom durchschnittlichen Kreis ab.
- **Pro Welle ein σ, für alle Altersgruppen gemeinsam** (`(1 | ags)`): Ein Kreis weicht in allen Altersgruppen gleich ab. Das ist eine Vereinfachung.
- Wichtig für die Abhängigkeit: Die sieben Altersgruppen eines Kreises sind nicht unabhängig.

### θ je Altersgruppe (NB-Dispersion)
- θₐ ist etwas anderes als σ: Es beschreibt die **Streuung der Zählwerte** innerhalb von Kreis und Altersgruppe: Var = μ + μ²/θ. Kleineres θ = mehr Überdispersion.
- Bei gemeinsamem θ ist die Dispersion bei 0–5 und 80+ zu hoch (Konfidenzintervalle zu schmal), bei 40–59 zu niedrig. Mit θₐ liegt sie überall bei ca. 0,8–1,08 (außer 40–59).
- Beispiel μ = 1000 (W5): 0–5 ±16,7 %, 80+ ±11,7 %, 40–59 ±3,3 %.

### Koeffizienten je Altersgruppe
| Koeffizient | Bedeutung | Anzahl je Welle |
|---|---|---|
| **β₀ₐ** | Basisniveau (Intercept) der Altersgruppe; exp(β₀ₐ) = Inzidenz im Referenz-Kreis (Großstadt, mittlere Strukturmerkmale) | 7 |
| **β₁ₐ** | Kreistyp-Effekt (= Interaktion Altersgruppe × Kreistyp, `grp:kt`) | 3 × 7 = 21 (4 Kreistypen − 1 Referenz) |
| **β₂ₐ** | Bundesland-Effekt (`grp:state`) | (Bundesländer − 1) × 7 |
| **β₃ₐ** | Strukturmerkmale (SGB-II, 65+, Tourismus; z-standardisiert) | 3 × 7 = 21 |
| **θₐ** | NB-Dispersion | 7 |
| **σ** | Kreis-Intercept, gemeinsam für alle Altersgruppen | 1 |

- β₀ₐ bestimmt das **Niveau**, β₁ₐ–β₃ₐ bestimmen die **Verschiebung** (multiplikativ, wegen Log-Link: exp(β) = Verhältnis), θₐ nur die **Unsicherheit**.
- Alle weiteren Vergleiche laufen **innerhalb** einer Altersgruppe (Altersstruktur ≠ Kreiseffekt).
- Kontrolle der Zahl 21: `results/modellauswahl/tables/main_kt_coef.csv` enthält je Welle `T2, T3, T4` × 7 Altersgruppen.
- `Strukturmerkmale_i` ist ein **Vektor aus 3 Zahlen** (z_sgb2, z_p65, z_ltour) pro Kreis; β₃ₐᵀ · Strukturmerkmale_i ist das Skalarprodukt (eine Zahl).

### „Aber 0–5-Jährige haben keinen Anteil 65+“
- Anteil 65+ ist ein **Merkmal des Kreises**, nicht der Altersgruppe → **Kontexteffekt**.
- Frage für 0–5: Unterscheidet sich die Inzidenz der Kleinkinder zwischen eher jungen und eher alten Kreisen?
- Mögliche Gründe (teils spekulativ): ländlich/Demografie, Kontakte zwischen Generationen, Test- und Meldeverhalten, Korrelation mit anderen Strukturfaktoren. Keine kausale Aussage über die Älteren selbst.
- Als Limitation nennen: Koeffizienten von Kontextvariablen sind schwerer zu deuten.

---

## 5. Hinweise zur Präsentation
- Offene Fragen sind keine Schwäche: Begründen („bewusste Entscheidung, weil …“), Limitation nennen, Erweiterung anbieten.
- Das Projekt bleibt auf Bachelor-Niveau: A1 = Random Intercept; keine neuen fortgeschrittenen Analysen.
- Unsichere Angaben (400 Kreise, Anzahl Bundesländer, genaue Koeffizienten) vor der Präsentation an den Daten prüfen.
