// Starts the backend together with the stand-in for the AI:
//   npm run local
import { spawn } from "node:child_process";

await import("./mock-ai.mjs");
const worker = spawn("npx wrangler dev --ip 127.0.0.1 --port 8787", { shell: true, stdio: "inherit" });
worker.on("exit", (code) => process.exit(code ?? 0));
