import { Hono } from "hono";
import {
  addStaff,
  catalogue,
  createDossier,
  getDossier,
  listAudit,
  listDossiers,
  listStaff,
  toggleStaff,
  type Role,
} from "./data";
import { Admin } from "./views/lab/admin";
import { DossierLab } from "./views/lab/dossier";
import { Dossiers } from "./views/lab/dossiers";
import { Nouveau, type NouveauValues } from "./views/lab/nouveau";
import { NotFound } from "./views/not-found";

export const lab = new Hono();

lab.get("/", (c) => {
  const q = c.req.query("q") ?? "";
  return c.render(<Dossiers dossiers={listDossiers(q)} q={q} />);
});

lab.get("/nouveau", (c) => {
  const today = new Date().toISOString().slice(0, 10);
  return c.render(
    <Nouveau
      values={{ patient: "", dateExamen: today, prescripteur: "", resultats: {} }}
    />,
  );
});

lab.post("/nouveau", async (c) => {
  const body = await c.req.parseBody();
  const field = (name: string) => String(body[name] ?? "").trim();
  const values: NouveauValues = {
    patient: field("patient"),
    dateExamen: field("dateExamen"),
    prescripteur: field("prescripteur"),
    resultats: Object.fromEntries(
      catalogue.flatMap((s) => s.items).map((item) => [item.id, field(`r-${item.id}`)]),
    ),
  };

  const error = !values.patient
    ? "Le nom du patient est obligatoire."
    : !/^\d{4}-\d{2}-\d{2}$/.test(values.dateExamen)
      ? "La date de l'examen est invalide."
      : !Object.values(values.resultats).some(Boolean)
        ? "Saisissez au moins un résultat d'analyse."
        : undefined;
  if (error) {
    c.status(400);
    return c.render(<Nouveau values={values} error={error} />);
  }

  // <input type="date"> sends YYYY-MM-DD; dossiers display DD-MM-YYYY like the bulletin.
  const [y, m, d] = values.dateExamen.split("-");
  const dossier = createDossier({ ...values, dateExamen: `${d}-${m}-${y}` });
  return c.redirect(`/lab/dossiers/${dossier.numero}`, 303);
});

lab.get("/dossiers/:numero", (c) => {
  const numero = c.req.param("numero");
  const dossier = getDossier(numero);
  if (!dossier) {
    c.status(404);
    return c.render(
      <NotFound
        title="Dossier introuvable"
        message={`Aucun dossier ne correspond au numéro ${numero}.`}
        backHref="/lab"
        backLabel="Retour aux dossiers"
      />,
    );
  }
  return c.render(<DossierLab dossier={dossier} />);
});

lab.get("/admin", (c) =>
  c.render(<Admin staff={listStaff()} audit={listAudit()} />),
);

lab.post("/admin/staff", async (c) => {
  const body = await c.req.parseBody();
  const role: Role = body.role === "admin" ? "admin" : "lab_tech";
  const error = addStaff({
    prenom: String(body.prenom ?? "").trim(),
    nom: String(body.nom ?? "").trim(),
    email: String(body.email ?? ""),
    role,
  });
  if (error) {
    c.status(400);
    return c.render(<Admin staff={listStaff()} audit={listAudit()} error={error} />);
  }
  return c.redirect("/lab/admin", 303);
});

lab.post("/admin/staff/toggle", async (c) => {
  const body = await c.req.parseBody();
  toggleStaff(String(body.email ?? ""));
  return c.redirect("/lab/admin", 303);
});
