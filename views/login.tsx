import { demoCredentials } from "../data";

type LoginProps = { numero?: string; error?: string };

export function Login({ numero = "", error }: LoginProps) {
  return (
    <section className="login">
      <form className="card" method="post" action="/resultats">
        <h1>Consulter vos résultats d'examens</h1>
        <p className="muted">
          Accédez en toute sécurité à vos analyses de laboratoire.
        </p>

        {error && (
          <p className="error" role="alert">
            {error}
          </p>
        )}

        <div className="form-control">
          <label htmlFor="num">Numéro de dossier</label>
          <input
            type="text"
            name="num"
            id="num"
            value={numero}
            placeholder="Ex : LAB-2026-00412"
            required
          />
        </div>
        <div className="form-control">
          <label htmlFor="code">Code d'accès confidentiel</label>
          <input
            type="password"
            name="code"
            id="code"
            placeholder="Ex : K9MP-4XLQ"
            required
          />
        </div>
        <button type="submit" className="btn btn-primary">
          Accéder à mes résultats
        </button>

        <p className="demo">
          <strong>Démo :</strong> dossier <code>{demoCredentials.numero}</code>{" "}
          · code <code>{demoCredentials.code}</code>
        </p>
      </form>
      <p className="help">
        <strong>Besoin d'aide ?</strong> Contactez la réception au{" "}
        <a href="tel:+50931016231">(509) 3101-6231</a> ·{" "}
        <a href="mailto:centremedicalelchai@gmail.com">
          centremedicalelchai@gmail.com
        </a>
        <br />
        ou consultez votre reçu d'examen.
      </p>
    </section>
  );
}
