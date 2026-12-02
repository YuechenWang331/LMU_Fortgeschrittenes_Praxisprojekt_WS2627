# Kovariaten über einen DAG festlegen (Entwurf, 02.12.2026)

Zweck: Die Frage „Welche Merkmale gehören als Adjustierung in A1?“ soll inhaltlich beantwortet werden, nicht über CV oder AIC ([Langfassung des Gesamtberichts, 12.3](archiv/Modellauswahl_Gesamtbericht_langfassung_2026-12-02.md#123-folgerung)). Methode: DAG (Inferenz). **Entwurf zur Diskussion in der Gruppe und mit Finn**, noch keine Entscheidung, und es wurde nichts neu gerechnet.

## 1. Zuerst: Was soll geschätzt werden?

Die Wahl der Kovariaten hängt davon ab, welche Größe wir meinen. Es gibt zwei Möglichkeiten:

| | Frage | Adjustiert für |
|---|---|---|
| **A, Gesamtassoziation** | Wie unterscheidet sich die Inzidenz zwischen den Kreistypen **innerhalb desselben Bundeslands**, einschließlich dessen, was über Altersstruktur, soziale Lage usw. läuft? | nur Bundesland |
| **B, nach Strukturmerkmalen** | Wie unterscheidet sie sich, wenn die Kreise **gleiche** Altersstruktur, soziale Lage und Tourismus hätten? | Bundesland + SGB-II, 65+, Tourismus |

Die Hauptfragestellung (Protokoll 29.10.2026) fragt nach dem Zusammenhang mit dem **Urbanisierungsgrad**. Das ist zunächst A. B beantwortet eine engere Frage (kontrollierter direkter Effekt) und braucht stärkere Annahmen.

## 2. Der DAG

```mermaid
flowchart LR
  BL["Bundesland<br/>(Landespolitik, Maßnahmen, Ost/West)"]
  KT["Kreistyp<br/>(Dichte, Stadtanteil)"]
  M1["Altersstruktur<br/>(65+, Kinderanteil)"]
  M2["soziale Lage<br/>(SGB-II, Arbeitslose, Ausländer)"]
  M3["Mobilität / Zentralität<br/>(Pendler, Tourismus)"]
  M4["Infrastruktur<br/>(Kita, Pflegeheim, öff. Dienst)"]
  U["nicht gemessen: Testverhalten, Impfquote,<br/>Haushaltsgröße, Einkommen, Grenznähe"]
  Y["gemeldete Inzidenz<br/>(Kreis × Altersgruppe × Welle)"]
  BL --> KT
  BL --> Y
  KT --> M1 & M2 & M3 & M4
  M1 & M2 & M3 & M4 --> Y
  KT --> Y
  KT -.-> U
  BL -.-> U
  U -.-> Y
```

Pfeile sind **Annahmen**, keine Ergebnisse. Strichpunktiert: nicht gemessen.

Kernpunkt: Fast alle Strukturmerkmale liegen **zwischen** Kreistyp und Inzidenz. Dünn besiedelte Kreise haben wegen langfristiger Wanderung eine ältere Bevölkerung, in Großstädten leben mehr Menschen mit Sozialleistungen, Pendler und Touristen gibt es dort, wo Zentren sind. Der Kreistyp ist eine stabile Raumeinteilung (BBSR), die Merkmale sind Folgen davon. Als **Confounder** (gemeinsame Ursache von Kreistyp und Inzidenz) bleibt in den Daten praktisch nur das Bundesland: 48 % der östlichen, aber nur 20 % der westlichen Kreise sind dünn besiedelt, und die Länder unterscheiden sich in Maßnahmen und Testregeln.

## 3. Einordnung der Merkmale

| Merkmal(e) | Rolle im DAG | Vorschlag |
|---|---|---|
| **Bundesland** | Confounder | **adjustieren** (wie bisher) |
| Dichte, Fläche (Stadtanteil) | Teil der **Definition** des Kreistyps | nicht adjustieren (|ρ| ≈ 0,8 mit Kreistyp, bereits im Bericht, 7.3) |
| Altersstruktur (Anteil 65+, 0–5, …) | Mediator | nur in B |
| soziale Lage (SGB-II, Grundsicherung, Arbeitslose, Langzeit, Hilfe zum Lebensunterhalt) | Mediator | SGB-II nur in B; übrige nicht |
| Ausländeranteil, Schutzsuchende, Asylbewerberleistungen | Mediator, zeitlich instabil (Asyl ρ 2020/2023 = 0,455) | nicht verwenden |
| Tourismus (Übernachtungen, Betriebe), Pendler | Mediator (Mobilität); Pendler nur 2021–2023, Gemeindeebene | Tourismus nur in B; Pendler nicht |
| Kita, Pflegeheim, öffentlicher Dienst | Infrastruktur, Folge von Größe und Zentralität; Pflege nur 2021/2023, ÖD in 4 Ländern NA | nicht verwenden |
| Schule | Bildung nach Schulort, nicht Wohnort | nicht verwenden |
| Testverhalten, Impfquote, Haushaltsgröße, Einkommen, Grenznähe | **nicht gemessen** | nur als Einschränkung nennen |

Die Zuordnung „Mediator“ ist eine fachliche Annahme. Es gibt keine zeitliche Ordnung zwischen Kreistyp und Merkmalen, weil beide querschnittlich vorliegen. Wer anderer Meinung ist, muss ein Merkmal begründet als Confounder einstufen (dann gehört es in A).

## 4. Was dafür und dagegen spricht

**Für A als Hauptspezifikation**
- Sie passt zur Fragestellung („Zusammenhang mit Urbanisierung“).
- Sie vermeidet Überadjustierung: Wer für Altersstruktur und soziale Lage adjustiert, nimmt dem Kreistyp einen Teil des Effekts, den wir messen wollen.
- Sie ist kleiner: 133 statt 154 feste Koeffizienten je Welle (7 Achsenabschnitte + 21 Kreistyp + 105 Bundesland).

**Dagegen**
- Dass die drei Merkmale in A1 stehen, ist bisher nicht begründet, aber die bisherigen Ergebnisse und die Folien beruhen darauf. Ein Wechsel ändert die Zahlen.
- Bei B stehen auch SGB-II, 65+ und Tourismus nicht über jeden Zweifel (Mittel 2020–2023 enthält Pandemiejahre).

## 5. Wie stark hängt das Ergebnis davon ab?

| Beleg | Aus |
|---|---|
| IRR $k_3$ gegen Großstadt ($k_0$) im Lehrbeispiel: nur Kreistyp 1,18 → + Bundesland 1,15 → + 3 Kovariaten 1,08 | Langfassung des Gesamtberichts, Abschnitt 9, Schritt 4 |
| m1: Kreistyp-Koeffizienten **ohne** die 3 Kovariaten (nur Kreistyp + Bundesland) gegen **mit**: r = 0,49; signifikant 60 gegen 54 von 168 | Langfassung des Gesamtberichts, 12.2 (S0 gegen S1); Tabelle `results/modellauswahl/archiv/tables/cv_kt_sensitivity.csv` |

Es lohnt sich also, beide Spezifikationen zu zeigen. Die Zahl der signifikanten Koeffizienten ändert sich wenig, **die Höhe der Effekte** schon.

## 6. Vorschlag

1. **Hauptmodell A1 (A):** Kreistyp × Altersgruppe + Bundesland × Altersgruppe + zufälliger Achsenabschnitt je Kreis, θ je Altersgruppe.
2. **Sensitivität (B):** dasselbe mit SGB-II, 65+, Tourismus. Berichtet als „Wie viel bleibt von den Unterschieden übrig, wenn Kreise in diesen Merkmalen gleich wären?“, ausdrücklich nicht als kausaler Effekt.
3. **Einschränkung nennen:** nicht gemessene Merkmale (Testverhalten, Impfquote, Haushaltsgröße, Einkommen, Grenznähe), die Daten sind ökologisch und beobachtend.
4. Skript 22 dazu: `FIXED` ohne `grp:(z_sgb2 + z_p65 + z_ltour)` für A, mit für B. Laufzeit je Spezifikation etwa 1–2 Minuten.

## 7. Fragen an die Gruppe und an Finn

1. Ist A die gewünschte Größe (Gesamtassoziation mit Urbanisierung) oder B (bereinigt um Strukturmerkmale)?
2. Stimmt die Einordnung von Altersstruktur und sozialer Lage als Folge des Kreistyps, oder wird eines davon als Confounder gesehen?
3. Reichen Werte 2020–2023 oder sollen wir die Strukturmerkmale von 2019 nachladen?
4. Sollen Impfquoten nach Kreis (für W4–W8 relevant) nachgeladen werden, oder bleibt es bei der Einschränkung?
