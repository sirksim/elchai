// ============================================================================
// SPÉCIFICATION TECHNIQUE D'ARCHITECTURE — CENTRE MÉDICAL EL-CHAÏ
// ============================================================================

#let primary = rgb("#272361")
#let rule = rgb("#e7e7e7")
#let accent = rgb("#00aae3")
#let text-dark = rgb("#141118")
#let text-muted = rgb("#52525b")
#let surface-soft = rgb("#f8f5fc")
#let surface-code = rgb("#f4f4f5")
#let border-soft = rgb("#d4d4d8")

#set page(
  paper: "a4",
  margin: (top: 1.8cm, bottom: 2cm, left: 1.7cm, right: 1.7cm),
  footer: context {
    set text(size: 8pt, fill: text-muted)
    line(length: 100%, stroke: 0.5pt + border-soft)
    v(4pt)
    grid(
      columns: (1fr, auto),
      [
        Documentation Technique d'Architecture — *Centre Médical El-Chaï* \
        Stack : SolidJS • Cloudflare (Pages, Workers, D1, R2, Access, Turnstile) • Typst
      ],
      align(right)[
        Page #counter(page).display() / #counter(page).final().first()
      ],
    )
  },
)

#set text(font: "DejaVu Sans", size: 9pt, fill: text-dark)
#set par(leading: 0.65em, justify: false)

#let h1(title) = {
  v(10pt)
  text(size: 12pt, weight: "bold", fill: primary)[#title]
  v(2pt)
  line(length: 100%, stroke: 1pt + rule)
  v(5pt)
}

#let h2(title) = {
  v(7pt)
  text(size: 10pt, weight: "bold", fill: accent)[#title]
  v(3pt)
}

#show raw.where(block: true): block.with(
  width: 100%,
  fill: surface-code,
  stroke: 0.5pt + border-soft,
  radius: 4pt,
  inset: 8pt,
  above: 4pt,
  below: 8pt,
)
#show raw.where(block: true): set text(
  font: "DejaVu Sans Mono",
  size: 7.6pt,
  fill: rgb("#18181b"),
)

// --- EN-TÊTE ---
#grid(
  columns: (1fr, auto),
  align: (left + horizon, right + horizon),
  [
    #text(size: 16pt, weight: "bold", fill: primary)[ARCHITECTURE TECHNIQUE] \
    #v(2pt)
    #text(size: 9.5pt, weight: "bold", fill: accent)[Plateforme Web, Portail Laboratoire, Scellement & Vérification]
  ],
  [
    #rect(
      fill: primary,
      radius: 4pt,
      inset: (x: 10pt, y: 6pt),
      text(fill: white, size: 8.5pt)[
        *Établissement :* Centre Médical El-Chaï \
        *Lieu :* \#3 Rue Thomas Edison, Delmas 33 \
        *Version :* 1.0 (Décembre 2026)
      ],
    )
  ],
)

#v(6pt)
#line(length: 100%, stroke: 2.5pt + rule)
#v(6pt)

// --- 1. VUE D'ENSEMBLE ---
#h1[1. Vue d'ensemble et découpage fonctionnel]
Ce document décrit l'architecture cible afin qu'un développeur ou technicien puisse installer, faire évoluer, déboguer, déployer ou reprendre la plateforme sans contexte implicite.

- *Vitrine publique (`/`) :* présentation du Centre Médical El-Chaï, coordonnées officielles, services et accès direct au portail patient et à l'outil de vérification.
- *Portail patient (`/resultats`) :* consultation sécurisée par numéro de dossier + code confidentiel, affichage de l'historique des examens du patient et téléchargement des bulletins scellés en *PDF* et *PNG*.
- *Vérification inter-institutions (`/verifier`) :* contrôle d'authenticité et d'intégrité par les médecins, cliniques ou assurances à partir du numéro de dossier et du code/QR de vérification.
- *Espace laboratoire (`/lab` ou `lab.<domaine>`) :* saisie des examens par catégorie et profils types, aperçu du bulletin, publication, génération du reçu patient (code + QR code) et recherche/historique des dossiers.
- *Administration des accès & audit (`/lab/admin`) :* gestion des comptes/rôles du personnel (`admin`, `lab_tech`), activation/révocation des accès et consultation du journal d'audit (`audit_logs`).

// --- 2. STACK & RÔLES ---
#h1[2. Choix techniques et responsabilités]
- *Frontend (`SolidJS` + `@solidjs/router`) :* application web légère hébergée sur *Cloudflare Pages*.
- *API & contrôle d'accès (`Cloudflare Workers`) :* expose les routes `/api/patient/*`, `/api/verify/*`, `/api/lab/*` et `/api/admin/*`, vérifie *Cloudflare Turnstile*, applique le *Rate Limiting* et contrôle l'accès aux fichiers privés *R2*.
- *Base relationnelle (`Cloudflare D1` / SQLite) :* stocke les patients, dossiers, lignes d'analyses, scellements, habilitations du personnel et journaux d'audit.
- *Stockage privé (`Cloudflare R2`) :* conserve les fichiers *PDF* et *PNG* des bulletins publiés ; aucun accès public direct au bucket (téléchargement uniquement via Worker authentifié/autorisé).
- *Génération documentaire (`Typst`) :* produit les rendus *PDF* (impression/archive) et *PNG* (consultation/partage mobile) à partir d'un gabarit unifié aux couleurs du centre (`#5a1885` et `#8ce626`).

// --- 3. SÉCURITÉ & SCELLEMENT ---
#h1[3. Sécurité, contrôle d'accès et scellement]

#h2[3.1 Accès laboratoire et administration]
- Protéger `/lab*`, `/api/lab/*` et `/api/admin/*` avec *Cloudflare Access* sur les emails professionnels autorisés.
- Appliquer un contrôle de rôles (*RBAC*) côté Worker sur `staff_users` (`is_active = 1`) : `lab_tech` pour la saisie/publication/reçus, `admin` pour la gestion des accès et la lecture des logs d'audit.

#h2[3.2 Accès patient et historique]
- Authentification par `dossier_number` + `access_code` (comparé côté serveur à `access_code_hash` dérivé avec `ACCESS_CODE_PEPPER` ; jamais stocké en clair).
- Une fois authentifié sur un dossier, l'API retourne le bulletin demandé, la liste des autres dossiers liés au même `patient_id` (historique) et les endpoints de téléchargement `PDF` / `PNG`.

#h2[3.3 Scellement électronique et vérification tierce]
- À la publication, calculer l'empreinte `SHA-256` (`document_sha256`) du bulletin et générer un `verification_code` distinct du code confidentiel patient.
- Gérer le statut du scellement (`valid`, `superseded`, `revoked`) afin qu'un bulletin remplacé ou annulé soit signalé comme tel lors de la vérification par une institution tierce.

#pagebreak()

// --- 4. SCHÉMA DE BASE DE DONNÉES (D1) ---
#h1[4. Schéma de base de données (Cloudflare D1 / SQLite)]
```sql
PRAGMA foreign_keys = ON;

CREATE TABLE staff_users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  full_name GENERATED ALWAYS AS (first_name || ' ' || last_name),
  role TEXT NOT NULL CHECK (role IN ('admin', 'lab_tech')),
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE patients (
  id TEXT PRIMARY KEY,
  patient_code TEXT UNIQUE,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  full_name GENERATED ALWAYS AS (first_name || ' ' || last_name),
  sex TEXT CHECK (sex IN ('M', 'F')),
  phone TEXT CHECK (phone GLOB '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
  created_at TEXT NOT NULL
);

CREATE TABLE lab_reports (
  id TEXT PRIMARY KEY,
  dossier_number TEXT NOT NULL UNIQUE,
  patient_id TEXT NOT NULL REFERENCES patients(id),
  access_code_hash TEXT NOT NULL,
  exam_date TEXT NOT NULL,
  prescriber TEXT,
  notes TEXT,
  status TEXT NOT NULL CHECK (status IN ('draft', 'published', 'archived')) DEFAULT 'draft',
  pdf_r2_key TEXT,
  png_r2_key TEXT,
  created_by TEXT REFERENCES staff_users(id),
  published_at TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE lab_analysis_items (
  id TEXT PRIMARY KEY,
  report_id TEXT NOT NULL REFERENCES lab_reports(id) ON DELETE CASCADE,
  category TEXT NOT NULL,
  exam_name TEXT NOT NULL,
  result_value TEXT NOT NULL,
  unit TEXT,
  reference_range TEXT,
  flag TEXT CHECK (flag IN ('normal', 'low', 'high', 'critical', 'info')),
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE report_seals (
  id TEXT PRIMARY KEY,
  report_id TEXT NOT NULL REFERENCES lab_reports(id) ON DELETE CASCADE,
  verification_code TEXT NOT NULL UNIQUE,
  document_sha256 TEXT NOT NULL,
  seal_status TEXT NOT NULL CHECK (seal_status IN ('valid', 'superseded', 'revoked')) DEFAULT 'valid',
  sealed_at TEXT NOT NULL,
  sealed_by TEXT REFERENCES staff_users(id)
);

CREATE TABLE audit_logs (
  id TEXT PRIMARY KEY,
  actor_type TEXT NOT NULL CHECK (actor_type IN ('staff', 'patient', 'verifier', 'system')),
  actor_identifier TEXT NOT NULL,
  action TEXT NOT NULL,
  target_type TEXT NOT NULL,
  target_id TEXT NOT NULL,
  metadata_json TEXT,
  created_at TEXT NOT NULL
);

-- SQLite n'indexe pas automatiquement les clés étrangères.
CREATE INDEX idx_lab_reports_patient ON lab_reports(patient_id);
CREATE INDEX idx_lab_items_report ON lab_analysis_items(report_id, sort_order);
CREATE INDEX idx_report_seals_report ON report_seals(report_id);
-- Un seul scellement 'valid' par bulletin ; les anciens passent en 'superseded'.
CREATE UNIQUE INDEX uniq_report_seals_valid ON report_seals(report_id) WHERE seal_status = 'valid';
CREATE INDEX idx_audit_logs_target ON audit_logs(target_type, target_id);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at);
```

// --- 5. ROUTES API & COMPILATION TYPST ---
#h1[5. Contrat des routes API et génération Typst]
- *`POST /api/patient/lookup`* *(Turnstile + Rate Limit)* : vérifie dossier + code d'accès ; retourne le bulletin, l'historique du patient et un jeton/session de téléchargement.
- *`GET /api/patient/reports/:reportId/download?format=pdf|png`* : vérifie l'autorisation patient et streame l'objet *PDF* ou *PNG* depuis *R2*.
- *`POST /api/verify`* *(Turnstile + Rate Limit)* : vérifie numéro de dossier + code de vérification ; retourne l'état du scellement (`valid`/`superseded`/`revoked`), le hash `SHA-256` et les résultats publiés.
- *`GET / POST /api/lab/reports`* & *`POST /api/lab/reports/:id/publish`* *(Cloudflare Access `lab_tech`/`admin`)* : création/recherche de dossiers, calcul du scellement `SHA-256`, stockage *PDF*\/*PNG* dans *R2*, publication et log d'audit.
- *`GET / POST / PATCH /api/admin/staff`* & *`GET /api/admin/audit-logs`* *(Cloudflare Access `admin`)* : gestion des habilitations du personnel et consultation des logs d'audit.

```text
Export PDF officiel (impression / archive)
typst compile bulletin.typ /tmp/bulletin.pdf

Export PNG (aperçu / partage mobile rapide)
typst compile --format png --ppi 200 bulletin.typ /tmp/bulletin-{p}.png
```

// --- 6. DOMAINES, EMAILS, SECRETS & SAP (12 MOIS) ---
#h1[6. Domaines, emails, déploiement et SAP (1 an)]
- *Domaines & routage :* privilégier un domaine sans tiret (ex. `centreelchai.com`), optionnellement complété par `.ht` / `.med.ht` via Access Haiti ; isoler `/lab*` ou `lab.<domaine>` derrière *Cloudflare Access*.
- *Emails professionnels :* configurer la redirection (`contact@`, `labo@`, `admin@`) via un service dédié avec enregistrements `MX`, `SPF`, `DKIM` et `DMARC` ; ne jamais envoyer de résultats nominatifs ni de codes d'accès par email standard.
- *Secrets & déploiement :* configurer les bindings `DB` et `REPORTS_BUCKET` dans `wrangler.toml`, définir `TURNSTILE_SECRET_KEY`, `ACCESS_CODE_PEPPER` et `SESSION_SIGNING_SECRET` via `wrangler secret put`, appliquer les migrations (`npx wrangler d1 migrations apply <DB_NAME> --remote`) et déployer (`npx wrangler deploy`).
- *SAP (12 mois) :* correction des anomalies du portail, du labo, de l'admin, de la vérification de scellement et de l'export PDF/PNG ; assistance aux utilisateurs ; sauvegardes régulières de *D1* et contrôle de *R2* ; revue périodique des accès, logs d'audit, domaines et DNS (hors nouveaux modules majeurs et frais tiers récurrents).
