import { serveStatic } from "@hono/bun";
import app from "./app";

// Local dev server (`bun run dev`). On Cloudflare, worker.ts is used instead.

const bootId = Date.now().toString(); // new value on each --hot reload
app.get("/__dev/boot", (c) => c.text(bootId));

// Registered after the routes but still reached: no route matches /public/*,
// so the request falls through to this middleware before notFound.
app.use("/public/*", serveStatic({ root: "./" }));

export default app;
