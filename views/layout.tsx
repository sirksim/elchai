import type { PropsWithChildren } from "hono/jsx";
import { useRequestContext } from "hono/jsx-renderer";

const navLinks = [
  { href: "/", label: "Accueil" },
  { href: "/resultats", label: "Résultats" },
];

export const Layout = ({ children }: PropsWithChildren) => {
  const path = useRequestContext().req.path;
  return (
    <html lang="fr">
      <head>
        <meta charset="UTF-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1.0" />
        <title>Centre Médical El-Chaï — Laboratoire</title>
        <link rel="icon" type="image/svg+xml" href="/public/favicon.svg" />
        <link rel="stylesheet" href="/public/styles.css" />
      </head>
      <body>
        <dialog popover="auto" id="language-switcher">
          <ul>
            <li aria-current="true">FR — Français</li>
            <li className="muted">EN — English (bientôt)</li>
          </ul>
        </dialog>
        <header>
          <a className="logo" href="/">
            <img src="/public/logo-elchai.svg" alt="Logo El-Chaï" />
          </a>
          <nav>
            <ul>
              {navLinks.map(({ href, label }) => (
                <li>
                  <a
                    href={href}
                    aria-current={path === href ? "page" : undefined}
                  >
                    {label}
                  </a>
                </li>
              ))}
            </ul>
          </nav>
          <button
            command="toggle-popover"
            commandfor="language-switcher"
            type="button"
          >
            FR
          </button>
        </header>
        <main>{children}</main>
        <footer>
          <div className="wrapper">
            <p>
              <strong>Centre Médical El-Chaï</strong> — Laboratoire d'Analyses
              Médicales
            </p>
            <p>#3 Rue Thomas Edison, Delmas 33, Port-au-Prince, Haïti</p>
            <p>
              Tél. : (509) 3101-6231 / 3556-9526 · centremedicalelchai@gmail.com
            </p>
            <p>
              <a href="/lab">Espace laboratoire</a>
            </p>
          </div>
        </footer>
        {process.env.NODE_ENV !== "production" && (
          <script
            dangerouslySetInnerHTML={{
              __html: `let id;setInterval(async()=>{try{const r=await(await fetch('/__dev/boot')).text();if(id&&r!==id)location.reload();id=r}catch{}},1000)`,
            }}
          />
        )}
      </body>
    </html>
  );
};
