library(DiagrammeR)
library(DiagrammeRsvg)
library(rsvg)

dag <- grViz("
digraph DAG {

  graph [
    layout = dot,
    rankdir = LR,
    bgcolor = white,
    splines = polyline,
    nodesep = 0.35,
    ranksep = 0.8,
    pad = 0.3
  ]

  node [
    shape = box,
    style = 'rounded,filled',
    fillcolor = '#EAF0F5',
    color = '#8299AA',
    fontname = Arial,
    fontsize = 10,
    fontcolor = '#263746',
    margin = 0.12
  ]

  edge [
    color = '#718096',
    arrowsize = 0.65,
    penwidth = 1
  ]

  // RAUMSTRUKTUR
  subgraph cluster_raum {
    label = 'Raumstruktur'
    color = '#8CAFC8'
    style = rounded

    Bundesland
    Kreistyp
    Raumtyp
  }

  // BEVOELKERUNGSSTRUKTUR
  subgraph cluster_bev {
    label = 'Bevoelkerungsstruktur'
    color = '#8CAFC8'
    style = rounded

    Einwohnerzahl
    Durchschnittsalter
    Altenquotient
    Jugendquotient
  }

  // ARBEITSMARKT UND MOBILITAET
  subgraph cluster_arbeit {
    label = 'Arbeitsmarkt und Mobilitaet'
    color = '#8CAFC8'
    style = rounded

    Beschaeftigte
    Arbeitslose
    Einpendelnde
    Auspendelnde
  }

  // TOURISMUS
  subgraph cluster_tour {
    label = 'Tourismus'
    color = '#8CAFC8'
    style = rounded

    Beherbergungsbetriebe
    Gaesteankuenfte
    Gaesteuebernachtungen
  }

  // SOZIALES
  subgraph cluster_sozial {
    label = 'Soziales'
    color = '#8CAFC8'
    style = rounded

    Schutzsuchende
    Grundsicherung
  }

  // INFRASTRUKTUR UND BILDUNG
  subgraph cluster_infra {
    label = 'Infrastruktur und Bildung'
    color = '#8CAFC8'
    style = rounded

    Tageseinrichtungen [
      label = 'Taetige Personen in\\nTageseinrichtungen'
    ]

    Bildung [
      label = 'Absolvierende / Abgehende'
    ]
  }

  // PFLEGE
  subgraph cluster_pflege {
    label = 'Pflege'
    color = '#8CAFC8'
    style = rounded

    Pflegepersonal
    Pflegedienste [
      label = 'Pflege-/Betreuungsdienste'
    ]
    Pflegeheime
    Pflegeplaetze
  }

  // RAUMSTRUKTUR
  Bundesland -> Kreistyp
  Bundesland -> Raumtyp

  Kreistyp -> Einwohnerzahl
  Kreistyp -> Durchschnittsalter
  Raumtyp -> Einpendelnde
  Raumtyp -> Auspendelnde


  // BEVOELKERUNGSSTRUKTUR
  Durchschnittsalter -> Altenquotient
  Durchschnittsalter -> Jugendquotient

  // ARBEITSMARKT UND MOBILITAET
  Einwohnerzahl -> Beschaeftigte
  Einwohnerzahl -> Arbeitslose

  Beschaeftigte -> Einpendelnde
  Beschaeftigte -> Auspendelnde

  // TOURISMUS
  Einwohnerzahl -> Beherbergungsbetriebe
  Beherbergungsbetriebe -> Gaesteankuenfte
  Gaesteankuenfte -> Gaesteuebernachtungen

  // SOZIALES
  Einwohnerzahl -> Schutzsuchende
  Schutzsuchende -> Grundsicherung
  Arbeitslose -> Grundsicherung

  // INFRASTRUKTUR UND BILDUNG
  Jugendquotient -> Tageseinrichtungen
  Jugendquotient -> Bildung

  // PFLEGE
  Altenquotient -> Pflegedienste
  Altenquotient -> Pflegeheime

  Pflegeheime -> Pflegeplaetze
  Pflegeheime -> Pflegepersonal
  Pflegedienste -> Pflegeplaetze
  Pflegedienste -> Pflegepersonal

}
")

svg <- export_svg(dag)
rsvg_png(
  charToRaw(svg),
  file = file.path("~/Desktop/LMU_Fortgeschrittenes_Praxisprojekt_WS2627/results/varlist_analysis/DAG/", "DAG.png"),
  width = 3000
)

