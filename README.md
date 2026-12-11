# Centre Médical El-Chaï — démo du portail patient

Démo (Hono + Bun) du parcours patient présenté dans les maquettes : page d'accueil, connexion par numéro de dossier et code d'accès, consultation des résultats et téléchargement du bulletin PDF. Les données sont fictives et en mémoire (`data.ts`) ; aucune base de données ni authentification réelle.

## Lancer la démo

```bash
bun install
bun run dev
```

Puis ouvrir http://localhost:3000. La page se recharge automatiquement après chaque modification.

Identifiants de démo : dossier `LAB-2026-00000`, code `DEMO-2026`.

## Bulletin PDF

Le PDF téléchargeable (`public/bulletin-demo.pdf`) est généré depuis `bulletin-demo.typ`, avec les mêmes données et le même rendu que la page `/resultats` (`lab.typ` reste le brouillon) :

```bash
bun run pdf
```

Le script appose le cachet rond (`public/stamp-elchai-round.svg`). Pour le cachet rectangulaire, ou sans cachet (document non signé) :

```bash
typst compile --input cachet=public/stamp-elchai.svg bulletin-demo.typ public/bulletin-demo.pdf
typst compile bulletin-demo.typ public/bulletin-demo.pdf
```

Un bulletin long passe sur plusieurs pages : chaque page porte le patient, le n° de dossier et « Page x / y », et la signature reste toujours avec la dernière section de résultats.

## Déploiement (Cloudflare Pages)

Dans Cloudflare Pages (projet relié au dépôt Git) :

- **Commande de build** : `bun run build`
- **Répertoire de sortie** : `dist` (déjà indiqué dans `wrangler.toml`, avec le drapeau `nodejs_compat` requis)

Le build produit `dist/_worker.js` (l'application Hono, exécutée par Pages Functions), `dist/public/` (fichiers statiques servis directement) et `dist/_routes.json`. Pour tester ce rendu en local : `bun run preview`.

Le bulletin PDF n'est pas généré sur Cloudflare (ni Typst ni la police Segoe UI) : lancez `bun run pdf` en local et commitez `public/bulletin-demo.pdf`, seul PDF suivi par Git.

Les données sont en mémoire : sur Cloudflare, un dossier créé dans `/lab/nouveau` peut disparaître ou ne pas être visible depuis une autre instance. Suffisant pour une démo ; la version réelle utilise une base de données (voir `tech.typ`).

## Structure

- `app.tsx` : routes, commune aux deux environnements
- `index.tsx` : serveur de développement Bun (fichiers statiques, rechargement à chaud)
- `worker.ts` + `build.ts` : point d'entrée et build Cloudflare Pages
- `data.ts` : dossier de démonstration
- `views/` : mise en page, accueil, connexion, résultats
- `public/` : feuille de style, logo, bulletin PDF
- `types/hono-jsx.d.ts` : attributs HTML récents absents des types de Hono (`command`, `commandfor`, `closedby`)
