// ============================================================================
// DEVIS COMMERCIAL — CENTRE MÉDICAL EL-CHAÏ
// ============================================================================

#let primary = rgb("#272361")
#let rule = rgb("#e7e7e7")
#let accent = rgb("#00aae3")
#let text-dark = rgb("#141118")
#let text-muted = rgb("#52525b")
#let surface-soft = rgb("#f8f5fc")
#let border-soft = rgb("#e4e4e7")

// --- Fonction de formatage monétaire HTG avec espace insécable ---
#let htg(amount) = {
  let is-neg = amount < 0
  let abs-val = calc.abs(amount)
  let parts = str(abs-val).split(".")
  let int-str = parts.at(0)

  let groups = ()
  let i = int-str.len()
  while i > 0 {
    let start = calc.max(0, i - 3)
    groups.insert(0, int-str.slice(start, i))
    i = start
  }

  let formatted = groups.join("\u{00A0}")
  if parts.len() > 1 {
    formatted += "." + parts.at(1)
  }
  if is-neg {
    formatted = "-" + formatted
  }

  formatted + "\u{00A0}HTG"
}

// --- Configuration de la page ---
#set page(
  paper: "a4",
  margin: (top: 1.8cm, bottom: 2cm, left: 1.8cm, right: 1.8cm),
  footer: context {
    set text(size: 8pt, fill: text-muted)
    line(length: 100%, stroke: 0.5pt + border-soft)
    v(4pt)
    grid(
      columns: (1fr, auto),
      [
        Proposition commerciale — *Plateforme Web & Portail de Résultats de Laboratoire* \
        Document confidentiel établi à l'attention du *Centre Médical El-Chaï*
      ],
      align(right)[
        Page #counter(page).display() / #counter(page).final().first()
      ],
    )
  },
)

#set text(font: "DejaVu Sans", size: 9.5pt, fill: text-dark)
#set par(leading: 0.65em, justify: false)

// --- Données paramétrables du devis ---
#let devis-date = "11 décembre 2026"
#let validite = "15 jours"

#let prestataire-nom = "Kassim A. Acacia"
#let prestataire-adresse = "Rte Frères, Haïti"
#let prestataire-contact = "+509 46 27 1870 • info@sirksim.xyz"

// Montants main-d'œuvre (à ajuster selon ton tarif final)
#let cout-conception = 25000
#let cout-dev = 100000
#let cout-deploiement = 25000
#let total-htg = cout-conception + cout-dev + cout-deploiement

// Contrat de maintenance optionnel, après la garantie de 3 mois
#let maintenance-mensuelle = 10000
// Forfait annuel = 10 mois facturés (2 mois offerts)
#let maintenance-annuelle = maintenance-mensuelle * 10
#let maintenance-heures = 3

// Options de phase 2 : leur somme dépasse l'écart avec le devis complet,
// car une intégration après coup demande plus de travail qu'en une seule fois.
#let option-verification = 120000
#let option-admin = 70000
#let option-historique = 45000
#let option-png = 25000

// --- En-tête ---
#grid(
  columns: (1fr, auto),
  align: (left + horizon, right + horizon),
  [
    // #text(size: 18pt, weight: "bold", fill: primary)[PROPOSITION DE SERVICE & DEVIS] \
    #text(size: 18pt, weight: "bold", fill: primary)[DEVIS ESTIMATIF] \
    #v(2pt)
    #text(
      size: 10pt,
      weight: "bold",
      fill: accent,
    )[Plateforme Web & Portail de Résultats — Formule Essentielle]
  ],
  [
    #rect(
      fill: primary,
      radius: 4pt,
      inset: (x: 10pt, y: 7pt),
      text(fill: white, size: 9pt)[
        *Date :* #devis-date \
        *Validité :* #validite
      ],
    )
  ],
)

#v(8pt)
#line(length: 100%, stroke: 2.5pt + rule)
#v(12pt)

// --- Bloc Prestataire / Client ---
#grid(
  columns: (1fr, 1fr),
  column-gutter: 14pt,
  rect(
    width: 100%,
    fill: rgb("#fafafa"),
    stroke: 0.75pt + border-soft,
    radius: 5pt,
    inset: 10pt,
    [
      #text(size: 8.5pt, weight: "bold", fill: text-muted)[PRESTATAIRE] \
      #v(3pt)
      *#prestataire-nom* \
      #prestataire-adresse \
      #prestataire-contact
    ],
  ),
  rect(
    width: 100%,
    fill: surface-soft,
    stroke: 0.75pt + primary,
    radius: 5pt,
    inset: 10pt,
    [
      #text(size: 8.5pt, weight: "bold", fill: primary)[CLIENT] \
      #v(3pt)
      *CENTRE MÉDICAL EL-CHAÏ* \
      \#3 Rue THOMAS EDISON, Delmas 33 \
      Tél. : (509) 3101-6231 / 3556-9526 \
      Email : centremedicalelchai\@gmail.com
    ],
  ),
)

#v(14pt)

// --- 1. Objet de la mission ---
#text(size: 11pt, weight: "bold", fill: primary)[1. Objet de la mission]
#v(4pt)
Mise en place d'une plateforme web sécurisée aux couleurs du *Centre Médical El-Chaï* permettant au laboratoire de saisir et publier les résultats d'analyses médicales, et aux patients de les consulter en ligne et de télécharger leur bulletin officiel au format *PDF*.

Cette *formule essentielle* couvre les besoins indispensables au démarrage ; les fonctionnalités avancées (vérification par des tiers, administration des accès, historique patient, export image) peuvent être ajoutées à tout moment selon la grille D.

#v(12pt)

// --- 2. Périmètre des livrables ---
#text(size: 11pt, weight: "bold", fill: primary)[2. Périmètre des livrables]
#v(6pt)

#table(
  columns: (1.5fr, 3fr),
  inset: (x: 8pt, y: 7pt),
  stroke: 0.5pt + border-soft,
  fill: (x, y) => if y == 0 { primary } else if calc.odd(y) { white } else { rgb("#fafafa") },
  table.header(
    text(fill: white, weight: "bold")[Module / Volet], text(fill: white, weight: "bold")[Description fonctionnelle]
  ),
  [*Espace Laboratoire*],
  [Saisie structurée des analyses par catégorie et profils types (hématologie, biochimie, hormonologie, etc.) ; prévisualisation du bulletin avant publication ; génération du reçu patient avec code d'accès et *QR Code* ; recherche rapide des dossiers.],

  [*Portail Patient*],
  [Accès sécurisé par numéro de dossier et code confidentiel ; consultation du bulletin correspondant et téléchargement du bulletin officiel en *PDF*.],

  [*Accès du Personnel*],
  [Espace laboratoire réservé aux adresses email autorisées ; l'ajout ou le retrait d'un membre du personnel est effectué par le prestataire sur simple demande de la direction.],

  [*Vitrine, Domaines & Emails*],
  [Page d'accueil vitrine du centre (une page) avec accès au portail patient ; configuration des noms de domaine (`centreelchai.com` / `.ht` / `.med.ht`) et redirection des adresses email professionnelles (`contact@`, `labo@`).],

  [*Formation & Prise en main*],
  [Accompagnement pratique de l'équipe du laboratoire, de la réception et de l'administration à l'utilisation quotidienne de la plateforme.],
)

#pagebreak()

// --- 3. Tarification (Modèle hybride HTG / USD) ---
#text(size: 11pt, weight: "bold", fill: primary)[3. Tarification (Modèle hybride HTG / USD)]

#v(4pt)
Afin de distinguer clairement la prestation intellectuelle locale des frais récurrents d'infrastructure internationale, la tarification est structurée en quatre volets :

#v(6pt)
#text(size: 9.5pt, weight: "bold", fill: accent)[A. Conception, développement et mise en service (en Gourdes — HTG)]
#v(4pt)

#table(
  columns: (3.2fr, 1.3fr),
  inset: (x: 8pt, y: 7pt),
  stroke: 0.5pt + border-soft,
  fill: (x, y) => if y == 0 { surface-soft } else if y == 4 { rgb("#f3eef8") } else { white },
  table.header([*Prestation*], align(right)[*Montant*]),
  [Conception fonctionnelle, maquettage aux couleurs El-Chaï & structuration des examens],
  align(right)[#htg(cout-conception)],

  [Développement de l'espace laboratoire (saisie, publication, reçu avec QR Code) et du portail patient (consultation & PDF)],
  align(right)[#htg(cout-dev)],

  [Configuration des domaines, redirection email professionnelle, mise en ligne, formation & *garantie de 3 mois incluse*],
  align(right)[#htg(cout-deploiement)],

  [*TOTAL MAIN-D'ŒUVRE & MISE EN SERVICE*], align(right)[*#htg(total-htg)*],
)

#v(8pt)
#text(
  size: 9.5pt,
  weight: "bold",
  fill: accent,
)[B. Infrastructure, noms de domaine & renouvellements (en Dollars — USD)]
#v(4pt)

#table(
  columns: (2.2fr, 1.1fr, 1.4fr),
  inset: (x: 8pt, y: 6pt),
  stroke: 0.5pt + border-soft,
  fill: (x, y) => if y == 0 { surface-soft } else { white },
  table.header([*Poste*], [*Tarif indicatif*], [*Fréquence / Modalité*]),
  [Nom de domaine principal (ex. `centreelchai.com`)], [15,00 \$ USD], [Annuel],

  [Domaine national (`.ht` ou `.med.ht` via Access Haiti / Banj / Atalou Microsystem)],
  [Selon grille registrar],
  [Annuel],

  [Hébergement cloud sécurisé, base de données & stockage],
  [[ex. 25,00 \$ – 50,00 \$ USD]],
  [Mensuel ou forfait annuel],
)

#v(4pt)
#text(size: 8.5pt, fill: text-muted)[
  *Note de règlement :* Les frais libellés en USD sont payables en dollars américains ou en équivalent HTG au taux de référence de la BRH en vigueur le jour de la facturation.
]

#v(8pt)
#text(
  size: 9.5pt,
  weight: "bold",
  fill: accent,
)[C. Contrat de maintenance (optionnel, à l'issue de la garantie — en Gourdes HTG)]
#v(4pt)

#table(
  columns: (2.2fr, 1.1fr, 1.4fr),
  inset: (x: 8pt, y: 6pt),
  stroke: 0.5pt + border-soft,
  fill: (x, y) => if y == 0 { surface-soft } else { white },
  table.header([*Formule*], align(right)[*Montant*], [*Modalité*]),
  [Maintenance & assistance — formule mensuelle],
  align(right)[#htg(maintenance-mensuelle)],
  [Par mois, sans engagement],

  [Maintenance & assistance — forfait annuel (*2 mois offerts*)],
  align(right)[#htg(maintenance-annuelle)],
  [Par an, payable d'avance],
)

#v(8pt)
#text(
  size: 9.5pt,
  weight: "bold",
  fill: accent,
)[D. Options de phase 2 (en Gourdes — HTG)]
#v(4pt)

#table(
  columns: (1.5fr, 1fr, 2.5fr),
  inset: (x: 8pt, y: 6pt),
  stroke: 0.5pt + border-soft,
  fill: (x, y) => if y == 0 { surface-soft } else { white },
  table.header([*Option*], align(right)[*Montant*], [*Description*]),
  [Scellement & vérification tiers],
  align(right)[#htg(option-verification)],
  [Empreinte d'intégrité de chaque bulletin et espace permettant aux médecins, cliniques ou assurances d'en confirmer l'authenticité.],

  [Administration des accès],
  align(right)[#htg(option-admin)],
  [Interface permettant à la direction de gérer elle-même les accès du personnel et de suivre l'historique des publications.],

  [Historique patient],
  align(right)[#htg(option-historique)],
  [Consultation par le patient de l'ensemble de ses examens antérieurs depuis un même accès.],

  [Export image (PNG)],
  align(right)[#htg(option-png)],
  [Bulletin au format image optimisé pour le partage sur mobile.],
)

#v(4pt)
#text(size: 8.5pt, fill: text-muted)[
  Les options peuvent être commandées à tout moment, y compris après la mise en ligne ; chacune fait l'objet d'un échéancier propre.
]

#pagebreak()

// --- 4. Garantie & contrat de maintenance ---
#text(size: 11pt, weight: "bold", fill: primary)[4. Garantie (3 mois) & contrat de maintenance]
#v(4pt)
Une *garantie corrective de 3 mois* à compter de la mise en ligne est incluse dans la présente proposition. Au-delà, un contrat de maintenance optionnel assure le suivi de la plateforme :

- *Garantie (incluse, 3 mois) :* correction de toute anomalie technique des fonctionnalités livrées affectant le portail patient, l'espace laboratoire ou l'export PDF ; ajout et retrait des accès du personnel sur demande.
- *Contrat de maintenance (optionnel, selon la grille C) :* prend effet à l'issue de la garantie et comprend la vérification des sauvegardes et des certificats de sécurité, l'ajout et le retrait des accès du personnel sur demande, une revue trimestrielle des accès, le suivi des domaines, DNS et de la redirection des emails professionnels, l'assistance à distance de l'équipe, ainsi que jusqu'à *#maintenance-heures heures par mois* de petites évolutions (heures non reportables).
- *Hors périmètre garantie et maintenance :* les développements de nouveaux modules majeurs ou refontes hors périmètre initial feront l'objet d'un devis complémentaire ; les renouvellements tiers (domaines/cloud) restent à la charge du client selon la grille B.

#v(12pt)

// --- 5. Modalités de paiement, délais & engagements ---
#text(size: 11pt, weight: "bold", fill: primary)[5. Modalités de paiement, délais et propriété]
#v(4pt)

- *Délai prévisionnel de livraison :* `4 semaines` à compter de la validation du devis et de la réception des éléments officiels du laboratoire (logo haute définition, liste complète des examens et valeurs de référence).
- *Échéancier de règlement (volet HTG) :*
  - *20 % à la signature* (#htg(calc.round(total-htg * 0.20))) : démarrage des travaux et configuration de l'environnement.
  - *30 % à la présentation de la version de test* (#htg(calc.round(total-htg * 0.30))) : recette fonctionnelle avec l'équipe du laboratoire.
  - *50 % à la mise en production* (#htg(calc.round(total-htg * 0.50))) : déploiement final, activation des domaines/emails et formation.
- *Propriété & confidentialité :* Les noms de domaine enregistrés au nom de l'établissement ainsi que l'ensemble des données patients et bulletins générés appartiennent exclusivement au *Centre Médical El-Chaï*. Le laboratoire demeure responsable de l'exactitude médicale des résultats saisis et de la remise confidentielle des reçus d'accès aux patients.

#v(18pt)

// --- Bloc de signature ---
#grid(
  columns: (1fr, 1fr),
  column-gutter: 18pt,
  rect(
    width: 100%,
    height: 36mm,
    stroke: 0.75pt + border-soft,
    radius: 5pt,
    inset: 10pt,
    [
      *Pour le Prestataire* \
      #text(size: 8.5pt, fill: text-muted)[#prestataire-nom] \
      #v(14mm)
      #text(size: 8.5pt, fill: text-muted)[Date et signature :]
    ],
  ),
  rect(
    width: 100%,
    height: 36mm,
    stroke: 0.75pt + primary,
    fill: surface-soft,
    radius: 5pt,
    inset: 10pt,
    [
      *Bon pour accord — Centre Médical El-Chaï* \
      #text(size: 8.5pt, fill: text-muted)[Nom, qualité et cachet de l'établissement] \
      #v(14mm)
      #text(size: 8.5pt, fill: text-muted)[Date et signature :]
    ],
  ),
)
