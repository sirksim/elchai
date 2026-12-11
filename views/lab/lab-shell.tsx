import type { PropsWithChildren } from "hono/jsx";
import { useRequestContext } from "hono/jsx-renderer";
import { demoActors } from "../../data";

const labLinks = [
  { href: "/lab", label: "Dossiers" },
  { href: "/lab/nouveau", label: "Nouveau dossier" },
  { href: "/lab/admin", label: "Administration" },
];

export function LabShell({ children }: PropsWithChildren) {
  const path = useRequestContext().req.path;
  const actor = path.startsWith("/lab/admin")
    ? demoActors.admin
    : demoActors.lab_tech;

  return (
    <div className="lab">
      <p className="lab-banner">
        <strong>Démo</strong> — en production, cet espace est réservé au
        personnel autorisé (Cloudflare Access). Connecté : {actor}
      </p>
      <nav className="lab-nav" aria-label="Espace laboratoire">
        <ul>
          {labLinks.map(({ href, label }) => (
            <li>
              <a href={href} aria-current={path === href ? "page" : undefined}>
                {label}
              </a>
            </li>
          ))}
        </ul>
      </nav>
      {children}
    </div>
  );
}
