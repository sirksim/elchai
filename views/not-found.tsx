type NotFoundProps = {
  title?: string;
  message?: string;
  backHref?: string;
  backLabel?: string;
};

export function NotFound({
  title = "Page introuvable",
  message = "La page que vous cherchez n'existe pas ou a été déplacée.",
  backHref = "/",
  backLabel = "Retour à l'accueil",
}: NotFoundProps) {
  // The patient shortcut only makes sense on the public site, not the lab pages.
  const isPublic = backHref === "/";

  return (
    <section className="not-found card">
      <p className="not-found-code" aria-hidden="true">
        404
      </p>
      <h1>{title}</h1>
      <p className="muted">{message}</p>
      <div className="not-found-actions">
        <a className="btn btn-primary" href={backHref}>
          {backLabel}
        </a>
        {isPublic && (
          <a className="btn btn-secondary" href="/resultats">
            Consulter mes résultats
          </a>
        )}
      </div>
    </section>
  );
}
