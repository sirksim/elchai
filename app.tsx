import { Hono } from "hono";
import { jsxRenderer } from "hono/jsx-renderer";
import { Home } from "./views/home";
import { Login } from "./views/login";
import { Results } from "./views/results";
import { Layout } from "./views/layout";
import { findDossier } from "./data";
import { lab } from "./lab";
import { NotFound } from "./views/not-found";

// Runtime-neutral: shared by the Bun dev server (index.tsx) and the
// Cloudflare Pages worker (worker.ts). Static files are each entry's concern.
const app = new Hono();

app.use(jsxRenderer(Layout));

app.get("/", (c) => c.render(<Home />));

app.get("/result", (c) => c.redirect("/resultats"));
app.get("/resultats", (c) => c.render(<Login />));
app.post("/resultats", async (c) => {
  const body = await c.req.parseBody();
  const numero = String(body.num ?? "");
  const code = String(body.code ?? "");
  const dossier = findDossier(numero, code);
  if (!dossier) {
    c.status(401);
    return c.render(
      <Login
        numero={numero}
        error="Numéro de dossier ou code d'accès incorrect. Vérifiez votre reçu d'examen."
      />,
    );
  }
  return c.render(<Results dossier={dossier} />);
});

// Mounted after jsxRenderer so the lab pages share the site layout.
app.route("/lab", lab);

app.notFound((c) => {
  c.status(404);
  return c.render(<NotFound />);
});

export default app;
