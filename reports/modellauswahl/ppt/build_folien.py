#!/usr/bin/env python3
"""Erzeugt A1_Modellfolien.html (Modellteil der Zwischenpräsentation).

Alle Zahlen kommen aus results/modellauswahl/tables/ (main_kt_coef.csv, main_tests.csv,
main_dispersion.csv, urban_kreistyp_wave_age.csv, poisson_nb2_m1_*.csv, a1_ohne_strukturmerkmale_*.csv, a1_aufbau_nur_kreistyp_kt_coef.csv).
Aufruf (aus dem Repo-Wurzelordner):  python3 reports/modellauswahl/ppt/build_folien.py
Die Folien nutzen nur Text/SVG, keine externen Dateien.

Im Gruppen-Deck stehen die Modellfolien in results/Zwischenpräsentation/Modell_A1/modell_a1.qmd
(per include in Zwischenpräsentation_final_neu.qmd eingebunden, Stil: Modell_A1/modell_a1.css)
und werden dort von Hand gepflegt. Dieses Skript ändert das Gruppen-Deck nicht.
"""
import csv, math, statistics
from pathlib import Path

HERE = Path(__file__).resolve().parent
TAB = HERE.parents[2] / "results" / "modellauswahl" / "tables"
rd = lambda f: list(csv.DictReader(open(TAB / f, encoding="utf-8")))

AGES = ["0-5", "6-17", "18-39", "40-59", "60-69", "70-79", "80+"]
AGE_LBL = {a: a.replace("-", "–") for a in AGES}
WAVES = [f"W{i}" for i in range(1, 9)]
BLUE, ORANGE, TEAL, INK = "#246e79", "#c38b44", "#246e79", "#18323c"


def de(x, d=2):
    return f"{x:.{d}f}".replace(".", ",")


def pfmt(p):
    if p < 0.001:
        return "&lt;0,001"
    return de(p, 3) if p < 0.1 else de(p, 2)


# ------------------------------------------------------------------ Daten
kt = {(r["wave"], r["grp"], r["term"]): r for r in rd("main_kt_coef.csv")}
tests = {r["wave"]: r for r in rd("main_tests.csv") if r["test"] == "alle Typen"}
disp = {(r["wave"], r["grp"]): r for r in rd("main_dispersion.csv")}
urb = {(r["kreistyp"][0], r["phase"], r["grp"]): float(r["cuminc"]) for r in rd("urban_kreistyp_wave_age.csv")}
dsum = {r["family"]: r for r in rd("poisson_nb2_m1_dispersion_summary.csv")}
se_ratio = statistics.median(float(r["se_ratio_nb2_over_poisson"]) for r in rd("poisson_nb2_m1_kreistyp_se.csv"))

crude_w5 = {a: urb[("4", "W5", a)] / urb[("1", "W5", a)] for a in AGES}
a1_w5 = {a: kt[("W5", a, "T4")] for a in AGES}
cum_t1_w5 = {a: urb[("1", "W5", a)] for a in AGES}
theta_w5 = {a: float(disp[("W5", a)]["theta"]) for a in AGES}
sigma = {w: float(disp[(w, "0-5")]["sd_kreis"]) for w in WAVES}
oc = {(r["wave"], r["grp"], r["term"]): r for r in rd("a1_ohne_strukturmerkmale_kt_coef.csv")}   # + Bundesland
ok = {(r["wave"], r["grp"], r["term"]): r for r in rd("a1_aufbau_nur_kreistyp_kt_coef.csv")}      # nur Kreistyp
zl = {r["merkmale"]: float(r["irr"]) for r in rd("a1_kovariaten_zerlegung_w6.csv")}                # W6, 0-5, k3: Merkmale einzeln hinzugefügt
ot = {r["wave"]: r for r in rd("a1_ohne_strukturmerkmale_tests.csv")}
vg = rd("a1_ohne_strukturmerkmale_vergleich.csv")
_x = [float(r["est"]) for r in vg]; _y = [float(r["est_a1"]) for r in vg]
_mx, _my = sum(_x) / len(_x), sum(_y) / len(_y)
r_ohne = sum((a - _mx) * (b - _my) for a, b in zip(_x, _y)) / math.sqrt(sum((a - _mx) ** 2 for a in _x) * sum((b - _my) ** 2 for b in _y))
sig_ohne = sum(r["sig_ohne"] == "TRUE" for r in vg)
sig_a1 = sum(r["sig_a1"] == "TRUE" for r in vg)
pois_med, nb2_med = float(dsum["Poisson"]["median"]), float(dsum["NB2"]["median"])

# Haupttest: signifikant nach Holm (5 %); "knapp" = nach Holm signifikant, nach Bonferroni nicht
holm = {w: float(tests[w]["p_holm_LR"]) for w in WAVES}
bonf = {w: min(1.0, 8 * float(tests[w]["p_LR"])) for w in WAVES}
sig_w = [w for w in WAVES if holm[w] < 0.05]
nsig_w = [w for w in WAVES if holm[w] >= 0.05]
knapp_w = [w for w in sig_w if bonf[w] >= 0.05]


def wlist(ws):
    """['W2','W3','W4','W5','W6','W8'] -> 'W2–W6 und W8'"""
    n = [int(w[1:]) for w in ws]
    runs, s = [], n[0]
    for a, b in zip(n, n[1:] + [None]):
        if b != a + 1:
            runs.append(f"W{s}" if s == a else f"W{s}–W{a}")
            s = b
    return runs[0] if len(runs) == 1 else ", ".join(runs[:-1]) + " und " + runs[-1]


# k3-Effekte, die in A1 UND ohne Strukturmerkmale signifikant sind, in derselben Richtung.
# Der Satz auf der Ergebnisfolie ist von Hand formuliert; die asserts prüfen ihn bei jedem Neubau.
_sig = lambda r: float(r["lo"]) > 1 or float(r["hi"]) < 1
robust = {(w, a): ("Land" if float(kt[(w, a, "T4")]["irr"]) > 1 else "Großstadt") for w in WAVES for a in AGES
          if _sig(kt[(w, a, "T4")]) and _sig(oc[(w, a, "T4")])
          and (float(kt[(w, a, "T4")]["irr"]) > 1) == (float(oc[(w, a, "T4")]["irr"]) > 1)}
assert all(robust.get((w, "0-5")) == "Großstadt" for w in ("W1", "W6", "W8")), "Satz 0–5 Jahre prüfen"
assert all(robust.get(("W5", a)) == "Land" for a in AGES[1:]), "Satz W5 prüfen"
assert robust.get(("W3", "80+")) == "Land" and all(
    1.25 <= float(d[("W3", "80+", "T4")]["irr"]) <= 1.35 for d in (kt, oc)), "Satz 80+ W3 prüfen"
irr_a1 = [float(kt[(w, a, "T4")]["irr"]) for w in WAVES for a in AGES]

# ------------------------------------------------------------------ Bausteine
STEPS = ["Offset", "NB2", "Altersgruppe", "Kreistyp × Alter", "Bundesland", "Strukturmerkmale", "Kreis-Intercept", "θ je Altersgruppe"]
NUM = "①②③④⑤⑥⑦⑧"


def stepbar(on):
    """on: Menge der aktuellen Schritte (0-basiert); davor liegende gelten als erledigt."""
    cur = max(on)
    out = []
    for i, s in enumerate(STEPS):
        cls = "on" if i in on else ("done" if i < cur else "")
        out.append(f'<span class="{cls}">{NUM[i]} {s}</span>')
    return '<div class="steps">' + "".join(out) + "</div>"


def slide(label, title, sub, body, source=""):
    """title: kurzer Titel wie im Gruppen-Deck; sub: Kernaussage als graue Unterzeile."""
    return (label, title, sub, body, source)


def html_slide(label, title, sub, body, source):
    """Folie für das eigenständige A1_Modellfolien.html."""
    src = ""  # Quellen stehen nicht mehr auf den Folien, sondern in Rueckfragen.md ("Zahlen auf den Folien")
    return f"""<section><header><span>{label}</span><span class="ctr"></span></header>
<h1>{title}</h1>
{f'<p class="sub">{sub}</p>' + chr(10) if sub else ""}{body}
{src}</section>"""


def bar(label, pct, val, color):
    return (f'<div class="bar"><span>{label}</span><div class="track"><i style="width:{pct:.1f}%;background:{color}"></i></div>'
            f"<b>{val}</b></div>")


def dotchart(cur, prev=None):
    """Punktdiagramm k3 ÷ k0 je Altersgruppe, W5. cur: gefüllt mit 95-%-KI; prev (optional): hohl, vorheriges Modell."""
    W, H, L, R, T, B = 660, 350, 80, 24, 22, 52
    x0, x1 = 0.8, 1.3
    X = lambda v: L + (v - x0) / (x1 - x0) * (W - L - R)
    rowh = (H - T - B) / len(AGES)
    s = [f'<svg viewBox="0 0 {W} {H}" role="img" aria-label="Kreistyp k3 gegenüber Großstadt k0 je Altersgruppe in W5">']
    for v in (0.8, 0.9, 1.0, 1.1, 1.2, 1.3):
        s.append(f'<line x1="{X(v):.1f}" x2="{X(v):.1f}" y1="{T}" y2="{H-B}" stroke="{"#18323c" if v==1.0 else "#dce5e7"}" '
                 f'stroke-width="{2 if v==1.0 else 1}"/>')
        s.append(f'<text x="{X(v):.1f}" y="{H-B+20}" text-anchor="middle" font-size="17" fill="#52717a">{de(v,1)}</text>')
    s.append(f'<text x="{(L+W-R)/2:.0f}" y="{H-8}" text-anchor="middle" font-size="17" fill="#52717a">k<tspan baseline-shift="sub" font-size="13">3</tspan> (dünn besiedelt) ÷ k<tspan baseline-shift="sub" font-size="13">0</tspan> (Großstadt)</text>')
    s.append(f'<text x="{X(0.81):.0f}" y="{T-6}" font-size="16" fill="{ORANGE}">← Großstadt höher</text>')
    s.append(f'<text x="{X(1.29):.0f}" y="{T-6}" text-anchor="end" font-size="16" fill="{BLUE}">Land höher →</text>')
    for k, a in enumerate(AGES):
        y = T + rowh * (k + 0.5)
        s.append(f'<text x="{L-12}" y="{y+5:.0f}" text-anchor="end" font-size="19" font-weight="700">{AGE_LBL[a]}</text>')
        r = cur[a]
        irr, lo, hi = float(r["irr"]), float(r["lo"]), float(r["hi"])
        col = BLUE if irr >= 1 else ORANGE
        if prev:
            c = float(prev[a]["irr"])
            s.append(f'<line x1="{X(c):.1f}" x2="{X(irr)-8*(1 if irr>c else -1):.1f}" y1="{y:.1f}" y2="{y:.1f}" stroke="#9fb3ba" stroke-width="1.5" stroke-dasharray="4 3"/>')
            s.append(f'<circle cx="{X(c):.1f}" cy="{y:.1f}" r="8" fill="#fff" stroke="#7f98a0" stroke-width="2.5"/>')
        s.append(f'<line x1="{X(lo):.1f}" x2="{X(hi):.1f}" y1="{y:.1f}" y2="{y:.1f}" stroke="{col}" stroke-width="3"/>')
        s.append(f'<circle cx="{X(irr):.1f}" cy="{y:.1f}" r="8" fill="{col}"/>')
    s.append("</svg>")
    return "".join(s)


def _arrow(x1, y1, x2, y2, col, mid, dash=False, w=4):
    d = ' stroke-dasharray="9 6"' if dash else ""
    return (f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{col}" stroke-width="{w}"{d} marker-end="url(#{mid})"/>')


def _markers(spec):
    return "<defs>" + "".join(
        f'<marker id="{i}" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse">'
        f'<path d="M0,0 L10,5 L0,10 z" fill="{c}"/></marker>' for i, c in spec) + "</defs>"


def _box(x, y, w, h, fill, stroke, lines):
    out = [f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="{fill}" stroke="{stroke}" stroke-width="3"/>']
    n = len(lines)
    for k, (t, fs, bold) in enumerate(lines):
        yy = y + h / 2 + (k - (n - 1) / 2) * 24 + fs * 0.35
        out.append(f'<text x="{x + w / 2}" y="{yy:.0f}" text-anchor="middle" font-size="{fs}" font-weight="{700 if bold else 400}">{t}</text>')
    return "".join(out)


def dag_bundesland():
    """Bundesland als Confounder: Bundesland -> Kreistyp, Bundesland -> Inzidenz, Kreistyp -> Inzidenz (gesucht)."""
    G = "#7f98a0"
    s = [f'<svg viewBox="0 0 720 270" role="img" aria-label="Bundesland beeinflusst Kreistyp und Inzidenz">', _markers([("mo", ORANGE), ("mg", G)])]
    s.append(_arrow(300, 76, 160, 184, ORANGE, "mo"))
    s.append(_arrow(420, 76, 560, 184, ORANGE, "mo"))
    s.append(_arrow(206, 222, 514, 222, G, "mg", dash=True))
    s.append(_box(250, 8, 220, 66, "#faf5eb", ORANGE, [("Bundesland", 26, True)]))
    s.append(_box(8, 190, 196, 64, "#edf4f4", TEAL, [("Kreistyp", 26, True)]))
    s.append(_box(516, 190, 196, 64, "#edf4f4", TEAL, [("Inzidenz", 26, True)]))
    s.append('<text x="214" y="102" text-anchor="end" font-size="17" fill="#8a6128">Siedlungsstruktur:</text>'
             '<text x="214" y="124" text-anchor="end" font-size="17" fill="#8a6128">Ost 48 % dünn besiedelt,</text>'
             '<text x="214" y="146" text-anchor="end" font-size="17" fill="#8a6128">West 20 %</text>')
    s.append('<text x="506" y="108" font-size="17" fill="#8a6128">Maßnahmen,</text><text x="506" y="130" font-size="17" fill="#8a6128">Testregeln</text>')
    s.append(f'<text x="360" y="212" text-anchor="middle" font-size="17" fill="{BLUE}" font-weight="700">gesucht: Kreistyp-Effekt</text>')
    s.append("</svg>")
    return "".join(s)


def dag_struktur():
    """Strukturmerkmale als möglicher Mediator zwischen Kreistyp und Inzidenz."""
    G, P = "#7f98a0", "#7e4f9a"
    s = [f'<svg viewBox="0 0 720 270" role="img" aria-label="Strukturmerkmale als möglicher Mediator zwischen Kreistyp und Inzidenz">', _markers([("mp", P), ("mg2", G)])]
    s.append(_arrow(120, 186, 262, 90, P, "mp"))
    s.append(_arrow(458, 90, 600, 186, P, "mp"))
    s.append(_arrow(206, 222, 514, 222, G, "mg2", dash=True))
    s.append(_box(226, 8, 268, 80, "#f3edf7", P, [("Strukturmerkmale", 24, True), ("SGB-II · Anteil 65+ · Tourismus", 16, False)]))
    s.append(_box(8, 190, 196, 64, "#edf4f4", TEAL, [("Kreistyp", 26, True)]))
    s.append(_box(516, 190, 196, 64, "#edf4f4", TEAL, [("Inzidenz", 26, True)]))
    s.append(f'<text x="116" y="118" text-anchor="end" font-size="17" fill="{P}">Folge des</text><text x="116" y="140" text-anchor="end" font-size="17" fill="{P}">Kreistyps?</text>')
    s.append(f'<text x="604" y="118" font-size="17" fill="{P}">wirken auf die</text><text x="604" y="140" font-size="17" fill="{P}">Inzidenz</text>')
    s.append(f'<text x="360" y="212" text-anchor="middle" font-size="17" fill="{BLUE}" font-weight="700">direkter Kreistyp-Effekt</text>')
    s.append(f'<text x="500" y="30" font-size="18" font-style="italic" fill="{P}" font-weight="700">Mediator?</text>')
    s.append("</svg>")
    return "".join(s)


def sd_curve():
    """Relative Streuung Poisson (1/√μ) gegen NB2 (√(1/μ+1/θ)), θ = 37 (0–5 Jahre, W5)."""
    W, H, L, R, T, B = 600, 330, 62, 38, 20, 54
    th = theta_w5["0-5"]
    X = lambda m: L + (math.log10(m) - 1) / 4 * (W - L - R)
    ymax = 0.36
    Y = lambda v: H - B - v / ymax * (H - T - B)
    s = [f'<svg viewBox="0 0 {W} {H}" role="img" aria-label="Relative Streuung Poisson gegen NB2">']
    for v in (0, 0.1, 0.2, 0.3):
        s.append(f'<line x1="{L}" x2="{W-R}" y1="{Y(v):.1f}" y2="{Y(v):.1f}" stroke="#dce5e7"/>')
        s.append(f'<text x="{L-8}" y="{Y(v)+5:.0f}" text-anchor="end" font-size="17" fill="#52717a">{int(v*100)} %</text>')
    for e in range(1, 6):
        s.append(f'<text x="{X(10**e):.1f}" y="{H-B+22}" text-anchor="middle" font-size="17" fill="#52717a">{10**e:,}'.replace(",", ".") + "</text>")
    s.append(f'<text x="{(L+W-R)/2:.0f}" y="{H-8}" text-anchor="middle" font-size="17" fill="#52717a">erwartete Fälle μ</text>')
    ms = [10 ** (1 + 4 * i / 120) for i in range(121)]
    pois = " ".join(f"{X(m):.1f},{Y(1/math.sqrt(m)):.1f}" for m in ms)
    nb = " ".join(f"{X(m):.1f},{Y(math.sqrt(1/m+1/th)):.1f}" for m in ms)
    s.append(f'<polyline points="{pois}" fill="none" stroke="{ORANGE}" stroke-width="3.5" stroke-dasharray="9 6"/>')
    s.append(f'<polyline points="{nb}" fill="none" stroke="{BLUE}" stroke-width="3.5"/>')
    s.append(f'<text x="{X(120):.0f}" y="{Y(0.24):.0f}" font-size="18" font-weight="700" fill="{ORANGE}">Poisson: 1/√μ</text>')
    s.append(f'<text x="{X(2500):.0f}" y="{Y(0.205):.0f}" font-size="18" font-weight="700" fill="{BLUE}">NB2: √(1/μ + 1/θ)</text>')
    s.append(f'<text x="{X(2500):.0f}" y="{Y(0.205)+22:.0f}" font-size="16" fill="{BLUE}">bleibt bei ≈ {de(100/math.sqrt(th),0)} % (θ = {de(th,0)})</text>')
    s.append("</svg>")
    return "".join(s)


def kreis_svg():
    xs = [70 + 130 * i for i in range(7)]
    s = ['<svg viewBox="0 0 960 250" role="img" aria-label="Ein Kreis-Intercept wirkt auf alle sieben Altersgruppen">']
    for x in xs:
        s.append(f'<line x1="480" y1="84" x2="{x}" y2="150" stroke="{TEAL}" stroke-width="2.4"/>')
    s.append(f'<rect x="210" y="8" width="540" height="76" rx="12" fill="#e3f1ec" stroke="{TEAL}" stroke-width="2.4"/>')
    s.append(f'<text x="480" y="44" text-anchor="middle" font-size="28" font-weight="800" fill="{TEAL}">Kreis-Intercept γ<tspan baseline-shift="sub" font-size="20">i</tspan></text>')
    s.append(f'<text x="480" y="71" text-anchor="middle" font-size="19" fill="{TEAL}">ein Wert je Kreis, derselbe Beitrag für alle Altersgruppen</text>')
    for x, a in zip(xs, AGES):
        s.append(f'<rect x="{x-52}" y="150" width="104" height="54" rx="8" fill="#eaf3f6" stroke="#9fb7c0"/>')
        s.append(f'<text x="{x}" y="185" text-anchor="middle" font-size="24" font-weight="800">{AGE_LBL[a]}</text>')
    s.append(f'<text x="480" y="236" text-anchor="middle" font-size="17" fill="#52717a">Kreis mit vielen Ausbrüchen oder Tests: alle sieben Altersgruppen liegen über der Vorhersage</text>')
    s.append("</svg>")
    return "".join(s)


def heat_color(irr):
    t = min(1.0, abs(math.log(irr)) / math.log(1.35))
    base = (36, 110, 121) if irr >= 1 else (195, 139, 68)
    c = [round(255 - (255 - b) * (0.12 + 0.88 * t) * 0.85) for b in base]
    return f"rgb({c[0]},{c[1]},{c[2]})", ("#fff" if t > 0.75 else INK)


def heatmap(src=None, prows=None, cls=""):
    """k3-Heatmap. src: Koeffizienten (Standard A1), prows: Zeilen [(Beschriftung, {Welle: p})] für die Holm-p-Werte."""
    src = src or kt
    prows = prows or [("Holm-<i>p</i>", {w: float(tests[w]["p_holm_LR"]) for w in WAVES})]
    head = "<tr><th></th>" + "".join(f"<th>{w}</th>" for w in WAVES) + "</tr>"
    prow = "".join(
        f'<tr class="ptest"><th>{lab}</th>' + "".join(
            f'<td class="{"sig" if pv[w] < 0.05 else ""}">{pfmt(pv[w])}</td>' for w in WAVES) + "</tr>"
        for lab, pv in prows)
    rows = []
    for a in AGES:
        cells = []
        for w in WAVES:
            r = src[(w, a, "T4")]
            irr, lo, hi = float(r["irr"]), float(r["lo"]), float(r["hi"])
            bg, fg = heat_color(irr)
            star = "*" if (lo > 1 or hi < 1) else ""
            cells.append(f'<td style="background:{bg};color:{fg}">{de(irr)}{star}</td>')
        rows.append(f"<tr><th>{AGE_LBL[a]}</th>{''.join(cells)}</tr>")
    return f'<table class="heat {cls}">{head}{prow}{"".join(rows)}</table>'


# ------------------------------------------------------------------ Folien
S = []

# 1 Überblick
S.append(slide(
    "Modell A1 · Überblick",
    "Vom Beschreiben zum Modell",
    "Wir schätzen den Stadt–Land-Unterschied je Altersgruppe, ein Modell je Welle",
    f"""<p class="data"><b>Aus der Einführung:</b> Großstädte melden weniger, sind aber jünger → wir vergleichen immer <b>innerhalb einer Altersgruppe</b>. Im Mittelpunkt steht der <b>Kreistyp</b>; weitere Strukturmerkmale (SGB-II-Quote, Anteil 65+, Tourismus) nutzen wir zur Adjustierung (⑥).</p>
<div class="cards">
<article><small>Frage 1</small><strong>Gleiches Bundesland, ähnliche Struktur?</strong><p>→ Bundesland, Strukturmerkmale</p></article>
<article><small>Frage 2</small><strong>Derselbe Stadt–Land-Unterschied in jeder Altersgruppe?</strong><p>→ Kreistyp × Altersgruppe, Haupttest</p></article>
<article><small>Frage 3</small><strong>Ändert sich das über die Wellen?</strong><p>→ ein Modell je Welle W1–W8</p></article>
</div>
<p class="data"><b>Daten je Welle:</b> 400 Kreise × 7 Altersgruppen = <b>2.800 Beobachtungen</b> · Zielgröße: gemeldete Fälle · Einflussgröße: Kreistyp k (Referenz Großstadt = k<sub>0</sub>)</p>
<h3>Das Modell wächst in acht Schritten:</h3>
<div class="steps"><span class="done">① Offset</span><span class="done">② NB2</span><span class="done">③ Altersgruppe</span><span class="done">④ Kreistyp × Alter</span><span class="done">⑤ Bundesland</span><span class="done">⑥ Strukturmerkmale</span><span class="done">⑦ Kreis-Intercept</span><span class="done">⑧ θ je Altersgruppe</span></div>""",
    "Fälle: RKI, 2020–2023; Kreistyp: BBSR 2020; Wellen W1–W8 nach RKI (98 % der Fälle)."))

# 2 Offset
S.append(slide(
    "Modell A1 · Schritt ①",
    "Offset",
    "Wir modellieren die Inzidenz, nicht die Fallzahl",
    stepbar({0}) + f"""<div class="two">
<div>
<h3>Welle 5, 0–5 Jahre</h3>
{bar("München · Fälle", 100, "18.046", "#9fb7c0")}
{bar("Eichsfeld · Fälle", 1481/18046*100, "1.481", "#9fb7c0")}
{bar("München · je 100.000", 19441/26492*100, "19.441", BLUE)}
{bar("Eichsfeld · je 100.000", 100, "26.492", BLUE)}
<p class="take">München hat 12-mal so viele Fälle, aber Eichsfeld hat die höhere Inzidenz (+36 %).</p>
</div>
<div>
<div class="formula">Fälle = Bevölkerung × Inzidenz<br>μ<sub>ia</sub> = Bev<sub>ia</sub> · r<sub>ia</sub><br><br>
log μ<sub>ia</sub> = <b>1 · log(Bev<sub>ia</sub>)</b> + log r<sub>ia</sub></div>
<ul>
<li>Der Koeffizient der Bevölkerung ist <b>fest 1</b> und wird nicht geschätzt: <b>Offset</b>.</li>
<li>Alle übrigen Terme erklären Unterschiede in der Inzidenz.</li>
<li>Log-Link: Effekte wirken multiplikativ, <b>exp(β) = Inzidenzverhältnis (IRR)</b>.</li>
</ul>
</div></div>""",
    "München 18.046 / 92.822 Einwohner, Eichsfeld 1.481 / 5.591 (W5, 0–5 Jahre); Fallzahlen gerundet. i = Kreis, a = Altersgruppe."))

# 3 NB2
S.append(slide(
    "Modell A1 · Schritt ②",
    "Negativ-binomial (NB2) statt Poisson",
    "Die Fälle streuen viel stärker, als Poisson annimmt",
    stepbar({1}) + f"""<div class="two">
<div>
<div class="formula">Poisson: Var(Y) = μ<br>NB2: Var(Y) = μ + μ² / θ</div>
<p class="muted">NB2 = Poisson-Zählung mit einem zusätzlichen, zufälligen Faktor <b>je Beobachtung</b>, also je Kreis und Altersgruppe (Gamma-Poisson): Ausbrüche, Testintensität, lokale Regeln. Dieser Teil bleibt auch in großen Kreisen bestehen. Ein gemeinsamer Faktor je Kreis folgt in ⑦.</p>
<div class="cards">
<article><small>Pearson-Dispersion, Median</small><strong>{de(pois_med)} → {de(nb2_med)}</strong><p>Poisson → NB2 (Sollwert ≈ 1)</p></article>
<article><small>Standardfehler</small><strong>{de(se_ratio,1)}×</strong><p>größer mit NB2; sonst viel zu optimistisch</p></article>
</div>
</div>
<div>{sd_curve()}
<p class="legend">Relative Streuung der Fallzahl, 0–5 Jahre, W5</p></div></div>""",
    "Dieselben 56 Modelle (8 Wellen × 7 Altersgruppen), nur die Verteilung getauscht; Poisson liegt in allen 56 über 2."))

# 4 ③ Altersgruppe
bars4 = "".join(bar(AGE_LBL[a], cum_t1_w5[a] / max(cum_t1_w5.values()) * 100,
                    f"{cum_t1_w5[a]:,.0f}".replace(",", "."), BLUE) for a in AGES)
S.append(slide(
    "Modell A1 · Schritt ③",
    "Altersgruppe",
    "Jede Altersgruppe bekommt ihr eigenes Grundniveau",
    stepbar({2}) + f"""<div class="two">
<div>
<div class="formula">log μ<sub>ia</sub> = log(Bev<sub>ia</sub>) + <b>β<sub>0a</sub></b></div>
<ul>
<li><b>β<sub>0a</sub></b> ist das Grundniveau der Altersgruppe a, exp(β<sub>0a</sub>) ihre Inzidenz. Sobald der Kreistyp dazukommt (④), gilt es für die Referenz, die Großstadt.</li>
<li>Die Altersgruppen liegen weit auseinander: Die 6–17-Jährigen haben in W5 gut doppelt so viele Fälle je 100.000 wie die 0–5-Jährigen.</li>
<li>Kreise haben unterschiedliche Altersstrukturen. β<sub>0a</sub> sorgt dafür, dass wir nur gleiche Altersgruppen vergleichen.</li>
</ul>
<p class="take">Alle weiteren Vergleiche laufen innerhalb einer Altersgruppe.</p>
</div>
<div>
<h3>Fälle je 100.000 in W5, Großstädte</h3>
{bars4}
</div></div>""",
    "Kumulative Inzidenz der Welle, Kreistyp k<sub>0</sub> (Großstadt), roh (urban_kreistyp_wave_age.csv)."))

# 5 ④ Kreistyp × Altersgruppe
k4 = {a: ok[("W5", a, "T4")] for a in AGES}
k4v = [float(k4[a]["irr"]) for a in AGES]
S.append(slide(
    "Modell A1 · Schritt ④",
    "Kreistyp × Altersgruppe",
    "Jede Altersgruppe bekommt ihren eigenen Stadt–Land-Effekt",
    stepbar({3}) + f"""<div class="two">
<div>
<div class="formula">log μ<sub>ia</sub> = log(Bev<sub>ia</sub>) + β<sub>0a</sub> + <b>β<sub>1a</sub><sup>⊤</sup> Kreistyp<sub>i</sub></b></div>
<ul>
<li><b>Kreistyp k</b>: k<sub>0</sub> Großstadt (Referenz), k<sub>1</sub> städtisch, k<sub>2</sub> ländlich mit Verdichtung, k<sub>3</sub> dünn besiedelt.</li>
<li><b>β<sub>1a,k</sub></b>: Effekt von k<sub>1</sub>, k<sub>2</sub>, k<sub>3</sub> gegenüber k<sub>0</sub>, <b>eigene Werte je Altersgruppe</b>: 3 × 7 = 21 Koeffizienten.</li>
<li><b>IRR = exp(β<sub>1a,k</sub>)</b>: Inzidenz im Kreistyp k ÷ Inzidenz in der Großstadt, in derselben Altersgruppe.</li>
</ul>
<p class="take">Rechts sieben verschiedene Werte ({de(min(k4v))} bis {de(max(k4v))}). Sind die β<sub>1a,k</sub> gleich? Das prüft der Haupttest auf der Ergebnisfolie.</p>
</div>
<div>{dotchart(k4)}<p class="legend">W5, nur Kreistyp (ohne Bundesland und Strukturmerkmale): k<sub>3</sub> ÷ k<sub>0</sub> je Altersgruppe, 95-%-Intervall</p></div></div>""",
    "Modell mit Offset, NB2, Altersgruppe, Kreistyp × Altersgruppe, Kreis-Intercept und θ je Altersgruppe, ohne Bundesland und Strukturmerkmale (a1_aufbau_nur_kreistyp_kt_coef.csv, Skript 34)."))

# 6 ⑤ Bundesland
b5 = {a: oc[("W5", a, "T4")] for a in AGES}
S.append(slide(
    "Modell A1 · Schritt ⑤",
    "Bundesland",
    "Wir vergleichen Kreise im selben Bundesland",
    stepbar({4}) + f"""<div class="two">
<div>
<div class="formula">… + β<sub>1a</sub><sup>⊤</sup> Kreistyp<sub>i</sub> + <b>β<sub>2a</sub><sup>⊤</sup> Bundesland<sub>i</sub></b></div>
{dag_bundesland()}
<p class="legend">Bundesland = gemeinsame Ursache (Confounder). Ohne es steckt ein Ost–West-Unterschied im Kreistyp-Effekt.</p>
<ul>
<li><b>β<sub>2a</sub></b>: eigener Wert je Bundesland und Altersgruppe (15 Dummys).</li>
<li><b>0–5 Jahre: {de(float(k4["0-5"]["irr"]))} → {de(float(b5["0-5"]["irr"]))}</b>; 18–39: {de(float(k4["18-39"]["irr"]))} → {de(float(b5["18-39"]["irr"]))}.</li>
</ul>
</div>
<div>{dotchart(b5, k4)}<p class="legend">hohl = nur Kreistyp · gefüllt mit 95-%-KI = + Bundesland</p></div></div>""",
    "W5, k<sub>3</sub> ÷ k<sub>0</sub>. Nur Kreistyp: a1_aufbau_nur_kreistyp_kt_coef.csv; + Bundesland: a1_ohne_strukturmerkmale_kt_coef.csv. Anteil dünn besiedelter Kreise: Ost 48 %, West 20 %."))

# 7 ⑥ Strukturmerkmale
S.append(slide(
    "Modell A1 · Schritt ⑥",
    "Strukturmerkmale",
    "Sie verändern das Ergebnis, aber gehören sie ins Modell?",
    stepbar({5}) + f"""<div class="formula">… + β<sub>2a</sub><sup>⊤</sup> Bundesland<sub>i</sub> + <b>β<sub>3a</sub><sup>⊤</sup> Strukturmerkmale<sub>i</sub></b></div>
<div class="two">
<div>{dag_struktur()}<p class="legend">Gesamteffekt = direkter Effekt + Weg über die Strukturmerkmale. Adjustiert man sie, bleibt nur der direkte Effekt.</p></div>
<div>{dotchart(a1_w5, b5)}<p class="legend">hohl = + Bundesland · gefüllt mit 95-%-KI = + Strukturmerkmale (A1)</p></div></div>
<div class="cards">
<article><strong>Sie wirken</strong><p>Die Kreistyp-Effekte ändern sich, nicht einheitlich: <b>0–5 Jahre {de(float(b5["0-5"]["irr"]))} → {de(float(a1_w5["0-5"]["irr"]))}</b>, <b>80+ {de(float(b5["80+"]["irr"]))} → {de(float(a1_w5["80+"]["irr"]))}</b> (W5). Beispiel W6, 0–5 Jahre: {de(zl["nur Bundesland"])} → {de(zl["S+A+T"])}, am meisten durch die SGB-II-Quote (Bürgergeld-Empfänger je 1.000 Einwohner).</p></article>
<article><strong>Aber: Mediator?</strong><p>Wahrscheinlich überwiegend Folgen des Kreistyps (ältere Bevölkerung auf dem Land, mehr Sozialleistungen in Großstädten). Dann nähme ihre Adjustierung dem Kreistyp einen Teil seines Effekts. Das ist eine Annahme, wir haben nur Querschnittsdaten.</p></article>
</div>
<p class="take">Offen: Strukturmerkmale ins Hauptmodell (A1) oder nur als Sensitivität? (Folie „Sensitivität“)</p>""",
    "W5, k<sub>3</sub> ÷ k<sub>0</sub>. + Bundesland: a1_ohne_strukturmerkmale_kt_coef.csv; A1: main_kt_coef.csv. Beispiel W6: a1_kovariaten_zerlegung_w6.csv (Skript 33). SGB-II, Anteil 65+, Tourismus: Mittel 2020–2023, z-standardisiert. Einordnung als Mediator: Kovariaten_DAG.md."))

# 8 ⑦ Kreis-Intercept
sg = " · ".join(f"{w} {de(sigma[w])}" for w in WAVES)
S.append(slide(
    "Modell A1 · Schritt ⑦",
    "Kreis-Intercept",
    "Ein zufälliger Intercept verbindet die sieben Altersgruppen eines Kreises",
    stepbar({6}) + f"""<div class="kreis">{kreis_svg()}</div>
<div class="two">
<div style="align-self:center"><div class="formula">… + <b>γ<sub>i</sub></b>,  γ<sub>i</sub> ~ N(0, σ²)</div></div>
<div><ul>
<li>Die sieben Altersgruppen eines Kreises sind <b>nicht unabhängig</b>. Ohne γ<sub>i</sub> würden sie als unabhängig behandelt, die Standardfehler und der Haupttest wären nicht korrekt.</li>
<li>Unterschied zu ②: NB2 gibt <b>jeder Altersgruppe in jedem Kreis</b> einen eigenen Zufallsfaktor, γ<sub>i</sub> ist <b>ein gemeinsamer</b> Faktor für alle sieben Altersgruppen eines Kreises.</li>
<li>Größe: σ = {de(sigma["W5"])} in W5 bis {de(sigma["W1"])} in W1, ein typischer Kreis weicht um den Faktor exp(σ) von der Vorhersage ab, das sind etwa {de((math.exp(sigma["W5"])-1)*100,0)} % in W5 und {de((math.exp(sigma["W1"])-1)*100,0)} % in W1.</li>
</ul></div></div>""",
    f"σ je Welle: {sg} (main_dispersion.csv, sd_kreis). Ein gemeinsamer Wert für alle Altersgruppen; benachbarte Altersgruppen hängen vermutlich stärker zusammen."))

# 9 ⑧ theta_a
rs = {a: math.sqrt(1 / 1000 + 1 / theta_w5[a]) * 100 for a in AGES}
bars7 = "".join(
    bar(AGE_LBL[a], rs[a] / 18 * 100, f"±{de(rs[a],1)} %", ORANGE if a in ("0-5", "80+") else BLUE) for a in AGES)
S.append(slide(
    "Modell A1 · Schritt ⑧",
    "Streuung je Altersgruppe",
    "Jede Altersgruppe streut verschieden stark: ein eigenes θ je Altersgruppe",
    stepbar({7}) + f"""<div class="two">
<div>
<div class="formula">Y<sub>ia</sub> | γ<sub>i</sub> ~ NB2(μ<sub>ia</sub>, <b>θ<sub>a</sub></b>)</div>
<p><b>Mit einem gemeinsamen θ</b> ist die Pearson-Dispersion bei 0–5 Jahren bis 3,41 und bei 80+ bis 2,59, bei 40–59 nur 0,26. Konfidenzintervalle wären bei 0–5 und 80+ zu schmal, genau dort liegt die Kernaussage.</p>
<p><b>Mit θ<sub>a</sub></b> liegt sie in allen Gruppen außer 40–59 zwischen 0,80 und 1,08.</p>
</div>
<div>
<h3>Relative Streuung bei 1.000 erwarteten Fällen, W5</h3>
{bars7}
<p class="legend">θ<sub>a</sub>: 0–5 Jahre {de(theta_w5["0-5"],0)}, 80+ {de(theta_w5["80+"],0)}, 40–59 am Rand (10⁴)</p>
</div></div>""",
    "Relative Streuung √(1/μ + 1/θ<sub>a</sub>) mit μ = 1.000. θ aus main_dispersion.csv. Bei 40–59 Jahren wird θ bei 10⁴ festgehalten; die Kreistyp-Koeffizienten ändern sich dadurch um höchstens 0,001."))

# 8 Gesamtmodell
S.append(slide(
    "Modell A1 · Zusammenfassung",
    "Modell A1",
    "Jeder Term hat eine Aufgabe",
    """<div class="formula big">Y<sub>ia</sub> | γ<sub>i</sub> ~ NB2(μ<sub>ia</sub>, <span class="c6">θ<sub>a</sub></span>), γ<sub>i</sub> ~ N(0, σ²)<br>
log μ<sub>ia</sub> = <span class="c1">log(Bev<sub>ia</sub>)</span> + <span class="c3">β<sub>0a</sub></span> + <span class="c3k">β<sub>1a</sub><sup>⊤</sup> Kreistyp<sub>i</sub></span> + <span class="c4">β<sub>2a</sub><sup>⊤</sup> Bundesland<sub>i</sub> + β<sub>3a</sub><sup>⊤</sup> Strukturmerkmale<sub>i</sub></span> + <span class="c5">γ<sub>i</sub></span></div>
<table class="terms">
<tr><th>Term</th><th>Schritt</th><th>Aufgabe</th></tr>
<tr><td><span class="c1">log(Bev<sub>ia</sub>)</span></td><td>①</td><td>Inzidenzen statt Fallzahlen vergleichen</td></tr>
<tr><td><span class="c3">β<sub>0a</sub></span></td><td>③</td><td>eigenes Grundniveau je Altersgruppe</td></tr>
<tr><td><span class="c3k"><b>β<sub>1a</sub></b></span></td><td>④</td><td><b>Frage 2, der Kern: Stadt–Land-Unterschied je Altersgruppe</b></td></tr>
<tr><td><span class="c4">β<sub>2a</sub></span></td><td>⑤</td><td>Frage 1: Vergleich im selben Bundesland</td></tr>
<tr><td><span class="c4">β<sub>3a</sub></span></td><td>⑥</td><td>Frage 1: ähnliche Struktur (SGB-II-Quote, Anteil 65+, Tourismus)</td></tr>
<tr><td><span class="c5">γ<sub>i</sub></span></td><td>⑦</td><td>Altersgruppen eines Kreises hängen zusammen</td></tr>
<tr><td><span class="c6">θ<sub>a</sub>, NB2</span></td><td>②, ⑧</td><td>richtige Unsicherheit in jeder Altersgruppe</td></tr>
</table>
<p class="muted">Frage 3: ein Modell je Welle (W1–W8), je 2.800 Beobachtungen und 154 feste Koeffizienten. Hauptparameter: IRR = exp(β<sub>1a,k</sub>).</p>""",
    "Modellvorschlag A1 (glmmTMB, nbinom2, dispformula = ~ 0 + Altersgruppe). i = Kreis (400), a = Altersgruppe (7), k = Kreistyp (k<sub>0</sub> = Großstadt)."))

# 9 Ergebnis
S.append(slide(
    "Ergebnis",
    "Ergebnis",
    f"Der Stadt–Land-Unterschied hängt in {len(sig_w)} von 8 Wellen vom Alter ab",
    f"""<p class="test"><b>Haupttest</b> H<sub>0</sub>: β<sub>1a,k</sub> = β<sub>1,k</sub> für alle Altersgruppen · Likelihood-Quotienten-Test, 18 Freiheitsgrade je Welle (k<sub>1</sub>–k<sub>3</sub>), Holm-Korrektur über acht Wellen · Die Tabelle zeigt nur k<sub>3</sub>.</p>
{heatmap()}
<p class="legend"><span class="sw" style="background:rgb(36,110,121)"></span>Land höher &nbsp; <span class="sw" style="background:rgb(195,139,68)"></span>Großstadt höher &nbsp; · IRR dünn besiedelt (k<sub>3</sub>) ÷ Großstadt (k<sub>0</sub>) · * 95-%-KI ohne 1 (unkorrigiert)</p>
<p class="take">Signifikant (Holm, 5 %) in {wlist(sig_w)}, nicht in {wlist(nsig_w)}{"; " + wlist(knapp_w) + " nur knapp (Bonferroni " + ", ".join(de(bonf[w], 3) for w in knapp_w) + ")" if knapp_w else ""}. Effekte moderat: IRR {de(min(irr_a1), 1)}–{de(max(irr_a1), 1)}.</p>
<p class="muted">Auch ohne Strukturmerkmale signifikant (nächste Folie): 0–5 Jahre in W1, W6 und W8 Großstadt höher · W5 alle Gruppen ab 6 Jahren Land höher · 80+ in W3 Land rund 30 % höher.</p>""",
    "* 95-%-Intervall ohne 1 (unkorrigiert). Quelle: main_kt_coef.csv, main_tests.csv. Ökologische Daten, nur Zusammenhänge, keine Ursachen."))

# 10 Sensitivität: ohne Strukturmerkmale
W5_0, W5_0a1 = float(oc[("W5", "0-5", "T4")]["irr"]), float(kt[("W5", "0-5", "T4")]["irr"])
W5_8, W5_8a1 = float(oc[("W5", "80+", "T4")]["irr"]), float(kt[("W5", "80+", "T4")]["irr"])
S.append(slide(
    "Sensitivität",
    "Sensitivität: ohne Strukturmerkmale",
    "Alter bleibt wichtig, die Höhe der Effekte ändert sich",
    f"""<div class="formula sm-f">log μ<sub>ia</sub> = log(Bev<sub>ia</sub>) + β<sub>0a</sub> + β<sub>1a</sub><sup>⊤</sup> Kreistyp<sub>i</sub> + β<sub>2a</sub><sup>⊤</sup> Bundesland<sub>i</sub> + γ<sub>i</sub> &nbsp; <span class="muted">(ohne <s>β<sub>3a</sub><sup>⊤</sup> Strukturmerkmale<sub>i</sub></s>)</span></div>
{heatmap(oc, cls="sm", prows=[("Holm-<i>p</i> ohne", {w: float(ot[w]["p_holm_LR"]) for w in WAVES}), ("Holm-<i>p</i> A1", {w: float(tests[w]["p_holm_LR"]) for w in WAVES})])}
<p class="legend">IRR dünn besiedelt (k<sub>3</sub>) ÷ Großstadt (k<sub>0</sub>) · * 95-%-KI ohne 1 (unkorrigiert)</p>
<div class="cards sm-cards">
<article><small>Haupttest</small><strong>{wlist([w for w in WAVES if float(ot[w]["p_holm_LR"]) < 0.05])} signifikant</strong><p>mit A1: {wlist(sig_w)}, nicht {wlist(nsig_w)}</p></article>
<article><small>Höhe der Effekte</small><strong>r = {de(r_ohne)}</strong><p>Korrelation der 168 Kreistyp-Koeffizienten mit A1; signifikant {sig_ohne} statt {sig_a1}</p></article>
<article><small>Beispiel W5, <span class="nc">k<sub>3</sub> ÷ k<sub>0</sub></span></small><strong>{de(W5_0)} statt {de(W5_0a1)}</strong><p>bei 0–5 Jahren; bei 80+: {de(W5_8)} statt {de(W5_8a1)}</p></article>
</div>""",
    "IRR dünn besiedelt (k<sub>3</sub>) ÷ Großstadt (k<sub>0</sub>), * = 95-%-Intervall ohne 1 (unkorrigiert). Dasselbe Modell wie A1, nur ohne SGB-II-Quote, Anteil 65+ und Tourismus: a1_ohne_strukturmerkmale_*.csv (Skript 32). Bundesland bleibt im Modell."))

# 13 Fazit und offene Fragen
moran = {w: float(tests[w]["I_resid"]) for w in WAVES}
knapp_txt = f"; {wlist(knapp_w)} knapp" if knapp_w else ""
S.append(slide(
    "Fazit",
    "Fazit und offene Fragen",
    "",
    f"""<div class="fz">
<div><h3>Was wir bisher sehen</h3>
<ul>
<li>Großstädte melden weniger, altersstandardisiert rund <b>12 %</b> weniger (Einführung).</li>
<li>Der Stadt–Land-Unterschied hängt in <b>{len(sig_w)} von 8 Wellen</b> vom Alter ab ({wlist(sig_w)}{knapp_txt}).</li>
<li>Die Effekte sind moderat (IRR {de(min(irr_a1), 1)}–{de(max(irr_a1), 1)}); ihre Höhe hängt an den Strukturmerkmalen (r = {de(r_ohne)} mit gegen ohne).</li>
</ul></div>
<div class="ask"><h3>Fragen an Sie</h3>
<ol>
<li><b>Strukturmerkmale</b> (SGB-II-Quote, Anteil 65+, Tourismus): Confounder, also ins Hauptmodell, oder Mediator, also nur Sensitivität?</li>
<li><b>Wellen:</b> Reichen acht getrennte Modelle, oder sollen wir Unterschiede zwischen den Wellen auch testen?</li>
<li><b>Raum:</b> Die Residuen sind räumlich korreliert (Moran's I {de(min(moran.values()))}–{de(max(moran.values()))}). Reicht der Kreis-Intercept für unsere Fragestellung?</li>
</ol></div>
</div>""",
    "12 %: Einführung, altersstandardisiertes Verhältnis Großstadt ÷ dünn besiedelt 0,884. Haupttest und IRR: main_tests.csv, main_kt_coef.csv; r: a1_ohne_strukturmerkmale_vergleich.csv; Moran's I der Kreis-Residuen je Welle: main_tests.csv (I_resid)."))

CSS = """*{box-sizing:border-box}body{margin:0;background:#e8eef0;color:#18323c;font:21px/1.4 Arial,sans-serif}main{width:100%;margin:0;padding:0}
section{display:none;background:#fff;min-height:var(--H,810px);padding:30px max(56px,calc((100% - var(--W,1440px) + 112px)/2)) 24px}section.active,body.all section{display:block}
header{display:flex;justify-content:space-between;font-size:13px;text-transform:uppercase;letter-spacing:1.6px;color:#52717a;border-bottom:1px solid #dce5e7;padding-bottom:12px}
h1{font-size:42px;line-height:1.12;letter-spacing:-1.2px;margin:20px 0 6px}.sub{font-size:24px;color:#50626B;margin:0 0 16px}h3{font-size:.9em;margin:8px 0 10px;color:#245e69}p{margin:10px 0}ul{margin:8px 0;padding-left:1.1em}li{margin:7px 0}
.fz{display:grid;grid-template-columns:1fr 1.15fr;gap:24px;align-items:start;margin:10px 0 14px}.fz>div{background:#edf4f4;border-radius:8px;padding:6px 22px 10px}.fz .ask{background:#faf5eb;border-left:4px solid #c38b44}.fz li{margin:12px 0}ol{margin:8px 0;padding-left:1.3em}
.two{display:grid;grid-template-columns:1.1fr 1fr;gap:34px;align-items:center}
.cards{display:flex;gap:13px;margin:14px 0;flex-wrap:wrap}.cards article{flex:1;min-width:140px}
article{padding:18px;background:#edf4f4;border-radius:8px}article small{font-size:.65em;text-transform:uppercase;letter-spacing:.6px;color:#52717a}.nc{text-transform:none}
article strong{display:block;color:#246e79;font-size:1.25em;font-weight:700;line-height:1.2;margin:7px 0}article p{font-size:.76em;margin:6px 0}
.bar{display:grid;grid-template-columns:minmax(120px,190px) 1fr 80px;align-items:center;gap:10px;margin:11px 0;font-size:.76em}
.track{background:#e8eeee;height:26px;border-radius:3px}.track i{display:block;height:100%;border-radius:3px}.bar b{text-align:right;font-variant-numeric:tabular-nums}
.take{border-left:4px solid #c38b44;background:#faf5eb;padding:12px 17px;margin:20px 0 12px;font-size:.85em;font-weight:600}
.source{font-size:11px;color:#627780;margin-top:16px}.muted{color:#52717a;font-size:.85em}
.formula{font:1.05em/1.7 'STIX Two Text',STIXGeneral,'Times New Roman',Times,serif;font-variant-numeric:lining-nums;padding:14px 16px;background:#edf4f4;border-radius:7px;margin:12px 0}td span[class^="c"]{font-family:'STIX Two Text',STIXGeneral,'Times New Roman',Times,serif;font-variant-numeric:lining-nums;font-size:1.12em}.formula b{color:#246e79}.formula.big{font-size:1.1em}
.legend{text-align:center;font-size:13px;color:#52717a;margin:4px 0}.data{background:#f3f7f8;border-radius:8px;padding:12px 16px;font-size:.85em}
svg{width:100%;font:16px Arial;fill:#18323c}.two svg{max-height:360px}.kreis svg{max-height:230px}
.steps{display:flex;gap:6px;margin:0 0 16px;flex-wrap:wrap}.steps span{font-size:.62em;padding:6px 11px;border-radius:999px;background:#eef2f3;color:#8aa0a8}
.steps span.done{background:#dcebec;color:#246e79}.steps span.on{background:#246e79;color:#fff;font-weight:700}
table{width:100%;border-collapse:collapse;font-size:.8em;margin:10px 0}td,th{padding:8px 10px;text-align:left;border-bottom:1px solid #dce5e7}th{background:#eaf1f2}
.terms td:nth-child(2){text-align:center}
.c1{color:#7a5a24;font-weight:700}.c3{color:#246e79;font-weight:700}.c3k{color:#b0302f;font-weight:700}.c4{color:#5b6b73;font-weight:700}.c5{color:#2a7a52;font-weight:700}.c6{color:#7e4f9a;font-weight:700}
.heat{table-layout:fixed;font-size:.74em;text-align:center}.heat th,.heat td{text-align:center;padding:9px 4px;border:2px solid #fff}.heat th:first-child{text-align:left;background:none;width:90px}
.heat .ptest td{background:#f1f4f5;font-variant-numeric:tabular-nums}.heat .ptest td.sig{background:#18323c;color:#fff;font-weight:700}.heat td{font-variant-numeric:tabular-nums;font-weight:600}
.sw{display:inline-block;width:14px;height:14px;border-radius:3px;vertical-align:-2px}.test{font-size:.8em;background:#f3f7f8;padding:10px 14px;border-radius:8px}
.heat.sm td,.heat.sm th{padding:3px 3px;border-width:1px}.heat.sm th:first-child{width:130px;font-size:.9em}.sm-cards{margin:8px 0}.sm-cards article{padding:9px 14px}.sm-cards strong{font-size:1.1em;margin:2px 0}.sm-cards p{margin:2px 0}.sm-f{padding:8px 14px;font-size:.95em;margin:8px 0}.qs{display:grid;grid-template-columns:1fr 1fr;gap:14px}.qs article strong{font-size:1.1em}
nav{position:fixed;bottom:0;left:0;right:0;background:#18323c;color:#fff;display:flex;align-items:center;justify-content:center;gap:10px;padding:12px;z-index:10;font-size:14px;transform:translateY(100%);transition:transform .2s}nav.show{transform:none}
button{border:1px solid #8199a1;background:transparent;color:inherit;border-radius:5px;padding:8px 13px;cursor:pointer;font:inherit}button:hover,button:focus{background:#37616c}
#progress{height:4px;background:#cf9d5a;position:fixed;top:0;left:0;z-index:20;transition:width .2s}
@media print{body{background:#fff}main{padding:0}section{zoom:1!important}section,body.all section{display:block!important;page-break-after:always;box-shadow:none;min-height:0;padding:20px}nav,#progress{display:none!important}}"""

JS = """const slides=[...document.querySelectorAll('section')];let i=0;
slides.forEach((s,j)=>s.querySelector('.ctr').textContent=(j+1)+' / '+slides.length);
function show(){slides.forEach((s,j)=>s.classList.toggle('active',i===j));document.getElementById('counter').textContent=(i+1)+' / '+slides.length;document.getElementById('progress').style.width=((i+1)/slides.length*100)+'%'}
function go(d){document.body.classList.remove('all');i=Math.max(0,Math.min(slides.length-1,i+d));show();window.scrollTo(0,0)}
function full(){if(document.fullscreenElement)document.exitFullscreen();else document.documentElement.requestFullscreen?.()}
const main=document.querySelector('main'),nav=document.querySelector('nav');let navT;
const WS=[1440,1360,1280,1200,1120],CAP=1.15;
function fit(){const vw=innerWidth,vh=innerHeight,body=document.body,H=[];
slides.forEach(x=>{x.style.zoom=1;x.style.setProperty('--H','0px')});body.classList.add('all');
for(const W of WS){main.style.width=W+'px';slides.forEach(x=>x.style.setProperty('--W',W+'px'));H.push(slides.map(x=>x.getBoundingClientRect().height))}
body.classList.remove('all');main.style.width='';
const best=hs=>{let r=null;WS.forEach((W,n)=>{const k=Math.min(vw/W,(vh-8)/hs(n));if(!r||k>r.k)r={W,k}});return r};
const g=best(n=>Math.max(...H[n]));
slides.forEach((x,j)=>{const r=best(n=>H[n][j]),k=Math.min(r.k,g.k*CAP),W=WS.find((W,n)=>vw/W>=k-1e-9&&H[n][j]*k<=vh-8+1e-6)||r.W;x.style.zoom=k;x.style.setProperty('--W',W+'px');x.style.setProperty('--H',(vh/k)+'px')})}
function showNav(ms){nav.classList.add('show');clearTimeout(navT);if(ms)navT=setTimeout(()=>nav.classList.remove('show'),ms)}
addEventListener('resize',fit);document.addEventListener('mousemove',e=>{if(e.clientY>innerHeight-80)showNav(0);else nav.classList.remove('show')});
fit();showNav(2500);
document.addEventListener('keydown',e=>{if(['ArrowRight','PageDown',' '].includes(e.key)){e.preventDefault();go(1)}if(['ArrowLeft','PageUp'].includes(e.key)){e.preventDefault();go(-1)}if(e.key.toLowerCase()==='f')full()});show();"""

html = f"""<!DOCTYPE html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Modell A1 | Zwischenpräsentation</title><style>{CSS}</style></head><body>
<div id="progress"></div><main>
{chr(10).join(html_slide(*s) for s in S)}
</main>
<nav><button onclick="go(-1)">← Zurück</button><span id="counter"></span><button onclick="go(1)">Weiter →</button><button onclick="full()">Vollbild (F)</button></nav>
<script>{JS}</script></body></html>"""
out = HERE / "A1_Modellfolien.html"
out.write_text(html, encoding="utf-8")
print("geschrieben:", out, f"({len(S)} Folien)")
