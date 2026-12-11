import type { Dossier } from "../../data";
import { Results } from "../results";
import { LabShell } from "./lab-shell";

export function DossierLab({ dossier }: { dossier: Dossier }) {
  return (
    <LabShell>
      <div className="dossier-layout">
        <section className="receipt card">
          <img src="/public/logo-elchai.svg" alt="Logo El-Chaï" />
          <h1>Centre Médical El-Chaï</h1>
          <p className="muted">Reçu d'accès patient — Laboratoire</p>

          <div className="receipt-code">
            <span>Code d'accès</span>
            <strong>{dossier.code}</strong>
          </div>

          <dl>
            <div>
              <dt>N° dossier</dt>
              <dd>{dossier.numero}</dd>
            </div>
            <div>
              <dt>Patient</dt>
              <dd>{dossier.patient}</dd>
            </div>
            <div>
              <dt>Date</dt>
              <dd>{dossier.dateExamen}</dd>
            </div>
            <div>
              <dt>Consultation en ligne</dt>
              <dd>centreelchai.com</dd>
            </div>
          </dl>

          <p className="muted small">
            Remettre ce reçu au patient. Les résultats sont consultables en
            ligne dès publication.
          </p>
          <button type="button" className="btn btn-primary" onclick="print()">
            Imprimer le reçu
          </button>
        </section>

        <Results
          dossier={dossier}
          actions={<a href="/lab">Retour aux dossiers</a>}
        />
      </div>
    </LabShell>
  );
}
