import app from "./app";

// Cloudflare Pages entry, bundled to dist/_worker.js by build.ts. /public/* is
// excluded in _routes.json, so Pages serves those files without invoking it.
export default app;
