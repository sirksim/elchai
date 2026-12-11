import type { AuditEntry, StaffUser } from "../../data";
import { LabShell } from "./lab-shell";

const roleLabels = { admin: "Administrateur", lab_tech: "Technicien de laboratoire" };

const dateFormat = new Intl.DateTimeFormat("fr-FR", {
  dateStyle: "short",
  timeStyle: "medium",
});

export function Admin({
  staff,
  audit,
  error,
}: {
  staff: StaffUser[];
  audit: AuditEntry[];
  error?: string;
}) {
  return (
    <LabShell>
      <section className="card">
        <h1>Gestion des accès du personnel</h1>
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Nom</th>
                <th>Email</th>
                <th>Rôle</th>
                <th>Statut</th>
                <th></th>
              </tr>
            </thead>
            <tbody>
              {staff.map((s) => (
                <tr>
                  <td>
                    {s.prenom} {s.nom}
                  </td>
                  <td>{s.email}</td>
                  <td>{roleLabels[s.role]}</td>
                  <td>
                    <span className={`pill ${s.actif ? "pill-normal" : "pill-info"}`}>
                      {s.actif ? "Actif" : "Inactif"}
                    </span>
                  </td>
                  <td>
                    <form method="post" action="/lab/admin/staff/toggle">
                      <input type="hidden" name="email" value={s.email} />
                      <button type="submit" className="btn btn-secondary btn-small">
                        {s.actif ? "Révoquer" : "Réactiver"}
                      </button>
                    </form>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <h2>Ajouter un membre du personnel</h2>
        {error && (
          <p className="error" role="alert">
            {error}
          </p>
        )}
        <form className="form-grid" method="post" action="/lab/admin/staff">
          <div className="form-control">
            <label htmlFor="prenom">Prénom</label>
            <input type="text" id="prenom" name="prenom" required />
          </div>
          <div className="form-control">
            <label htmlFor="nom">Nom</label>
            <input type="text" id="nom" name="nom" required />
          </div>
          <div className="form-control">
            <label htmlFor="email">Email professionnel</label>
            <input type="email" id="email" name="email" required />
          </div>
          <div className="form-control">
            <label htmlFor="role">Rôle</label>
            <select id="role" name="role">
              <option value="lab_tech">{roleLabels.lab_tech}</option>
              <option value="admin">{roleLabels.admin}</option>
            </select>
          </div>
          <div className="form-actions">
            <button type="submit" className="btn btn-primary">
              Ajouter l'accès
            </button>
          </div>
        </form>
      </section>

      <section className="card">
        <h2>Journal d'audit</h2>
        {audit.length === 0 ? (
          <p className="muted">
            Aucune action enregistrée depuis le démarrage de la démo.
          </p>
        ) : (
          <div className="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Date</th>
                  <th>Acteur</th>
                  <th>Action</th>
                  <th>Cible</th>
                </tr>
              </thead>
              <tbody>
                {audit.map((a) => (
                  <tr>
                    <td>{dateFormat.format(a.date)}</td>
                    <td>{a.acteur}</td>
                    <td>{a.action}</td>
                    <td>{a.cible}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </LabShell>
  );
}
