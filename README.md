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

## Structure

- `index.tsx` : routes et fichiers statiques (`/public/*`)
- `data.ts` : dossier de démonstration
- `views/` : mise en page, accueil, connexion, résultats
- `public/` : feuille de style, logo, bulletin PDF
- `types/hono-jsx.d.ts` : attributs HTML récents absents des types de Hono (`command`, `commandfor`, `closedby`)
