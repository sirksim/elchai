// Cloudflare Pages build (`bun run build`, output directory `dist`).
//
// dist/
//   _worker.js    the Hono app, run by Pages Functions ("advanced mode")
//   _routes.json  sends /public/* straight to the static files
//   public/       copied as is: the site links to /public/… on both runtimes
import { cp, mkdir, rm } from "node:fs/promises";

const out = "dist";

await rm(out, { recursive: true, force: true });
await mkdir(out);

const result = await Bun.build({
  entrypoints: ["worker.ts"],
  outdir: out,
  naming: "_worker.js",
  target: "browser",
  format: "esm",
  minify: true,
  // There is no `process` on Workers: views/layout.tsx reads NODE_ENV to hide
  // the dev reload script, so it must be inlined at build time.
  define: { "process.env.NODE_ENV": '"production"' },
});
if (!result.success) {
  for (const log of result.logs) console.error(log);
  process.exit(1);
}

await cp("public", `${out}/public`, { recursive: true });

await Bun.write(
  `${out}/_routes.json`,
  JSON.stringify({ version: 1, include: ["/*"], exclude: ["/public/*"] }, null, 2),
);

const pdf = Bun.file(`${out}/public/bulletin-demo.pdf`);
if (!(await pdf.exists())) {
  console.warn("⚠ public/bulletin-demo.pdf missing: run `bun run pdf` and commit it.");
}

console.log(`Built ${out}/ (worker ${(result.outputs[0]!.size / 1024).toFixed(1)} KB)`);
