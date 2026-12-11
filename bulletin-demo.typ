// Bulletin PDF de la démo : même dossier fictif que data.ts et même rendu que
// la page /resultats (views/results.tsx + public/styles.css). lab.typ reste le
// brouillon de travail.
//
// Cachet : `typst compile --input cachet=public/cachet.svg bulletin-demo.typ …`.
// Sans cachet, le bloc signature reste vide (document non signé).
#let cachet = sys.inputs.at("cachet", default: none)

// Repris dans l'encadré patient et dans l'en-tête des pages suivantes.
#let dossier = (
  patient: "Patient TEST",
  numero: "LAB-2026-00000",
  date: "08-12-2026",
)

// Au-delà, une section peut se couper sur deux pages (en-tête de tableau
// répété) ; en deçà, elle passe entière à la page suivante. Sans cette
// limite, un long panel insécable déborderait de la page.
#let lignes-insecables = 12

#set page(
  paper: "a4",
  margin: (top: 1.8cm, bottom: 2cm, left: 1.8cm, right: 1.8cm),
  // Chaque page doit identifier le patient : une page 2 isolée ne doit
  // jamais pouvoir être confondue avec le bulletin d'un autre dossier.
  header: context {
    if here().page() > 1 {
      set text(size: 8pt, fill: rgb("#52525b"))
      [*#dossier.patient* · N° #dossier.numero · Examen du #dossier.date — suite]
      v(-4pt)
      line(length: 100%, stroke: 0.5pt + rgb("#d4d4d8"))
    }
  },
  footer: context {
    set text(size: 8pt, fill: rgb("#52525b"))
    line(length: 100%, stroke: 0.5pt + rgb("#d4d4d8"))
    v(4pt)
    align(center)[

      *CENTRE MÉDICAL EL-CHAÏ* — Laboratoire d'Analyses Médicales — Page #counter(page).display("1 / 1", both: true) \
      \#3 Rue THOMAS EDISON, Delmas 33 — Tél. : (509) 3101-6231 / 3556-9526 — `centremedicalelchai@gmail.com`
    ]
  },
)

// Mêmes valeurs que les variables CSS de public/styles.css.
#let violet = rgb("#5a1885")
#let violet-soft = rgb("#f3eef8")
#let lime = rgb("#8ce626")
#let text-color = rgb("#141118")
#let muted = rgb("#52525b")
#let border = rgb("#e4e4e7")
#let bg = rgb("#f7f7f9")

// system-ui côté web, soit Segoe UI sous Windows.
#set text(font: ("Segoe UI", "Arial"), size: 9.5pt, fill: text-color)

// --- EN-TÊTE ---
#grid(
  columns: (auto, 1fr, auto),
  column-gutter: 12pt,
  align: (left + horizon, left + horizon, right + horizon),
  image("public/logo-elchai.svg", width: 38mm),
  [
    #text(size: 14pt, weight: "bold", fill: violet)[CENTRE MÉDICAL EL-CHAÏ] \
    #text(size: 9pt, fill: rgb("#3f8f00"), weight: "bold")[LABORATOIRE D'ANALYSES MÉDICALES] \
    #text(size: 8pt, fill: muted)[\#3 Rue THOMAS EDISON, Delmas 33 • Tél. : (509) 3101-6231 / 3556-9526]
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
#v(12pt)

#text(size: 14pt, weight: "bold")[Résultats d'analyses de laboratoire]

#v(4pt)

// --- STATUT D'UN RÉSULTAT ---
// Clés = colonne `flag` de `lab_analysis_items` (tech.typ) ; libellés et
// couleurs identiques aux classes .pill-* du site.
#let statuts = (
  normal: ("Normal", rgb("#2e7d32"), rgb("#edf7ee")),
  low: ("Bas", rgb("#b45309"), rgb("#fef6ec")),
  high: ("Élevé", rgb("#b91c1c"), rgb("#fdeeee")),
  critical: ("Critique", rgb("#b91c1c"), rgb("#fdeeee")),
  info: ("Info", rgb("#71717a"), rgb("#f4f4f5")),
)

#let pill(libelle, couleur, fond) = box(
  fill: fond,
  stroke: 0.75pt + couleur,
  radius: 99pt,
  inset: (x: 6pt, y: 4pt),
  text(size: 7.5pt, weight: "bold", fill: couleur)[#libelle],
)

#let statut(flag) = {
  let (libelle, couleur, fond) = statuts.at(flag)
  pill(libelle, couleur, fond)
}

// --- INFOS PATIENT & DOSSIER ---
#let champ(libelle, valeur) = stack(
  spacing: 5pt,
  text(size: 8pt, fill: muted)[#libelle],
  text(weight: "semibold")[#valeur],
)

#rect(
  width: 100%,
  fill: bg,
  stroke: 0.75pt + border,
  radius: 8pt,
  inset: 10pt,
  grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    column-gutter: 12pt,
    champ[Patient][#dossier.patient],
    champ[N° dossier][#dossier.numero],
    champ[Date de l'examen][#dossier.date],
    champ[Statut][#pill("Validé", rgb("#2e7d32"), rgb("#edf7ee"))],
  ),
)

#v(6pt)

// --- SECTION D'EXAMENS ---
// sticky : la section reste sur la même page que le bloc qui la suit. Utilisé
// pour la dernière section, afin que la signature ne parte jamais seule.
#let section-examens(titre, lignes, sticky: false) = {
  block(breakable: lignes.len() > lignes-insecables, sticky: sticky)[
    // Le titre ne reste jamais seul en bas de page, même si la section se coupe.
    #block(sticky: true, rect(
      width: 100%,
      fill: violet,
      inset: (x: 8pt, y: 6pt),
      radius: (top: 5pt, bottom: 0pt),
      text(weight: "semibold", size: 9pt, fill: violet-soft)[#upper(titre)],
    ))
    #v(0pt, weak: true)
    #table(
      columns: (2.1fr, 0.9fr, 0.8fr, 2.4fr, 0.9fr),
      inset: (x: 8pt, y: 5pt),
      stroke: (_, y) => (bottom: 0.5pt + border),
      table.header(
        ..([Examen], [Résultat], [Unité], [Valeurs de référence], [Statut]).map(c => text(weight: "semibold", c))
      ),
      ..lignes
        .map(((examen, resultat, unite, reference, flag)) => (
          examen,
          strong(resultat),
          unite,
          reference,
          statut(flag),
        ))
        .flatten(),
    )
  ]
}

// --- DONNÉES DE TEST (fictives, identiques à data.ts) ---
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
  ([Glycémie], [98.0], [mg/dl], [65-115], "normal"),
  ([Glycémie], [98.0], [mg/dl], [65-115], "normal"),
)

#let hormonologie = (
  ([Prolactine], [18.50], [ng/ml], [Valeurs de référence selon profil], "info"),
)

#section-examens("Hématologie", hematologie)
#section-examens("Biochimie / Sérologie", biochimie)
#section-examens("Hormonologie", hormonologie, sticky: true)

// --- NOTE & SIGNATURE ---
#block(breakable: false, grid(
  columns: (1.3fr, 1fr),
  column-gutter: 16pt,
  align: (left + top, left + top),
  [
    #text(size: 8.5pt, fill: muted)[
      Résultats transmis sous réserve d'interprétation clinique par le médecin traitant.
    ]
    #if cachet != none {
      v(6pt)
      pill("Document signé — Validé le 08-12-2026", rgb("#2e7d32"), rgb("#edf7ee"))
    }
  ],
  [
    #text(weight: "semibold", fill: violet)[Signature et cachet du laboratoire]
    #v(4pt)
    #rect(
      width: 100%,
      height: 32mm,
      stroke: 0.5pt + border,
      radius: 6pt,
      inset: 8pt,
      {
        if cachet != none {
          // fit: "contain" : le cachet rond comme le rectangulaire tiennent
          // dans la zone au-dessus de la mention, sans la recouvrir. Légère
          // rotation : rendu d'un tampon apposé à la main.
          place(center + top, rotate(-6deg, image(cachet, width: 85%, height: 23mm, fit: "contain")))
        }
        align(center + bottom, text(size: 8pt, fill: muted)[Signature autorisée])
      },
    )
  ],
))
