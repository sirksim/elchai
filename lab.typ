#set page(
  paper: "a4",
  margin: (top: 1.8cm, bottom: 2cm, left: 1.8cm, right: 1.8cm),
  footer: context {
    set text(size: 8pt, fill: rgb("#52525b"))
    line(length: 100%, stroke: 0.5pt + rgb("#d4d4d8"))
    v(4pt)
    [
      *CENTRE MÉDICAL EL-CHAÏ* — Laboratoire d'Analyses Médicales \
      \#3 Rue THOMAS EDISON, Delmas 33 — Tél. : (509) 3101-6231 / 3556-9526 — `centremedicalelchai@gmail.com`
    ]
  },
)

#let violet = rgb("#5a1885")
#let lime = rgb("#8ce626")
#let green-dark = rgb("#2e7d32")
#let amber-dark = rgb("#b45309")
#let red-dark = rgb("#b91c1c")
#let surface-soft = rgb("#f8f5fc")
#let border-soft = rgb("#e4e4e7")

#set text(font: "DejaVu Sans", size: 9.5pt, fill: rgb("#141118"))

// --- EN-TÊTE ---
#grid(
  columns: (auto, 1fr, auto),
  column-gutter: 12pt,
  align: (left + horizon, left + horizon, right + horizon),
  image("public/logo-elchai.svg", width: 38mm),
  [
    #text(size: 14pt, weight: "bold", fill: violet)[CENTRE MÉDICAL EL-CHAÏ] \
    #text(size: 9pt, fill: rgb("#3f8f00"), weight: "bold")[LABORATOIRE D'ANALYSES MÉDICALES] \
    #text(size: 8pt, fill: rgb("#52525b"))[\#3 Rue THOMAS EDISON, Delmas 33 • Tél. : (509) 3101-6231 / 3556-9526]
  ],
  [
    #rect(
      fill: violet,
      radius: 4pt,
      inset: (x: 10pt, y: 6pt),
      text(fill: white, weight: "bold", size: 9.5pt)[BULLETIN DE RÉSULTATS],
    )
  ],
)

#v(6pt)
#line(length: 100%, stroke: 2pt + lime)
#v(10pt)

// --- INFOS PATIENT & DOSSIER ---
#rect(
  width: 100%,
  fill: surface-soft,
  stroke: 0.75pt + border-soft,
  radius: 5pt,
  inset: 10pt,
  grid(
    columns: (1fr, 1fr, 1fr),
    row-gutter: 6pt,
    column-gutter: 12pt,
    [*Patient :* Patient TEST], [*N° Dossier :* LAB-2026-00000], [*Date d'examen :* 08-12-2026],
    [*Statut :* Validé], [*Établissement :* Centre Médical El-Chaï], [*Référence :* Dossier clinique],
  ),
)

#v(14pt)

// --- STATUT D'UN RÉSULTAT ---
// Les clés correspondent à la colonne `flag` de `lab_analysis_items` (tech.typ).
#let statuts = (
  normal: ("Normal", green-dark),
  low: ("Bas", amber-dark),
  high: ("Élevé", red-dark),
  critical: ("Critique", red-dark),
  info: ("Info", rgb("#71717a")),
)

#let statut(flag) = {
  let (libelle, couleur) = statuts.at(flag)
  box(
    fill: couleur.lighten(88%),
    stroke: 0.5pt + couleur.lighten(50%),
    radius: 6pt,
    inset: (x: 5pt, y: 2pt),
    text(size: 7.5pt, weight: "bold", fill: couleur)[#libelle],
  )
}

// --- FONCTION DE SECTION D'EXAMENS ---
#let section-examens(titre, lignes) = {
  block(breakable: false)[
    #rect(
      width: 100%,
      fill: violet,
      inset: (x: 8pt, y: 5pt),
      radius: (top: 4pt, bottom: 0pt),
      text(fill: white, weight: "bold", size: 9.5pt)[#titre],
    )
    #table(
      columns: (2.1fr, 0.9fr, 0.8fr, 2.4fr, 0.9fr),
      inset: (x: 8pt, y: 6pt),
      stroke: 0.5pt + border-soft,
      fill: (x, y) => if y == 0 { rgb("#f3eef8") } else if calc.odd(y) { white } else { rgb("#fafafa") },
      table.header([*Examen*], [*Résultat*], [*Unité*], [*Valeurs de référence*], [*Statut*]),
      ..lignes.map(((examen, resultat, unite, reference, flag)) => (
        examen, strong(resultat), unite, reference, statut(flag),
      )).flatten(),
    )
    #v(12pt)
  ]
}

// --- DONNÉES DE TEST (fictives) ---
#let hematologie = (
  ([Globules rouges], [4.8], [M/mm3], [H : 4.5-6 • F : 4.3-5.5], "normal"),
  ([Globules blancs], [3 900], [/mm3], [4 500-10 500], "low"),
  ([Hématocrite], [42], [%], [H : 40-45 • F : 37-47], "normal"),
  ([Hémoglobine], [14.1], [g/dl], [H : 13-18 • F : 12-16], "normal"),
  ([MCV], [87.5], [fl], [80-94], "normal"),
  ([MCH], [29.4], [pg], [26-34], "normal"),
  ([MCHC], [33.6], [%], [32-36], "normal"),
  ([Polynucléaires], [52], [%], [50-65], "normal"),
  ([Lymphocytes], [44], [%], [25-40], "high"),
  ([Plaquettes], [240 000], [/mm3], [150 000-385 000], "normal"),
)

#let biochimie = (
  ([Glycémie], [98.0], [mg/dl], [65-115], "normal"),
)

#let hormonologie = (
  ([Prolactine], [18.50], [ng/ml], [Valeurs de référence selon profil], "info"),
)

#section-examens("HÉMATOLOGIE", hematologie)
#section-examens("BIOCHIMIE / SÉROLOGIE", biochimie)
#section-examens("HORMONOLOGIE", hormonologie)

// --- REMARQUES & SIGNATURE ---
#v(6pt)
#block(breakable: false, grid(
  columns: (1.3fr, 1fr),
  column-gutter: 16pt,
  [
    #text(weight: "bold", fill: violet)[Remarques / Observations :]
    #v(4pt)
    #rect(
      width: 100%,
      height: 24mm,
      stroke: 0.5pt + border-soft,
      radius: 4pt,
      inset: 8pt,
      text(size: 8.5pt, fill: rgb("#52525b"))[
        Résultats transmis sous réserve d'interprétation clinique par le médecin traitant.
      ],
    )
  ],
  [
    #text(weight: "bold", fill: violet)[Signature et cachet du laboratoire :]
    #v(4pt)
    #rect(
      width: 100%,
      height: 24mm,
      stroke: 0.5pt + border-soft,
      radius: 4pt,
      inset: 8pt,
      align(center + bottom, text(size: 8pt, fill: rgb("#71717a"))[Signature autorisée]),
    )
  ],
))
