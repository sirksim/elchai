import type { Dossier } from "../../data";
import { LabShell } from "./lab-shell";

export function Dossiers({ dossiers, q }: { dossiers: Dossier[]; q: string }) {
  return (
    <LabShell>
      <section className="card">
        <div className="results-head">
          <h1>Dossiers patients</h1>
          <a className="btn btn-primary" href="/lab/nouveau">
            Nouveau dossier
          </a>
        </div>

        <form className="search" method="get" action="/lab">
          <input
            type="search"
            name="q"
            value={q}
            placeholder="Rechercher par n° de dossier ou nom du patient"
            aria-label="Rechercher un dossier"
          />
          <button type="submit" className="btn btn-secondary">
            Rechercher
          </button>
        </form>

        {dossiers.length === 0 ? (
          <p className="muted">Aucun dossier ne correspond à « {q} ».</p>
        ) : (
          <div className="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>N° dossier</th>
                  <th>Patient</th>
                  <th>Date de l'examen</th>
                  <th>Analyses</th>
                  <th>Statut</th>
                </tr>
              </thead>
              <tbody>
                {dossiers.map((d) => (
                  <tr>
                    <td>
                      <a href={`/lab/dossiers/${d.numero}`}>{d.numero}</a>
                    </td>
                    <td>{d.patient}</td>
                    <td>{d.dateExamen}</td>
                    <td>
                      {d.sections.reduce((n, s) => n + s.analyses.length, 0)}
                    </td>
                    <td>
                      <span className="pill pill-normal">{d.statut}</span>
                    </td>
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
