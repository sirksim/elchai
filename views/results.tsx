import type { Child } from "hono/jsx";
import type { Dossier, Flag } from "../data";

// Same labels and colours as the statut() helper in bulletin-demo.typ.
const statuts: Record<Flag, string> = {
  normal: "Normal",
  low: "Bas",
  high: "Élevé",
  critical: "Critique",
  info: "Info",
};

type ResultsProps = {
  dossier: Dossier;
  // Replaces the default "Nouvelle recherche" link, e.g. on the lab pages.
  actions?: Child;
};

export function Results({ dossier, actions }: ResultsProps) {
  return (
    <section className="results card">
      <div className="results-head">
        <h1>Résultats d'analyses de laboratoire</h1>
        {dossier.pdfUrl ? (
          <a className="btn btn-primary" href={dossier.pdfUrl} download>
            Télécharger le bulletin PDF officiel
          </a>
        ) : (
          <p className="muted small">
            Bulletin PDF généré à la publication (en production).
          </p>
        )}
      </div>

      <dl className="patient">
        <div>
          <dt>Patient</dt>
          <dd>{dossier.patient}</dd>
        </div>
        <div>
          <dt>N° dossier</dt>
          <dd>{dossier.numero}</dd>
        </div>
        <div>
          <dt>Date de l'examen</dt>
          <dd>{dossier.dateExamen}</dd>
        </div>
        <div>
          <dt>Statut</dt>
          <dd>
            <span className="pill pill-normal">{dossier.statut}</span>
          </dd>
        </div>
      </dl>

      {dossier.sections.map((section) => (
        <div className="section">
          <h2>{section.titre}</h2>
          <div className="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Examen</th>
                  <th>Résultat</th>
                  <th>Unité</th>
                  <th>Valeurs de référence</th>
                  <th>Statut</th>
                </tr>
              </thead>
              <tbody>
                {section.analyses.map((a) => (
                  <tr>
                    <td>{a.examen}</td>
                    <td>
                      <strong>{a.resultat}</strong>
                    </td>
                    <td>{a.unite}</td>
                    <td>{a.reference}</td>
                    <td>
                      <span className={`pill pill-${a.flag}`}>
                        {statuts[a.flag]}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      ))}

      <p className="muted small">
        Résultats transmis sous réserve d'interprétation clinique par le médecin
        traitant. {actions ?? <a href="/resultats">Nouvelle recherche</a>}
      </p>
    </section>
  );
}
