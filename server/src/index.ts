import type { z } from "zod";
import * as ai from "./ai";
import { type Env, HttpError } from "./env";
import { verifySubscription } from "./play";
import { type Kind, countFlag, metered, remainingFor } from "./quota";
import {
  AnalysisRequest,
  FlagRequest,
  MeasureRequest,
  PlanRequest,
  SessionRequest,
} from "./schemas";
import { type Session, readSession, sha256Hex, signSession } from "./session";

const MAX_BODY_BYTES = 2_200_000;
const DAY = 24 * 60 * 60;

const json = (body: unknown, status = 200) =>
  Response.json(body, { status, headers: { "cache-control": "no-store" } });

async function readBody<S extends z.ZodType>(request: Request, schema: S): Promise<z.infer<S>> {
  if (Number(request.headers.get("content-length") ?? 0) > MAX_BODY_BYTES) {
    throw new HttpError(413, "too_large");
  }
  const text = await request.text();
  if (text.length > MAX_BODY_BYTES) throw new HttpError(413, "too_large");
  let body: unknown;
  try {
    body = JSON.parse(text);
  } catch {
    throw new HttpError(400, "invalid_json");
  }
  const parsed = schema.safeParse(body);
  if (!parsed.success) throw new HttpError(400, "invalid_request");
  return parsed.data;
}

/**
 * Trades an install id, and a purchase if there is one, for a session token.
 * The app calls this on start and whenever a token has expired, so a cancelled
 * subscription stops working within a day.
 */
async function createSession(request: Request, env: Env): Promise<Response> {
  const body = await readBody(request, SessionRequest);
  const now = Date.now();
  const nowSeconds = Math.floor(now / 1000);

  let session: Session = {
    sub: `i:${await sha256Hex(body.install_id)}`,
    plan: "free",
    exp: nowSeconds + 7 * DAY,
  };
  if (body.purchase) {
    const expiry = await verifySubscription(env, body.purchase.token, now);
    if (expiry !== null) {
      session = {
        // Counting per purchase means sharing a token also shares its limits.
        sub: `p:${await sha256Hex(body.purchase.token)}`,
        plan: "plus",
        exp: Math.min(nowSeconds + DAY, Math.floor(expiry / 1000)),
      };
    }
  }
  if (session.plan === "free" && body.test_plus && env.ALLOW_TEST_PLUS === "1") {
    session = { ...session, sub: `t:${session.sub}`, plan: "plus" };
  }
  return json({
    token: await signSession(session, env.SESSION_SECRET),
    plan: session.plan,
    expires_at: session.exp,
    remaining: await remainingFor(env, session, now),
  });
}

async function handleAi(request: Request, env: Env, kind: Kind): Promise<Response> {
  const session = await readSession(request, env.SESSION_SECRET);
  let work: () => Promise<object>;
  switch (kind) {
    case "analysis": {
      const body = await readBody(request, AnalysisRequest);
      if (session.plan === "free" && body.data["period"] === "month") {
        throw new HttpError(402, "plus_only");
      }
      work = () => ai.analyse(env, body);
      break;
    }
    case "plan": {
      const body = await readBody(request, PlanRequest);
      work = () => ai.plan(env, body);
      break;
    }
    case "measure": {
      const body = await readBody(request, MeasureRequest);
      work = () => ai.measure(env, body);
      break;
    }
  }
  const address = request.headers.get("cf-connecting-ip");
  const { result, remaining } = await metered(env, session, kind, work, {
    // Hashed with a secret and only kept as a counter.
    caller: address ? await sha256Hex(`${env.SESSION_SECRET}:${address}`) : undefined,
  });
  return json({ ...result, remaining });
}

/** Keeps a text the user reported, so it can be reviewed. */
async function flagText(request: Request, env: Env): Promise<Response> {
  const session = await readSession(request, env.SESSION_SECRET);
  const { text } = await readBody(request, FlagRequest);
  if (!(await countFlag(env, session))) throw new HttpError(429, "daily_limit");
  await env.DB.prepare(`INSERT INTO flagged_texts (created_at, content) VALUES (?1, ?2)`)
    .bind(new Date().toISOString(), text)
    .run();
  return json({ ok: true });
}

async function route(request: Request, env: Env): Promise<Response> {
  const { pathname } = new URL(request.url);
  switch (`${request.method} ${pathname}`) {
    case "GET /healthz":
      return json({ ok: true });
    case "POST /v1/session":
      return createSession(request, env);
    case "POST /v1/analysis":
      return handleAi(request, env, "analysis");
    case "POST /v1/plan":
      return handleAi(request, env, "plan");
    case "POST /v1/measure":
      return handleAi(request, env, "measure");
    case "POST /v1/flag":
      return flagText(request, env);
    default:
      throw new HttpError(404, "not_found");
  }
}

export default {
  async fetch(request, env): Promise<Response> {
    try {
      return await route(request, env);
    } catch (e) {
      if (e instanceof HttpError) return json({ error: e.code }, e.status);
      // Log the kind of failure only; bodies hold what the user wrote.
      console.error("unhandled", e instanceof Error ? e.name : typeof e);
      return json({ error: "internal" }, 500);
    }
  },
} satisfies ExportedHandler<Env>;
