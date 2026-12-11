import { catalogue } from "../../data";
import { LabShell } from "./lab-shell";

export type NouveauValues = {
  patient: string;
  dateExamen: string;
  prescripteur: string;
  resultats: Record<string, string>;
};

// Every catalogue row is rendered server-side (so saving and error re-renders
// need no special handling); this only hides empty rows and lets the
// technician reveal the exams the patient actually took.
const examPickerScript = `(() => {
  const form = document.currentScript.closest("form");
  const picker = form.querySelector(".exam-picker");
  const search = form.querySelector("#exam-search");
  const empty = form.querySelector("#exam-empty");
  const rows = [...form.querySelectorAll("[data-exam]")];

  const refresh = () => {
    for (const section of form.querySelectorAll("[data-exam-section]")) {
      section.hidden = !section.querySelector("[data-exam]:not([hidden])");
    }
    empty.hidden = rows.some((row) => !row.hidden);
  };

  const find = (query) => {
    const q = query.trim().toLowerCase();
    if (!q) return undefined;
    const exact = rows.find((row) => row.dataset.exam.toLowerCase() === q);
    if (exact) return exact;
    const partial = rows.filter((row) => row.dataset.exam.toLowerCase().includes(q));
    return partial.length === 1 ? partial[0] : undefined;
  };

  const add = () => {
    const row = find(search.value);
    if (!row) {
      search.setCustomValidity("Choisissez une analyse dans la liste.");
      search.reportValidity();
      return;
    }
    row.hidden = false;
    refresh();
    search.value = "";
    row.querySelector("input").focus();
  };

  for (const row of rows) {
    row.hidden = !row.querySelector("input").value;
    row.querySelector("[data-remove]").hidden = false;
  }
  picker.hidden = false;
  refresh();

  form.querySelector("#exam-add").addEventListener("click", add);
  search.addEventListener("input", () => search.setCustomValidity(""));
  search.addEventListener("keydown", (event) => {
    if (event.key === "Enter") {
      event.preventDefault(); // Enter would otherwise submit the whole form
      add();
    }
  });
  form.addEventListener("click", (event) => {
    const button = event.target.closest("[data-remove]");
    if (!button) return;
    const row = button.closest("[data-exam]");
    row.querySelector("input").value = "";
    row.hidden = true;
    refresh();
    search.focus();
  });
})();`;

export function Nouveau({
  values,
  error,
}: {
  values: NouveauValues;
  error?: string;
}) {
  return (
    <LabShell>
      <form className="card lab-form" method="post" action="/lab/nouveau">
        <h1>Saisie de dossier &amp; analyses</h1>

        {error && (
          <p className="error" role="alert">
            {error}
          </p>
        )}

        <fieldset className="form-grid">
          <legend>Informations du dossier</legend>
          <div className="form-control">
            <label htmlFor="patient">Nom du patient</label>
            <input
              type="text"
              id="patient"
              name="patient"
              value={values.patient}
              required
            />
          </div>
          <div className="form-control">
            <label htmlFor="dateExamen">Date de l'examen</label>
            <input
              type="date"
              id="dateExamen"
              name="dateExamen"
              value={values.dateExamen}
              required
            />
          </div>
          <div className="form-control">
            <label htmlFor="prescripteur">Prescripteur</label>
            <input
              type="text"
              id="prescripteur"
              name="prescripteur"
              value={values.prescripteur}
              placeholder="Ex : Dr. M.-L. Duval"
            />
          </div>
        </fieldset>

        {/* Hidden until the script runs: without JS the form falls back to
            the full list of exams, which still submits correctly. */}
        <div className="search exam-picker" hidden>
          <label htmlFor="exam-search">Ajouter une analyse</label>
          <input
            type="search"
            id="exam-search"
            list="exam-options"
            placeholder="Rechercher une analyse (ex : Glycémie)"
            autocomplete="off"
          />
          <datalist id="exam-options">
            {catalogue.flatMap((section) =>
              section.items.map((item) => <option value={item.examen} />),
            )}
          </datalist>
          <button type="button" id="exam-add" className="btn btn-secondary">
            Ajouter
          </button>
        </div>

        <p className="muted small">
          Le statut (normal, bas, élevé) est calculé à la publication.
        </p>
        <p id="exam-empty" className="muted" hidden>
          Aucune analyse ajoutée. Recherchez une analyse ci-dessus pour
          commencer.
        </p>

        {catalogue.map((section) => (
          <div className="section" data-exam-section>
            <h2>{section.titre}</h2>
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>Examen</th>
                    <th>Résultat</th>
                    <th>Unité</th>
                    <th>Valeurs de référence</th>
                    <th></th>
                  </tr>
                </thead>
                <tbody>
                  {section.items.map((item) => (
                    <tr data-exam={item.examen}>
                      <td>
                        <label htmlFor={`r-${item.id}`}>{item.examen}</label>
                      </td>
                      <td>
                        <input
                          className="result-input"
                          type="text"
                          inputMode="decimal"
                          id={`r-${item.id}`}
                          name={`r-${item.id}`}
                          value={values.resultats[item.id] ?? ""}
                        />
                      </td>
                      <td>{item.unite}</td>
                      <td>{item.reference}</td>
                      <td>
                        <button
                          type="button"
                          className="btn-remove"
                          data-remove
                          aria-label={`Retirer ${item.examen}`}
                          hidden
                        >
                          ×
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        ))}

        <script dangerouslySetInnerHTML={{ __html: examPickerScript }} />

        <div className="form-actions">
          <a className="btn btn-secondary" href="/lab">
            Annuler
          </a>
          <button type="submit" className="btn btn-primary">
            Publier &amp; générer le reçu
          </button>
        </div>
      </form>
    </LabShell>
  );
}
