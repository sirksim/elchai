export type Flag = "normal" | "low" | "high" | "critical" | "info";

export type Analyse = {
  examen: string;
  resultat: string;
  unite: string;
  reference: string;
  flag: Flag;
};

export type Dossier = {
  numero: string;
  code: string;
  patient: string;
  dateExamen: string;
  statut: string;
  prescripteur?: string;
  // Only the seed dossier has a real PDF; production generates one per publication.
  pdfUrl?: string;
  sections: { titre: string; analyses: Analyse[] }[];
};

// Same fictitious dossier as bulletin-demo.typ, so the page and the PDF bulletin match.
const dossiers: Dossier[] = [
  {
    numero: "LAB-2026-00000",
    code: "DEMO-2026",
    patient: "Patient TEST",
    dateExamen: "08-12-2026",
    statut: "Validé",
    pdfUrl: "/public/bulletin-demo.pdf",
    sections: [
      {
        titre: "Hématologie",
        analyses: [
          { examen: "Globules rouges", resultat: "4.8", unite: "M/mm3", reference: "H : 4.5-6 • F : 4.3-5.5", flag: "normal" },
          { examen: "Globules blancs", resultat: "3 900", unite: "/mm3", reference: "4 500-10 500", flag: "low" },
          { examen: "Hématocrite", resultat: "42", unite: "%", reference: "H : 40-45 • F : 37-47", flag: "normal" },
          { examen: "Hémoglobine", resultat: "14.1", unite: "g/dl", reference: "H : 13-18 • F : 12-16", flag: "normal" },
          { examen: "MCV", resultat: "87.5", unite: "fl", reference: "80-94", flag: "normal" },
          { examen: "MCH", resultat: "29.4", unite: "pg", reference: "26-34", flag: "normal" },
          { examen: "MCHC", resultat: "33.6", unite: "%", reference: "32-36", flag: "normal" },
          { examen: "Polynucléaires", resultat: "52", unite: "%", reference: "50-65", flag: "normal" },
          { examen: "Lymphocytes", resultat: "44", unite: "%", reference: "25-40", flag: "high" },
          { examen: "Plaquettes", resultat: "240 000", unite: "/mm3", reference: "150 000-385 000", flag: "normal" },
        ],
      },
      {
        titre: "Biochimie / Sérologie",
        analyses: [
          { examen: "Glycémie", resultat: "98.0", unite: "mg/dl", reference: "65-115", flag: "normal" },
        ],
      },
      {
        titre: "Hormonologie",
        analyses: [
          { examen: "Prolactine", resultat: "18.50", unite: "ng/ml", reference: "Valeurs de référence selon profil", flag: "info" },
        ],
      },
    ],
  },
];

export const demoCredentials = { numero: dossiers[0]!.numero, code: dossiers[0]!.code };

export function findDossier(numero: string, code: string): Dossier | undefined {
  const n = numero.trim().toUpperCase();
  const c = code.trim().toUpperCase();
  return dossiers.find((d) => d.numero === n && d.code === c);
}

export function getDossier(numero: string): Dossier | undefined {
  return dossiers.find((d) => d.numero === numero.trim().toUpperCase());
}

export function listDossiers(q = ""): Dossier[] {
  const needle = q.trim().toLowerCase();
  return dossiers
    .filter(
      (d) =>
        !needle ||
        d.numero.toLowerCase().includes(needle) ||
        d.patient.toLowerCase().includes(needle),
    )
    .toReversed();
}

// --- Catalogue d'examens (espace laboratoire) ---

export type CatalogueItem = {
  id: string;
  examen: string;
  unite: string;
  reference: string;
  // Absent when the range depends on sex or isn't numeric.
  min?: number;
  max?: number;
  textReference?: boolean;
};

export const catalogue: { titre: string; items: CatalogueItem[] }[] = [
  {
    titre: "Hématologie",
    items: [
      { id: "gr", examen: "Globules rouges", unite: "M/mm3", reference: "H : 4.5-6 • F : 4.3-5.5" },
      { id: "gb", examen: "Globules blancs", unite: "/mm3", reference: "4 500-10 500", min: 4500, max: 10500 },
      { id: "hct", examen: "Hématocrite", unite: "%", reference: "H : 40-45 • F : 37-47" },
      { id: "hb", examen: "Hémoglobine", unite: "g/dl", reference: "H : 13-18 • F : 12-16" },
      { id: "mcv", examen: "MCV", unite: "fl", reference: "80-94", min: 80, max: 94 },
      { id: "mch", examen: "MCH", unite: "pg", reference: "26-34", min: 26, max: 34 },
      { id: "mchc", examen: "MCHC", unite: "%", reference: "32-36", min: 32, max: 36 },
      { id: "pnn", examen: "Polynucléaires", unite: "%", reference: "50-65", min: 50, max: 65 },
      { id: "lym", examen: "Lymphocytes", unite: "%", reference: "25-40", min: 25, max: 40 },
      { id: "plq", examen: "Plaquettes", unite: "/mm3", reference: "150 000-385 000", min: 150000, max: 385000 },
    ],
  },
  {
    titre: "Biochimie / Sérologie",
    items: [
      { id: "glu", examen: "Glycémie", unite: "mg/dl", reference: "65-115", min: 65, max: 115 },
    ],
  },
  {
    titre: "Hormonologie",
    items: [
      { id: "prl", examen: "Prolactine", unite: "ng/ml", reference: "Valeurs de référence selon profil", textReference: true },
    ],
  },
];

export function computeFlag(value: string, item: CatalogueItem): Flag {
  if (item.textReference) return "info";
  const n = Number(value.replace(/\s/g, "").replace(",", "."));
  if (Number.isNaN(n)) return "normal";
  if (item.min !== undefined && n < item.min) return "low";
  if (item.max !== undefined && n > item.max) return "high";
  return "normal";
}

// --- Personnel & journal d'audit (espace administration) ---

export type Role = "admin" | "lab_tech";

export type StaffUser = {
  prenom: string;
  nom: string;
  email: string;
  role: Role;
  actif: boolean;
};

export type AuditEntry = { date: Date; acteur: string; action: string; cible: string };

// No real login in the demo (Cloudflare Access in production): actions are
// attributed to these fixed users.
export const demoActors = {
  lab_tech: "Dr. J. Baptiste (lab_tech)",
  admin: "Direction du laboratoire (admin)",
};

const staff: StaffUser[] = [
  { prenom: "Marie", nom: "Direction", email: "admin@centreelchai.com", role: "admin", actif: true },
  { prenom: "Jean", nom: "Baptiste", email: "j.baptiste@centreelchai.com", role: "lab_tech", actif: true },
  { prenom: "Rose", nom: "Michel", email: "r.michel@centreelchai.com", role: "lab_tech", actif: false },
];

const audit: AuditEntry[] = [];

function logAudit(acteur: string, action: string, cible: string) {
  audit.push({ date: new Date(), acteur, action, cible });
}

export function listAudit(limit = 20): AuditEntry[] {
  return audit.toReversed().slice(0, limit);
}

export function listStaff(): StaffUser[] {
  return staff;
}

export function addStaff(user: Omit<StaffUser, "actif">): string | undefined {
  const email = user.email.trim().toLowerCase();
  if (staff.some((s) => s.email === email)) {
    return "Un membre du personnel utilise déjà cette adresse email.";
  }
  staff.push({ ...user, email, actif: true });
  logAudit(demoActors.admin, "Ajout d'un accès", `${email} (${user.role})`);
}

export function toggleStaff(email: string) {
  const user = staff.find((s) => s.email === email);
  if (!user) return;
  user.actif = !user.actif;
  logAudit(demoActors.admin, user.actif ? "Activation d'un accès" : "Révocation d'un accès", email);
}

// --- Création de dossiers ---

let lastNumber = 412;

// No 0/O or 1/I/L, so codes copied from a paper receipt aren't misread.
const CODE_ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";

function generateCode(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(8));
  const chars = Array.from(bytes, (b) => CODE_ALPHABET[b % CODE_ALPHABET.length]);
  return `${chars.slice(0, 4).join("")}-${chars.slice(4).join("")}`;
}

export function createDossier(input: {
  patient: string;
  dateExamen: string;
  prescripteur?: string;
  resultats: Record<string, string>;
}): Dossier {
  const sections = catalogue
    .map(({ titre, items }) => ({
      titre,
      analyses: items
        .filter((item) => input.resultats[item.id]?.trim())
        .map((item) => {
          const resultat = input.resultats[item.id]!.trim();
          return {
            examen: item.examen,
            resultat,
            unite: item.unite,
            reference: item.reference,
            flag: computeFlag(resultat, item),
          };
        }),
    }))
    .filter((s) => s.analyses.length > 0);

  lastNumber += 1;
  const dossier: Dossier = {
    numero: `LAB-2026-${String(lastNumber).padStart(5, "0")}`,
    code: generateCode(),
    patient: input.patient.trim(),
    dateExamen: input.dateExamen,
    prescripteur: input.prescripteur?.trim() || undefined,
    statut: "Publié",
    sections,
  };
  dossiers.push(dossier);
  logAudit(demoActors.lab_tech, "Publication d'un bulletin", dossier.numero);
  return dossier;
}
