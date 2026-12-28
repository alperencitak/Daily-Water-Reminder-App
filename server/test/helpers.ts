import { generateKeyPairSync } from "node:crypto";
import { readFileSync } from "node:fs";
import { createServer, type IncomingMessage, type Server } from "node:http";
import type { AddressInfo } from "node:net";
import { DatabaseSync } from "node:sqlite";
import type { Env } from "../src/env";
import worker from "../src/index";

/** The part of D1 the worker uses, on top of a real SQLite. */
export function memoryDb() {
  const db = new DatabaseSync(":memory:");
  db.exec(readFileSync(new URL("../migrations/0001_init.sql", import.meta.url), "utf8"));
  const statement = (sql: string, args: unknown[] = []) => ({
    bind: (...next: unknown[]) => statement(sql, next),
    first: async () => db.prepare(sql).get(...(args as never[])) ?? null,
    run: async () => db.prepare(sql).run(...(args as never[])),
  });
  return { d1: { prepare: (sql: string) => statement(sql) } as unknown as D1Database, db };
}

export interface FakeRequest {
  path: string;
  headers: IncomingMessage["headers"];
  body: any;
}

/** A local HTTP server standing in for Anthropic or Google. */
export async function fakeServer(
  answer: (r: FakeRequest) => { status?: number; body: unknown },
) {
  const seen: FakeRequest[] = [];
  const server: Server = createServer((req, res) => {
    let text = "";
    req.on("data", (d) => (text += d));
    req.on("end", () => {
      let body: unknown = text;
      try {
        body = JSON.parse(text);
      } catch {}
      const r = { path: req.url ?? "", headers: req.headers, body };
      seen.push(r);
      const { status = 200, body: out } = answer(r);
      res.writeHead(status, { "content-type": "application/json" });
      res.end(JSON.stringify(out));
    });
  });
  await new Promise<void>((done) => server.listen(0, "127.0.0.1", done));
  return {
    url: `http://127.0.0.1:${(server.address() as AddressInfo).port}`,
    seen,
    close: () => server.close(),
  };
}

export const modelReply = (output: unknown, stop_reason = "end_turn") => ({
  id: "msg_test",
  type: "message",
  role: "assistant",
  model: "claude-opus-5-6",
  content: [{ type: "text", text: typeof output === "string" ? output : JSON.stringify(output) }],
  stop_reason,
  stop_sequence: null,
  usage: { input_tokens: 1, output_tokens: 1 },
});

const key = generateKeyPairSync("rsa", { modulusLength: 2048 }).privateKey.export({
  type: "pkcs8",
  format: "pem",
});

export function testEnv(over: Partial<Env> = {}): Env {
  return {
    DB: memoryDb().d1,
    ANTHROPIC_API_KEY: "test-key",
    SESSION_SECRET: "test-secret",
    GOOGLE_SERVICE_ACCOUNT: JSON.stringify({ client_email: "bob@test", private_key: key }),
    MODEL: "claude-opus-5-6",
    PACKAGE_NAME: "com.example.water",
    PLUS_PRODUCTS: "bob_plus_monthly,bob_plus_yearly",
    FREE_ANALYSES_PER_MONTH: "2",
    FREE_PLANS_PER_MONTH: "1",
    FREE_PHOTOS_PER_MONTH: "1",
    PLUS_ANALYSES_PER_DAY: "4",
    PLUS_PLANS_PER_DAY: "2",
    PLUS_PHOTOS_PER_DAY: "1",
    FREE_CALLS_PER_IP_PER_DAY: "5",
    GLOBAL_FREE_CALLS_PER_DAY: "100",
    GLOBAL_PLUS_CALLS_PER_DAY: "100",
    ...over,
  };
}

export async function call(
  env: Env,
  path: string,
  body: unknown,
  { token, ip, cf }: { token?: string; ip?: string; cf?: object } = {},
) {
  const headers: Record<string, string> = { "content-type": "application/json" };
  if (token) headers.authorization = `Bearer ${token}`;
  if (ip) headers["cf-connecting-ip"] = ip;
  const request = new Request(`https://bob.test${path}`, {
    method: "POST",
    headers,
    body: typeof body === "string" ? body : JSON.stringify(body),
  });
  if (cf) Object.defineProperty(request, "cf", { value: cf });
  const response = await worker.fetch!(request as never, env, {} as never);
  return { status: response.status, json: (await response.json()) as any };
}

export const installId = (n: number) => `install-${String(n).padStart(16, "0")}`;

export async function freeSession(env: Env, n = 1) {
  const { json } = await call(env, "/v1/session", { install_id: installId(n) });
  return json.token as string;
}
