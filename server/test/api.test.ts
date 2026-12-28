import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { Env } from "../src/env";
import { readSession, signSession } from "../src/session";
import {
  call,
  type FakeRequest,
  fakeServer,
  freeSession,
  installId,
  memoryDb,
  modelReply,
  testEnv,
} from "./helpers";

const settings = { goal_ml: 2400, cup_ml: 250, wake: "07:30", sleep: "00:30" };
const week = { data: { locale: "tr", settings } };
const okReply = {
  headline: "Öğleden sonra kopuyor",
  summary: "s",
  findings: [{ kind: "risk", title: "t", detail: "d" }],
  outlook: "o",
  actions: [] as unknown[],
};
const slot = (time: string, ml = 300) => ({ time, ml, note: "n" });

let ai: Awaited<ReturnType<typeof fakeServer>>;
let answer: (r: FakeRequest) => { status?: number; body: unknown };
let env: Env;

beforeEach(async () => {
  vi.spyOn(console, "error").mockImplementation(() => {});
  answer = () => ({ body: modelReply(okReply) });
  ai = await fakeServer((r) => answer(r));
  env = testEnv({ ANTHROPIC_BASE_URL: ai.url });
});
afterEach(() => {
  ai.close();
  vi.restoreAllMocks();
});

describe("sessions", () => {
  const left = { analysis: 2, plan: 1, measure: 1 };

  it("start free, with a few uses of everything", async () => {
    const { status, json } = await call(env, "/v1/session", { install_id: installId(1) });
    expect(status).toBe(200);
    expect(json).toMatchObject({ plan: "free", remaining: left });
  });

  it("only turn into Plus for testing where that is allowed", async () => {
    const ask = () => call(env, "/v1/session", { install_id: installId(1), test_plus: true });
    expect((await ask()).json.plan).toBe("free");
    env.ALLOW_TEST_PLUS = "1";
    expect((await ask()).json).toMatchObject({ plan: "plus", remaining: { analysis: 4 } });
  });

  it("are refused when missing, changed or expired", async () => {
    expect((await call(env, "/v1/analysis", week)).status).toBe(401);

    const token = await freeSession(env);
    const [, signature] = token.split(".");
    const forged = `${btoa(JSON.stringify({ sub: "x", plan: "plus", exp: 9e9 }))}.${signature}`;
    expect((await call(env, "/v1/analysis", week, { token: forged })).json.error).toBe(
      "invalid_session",
    );

    const old = await signSession({ sub: "x", plan: "plus", exp: 1 }, env.SESSION_SECRET);
    expect((await call(env, "/v1/analysis", week, { token: old })).json.error).toBe("session_expired");
    const other = await signSession({ sub: "x", plan: "plus", exp: 9e9 }, "another-secret");
    expect((await call(env, "/v1/analysis", week, { token: other })).json.error).toBe(
      "invalid_session",
    );
    expect(ai.seen).toHaveLength(0);
  });

  it("don't contain the install id", async () => {
    const token = await freeSession(env, 7);
    expect(atob(token.split(".")[0]!)).not.toContain(installId(7));
  });
});

describe("subscriptions", () => {
  const purchase = { product_id: "bob_plus_yearly", token: "purchase-token-1" };
  const inDays = (d: number) => new Date(Date.now() + d * 86_400_000).toISOString();

  async function sessionFor(play: { status?: number; body: unknown }) {
    const google = await fakeServer((r) =>
      r.path === "/token" ? { body: { access_token: "t", expires_in: 3600 } } : play,
    );
    env.GOOGLE_API_BASE = google.url;
    env.GOOGLE_TOKEN_URL = `${google.url}/token`;
    const result = await call(env, "/v1/session", { install_id: installId(1), purchase });
    google.close();
    return { ...result, google };
  }
  const active = (state: string, days: number, productId = "bob_plus_yearly") => ({
    body: {
      subscriptionState: `SUBSCRIPTION_STATE_${state}`,
      lineItems: [{ productId, expiryTime: inDays(days) }],
    },
  });

  it("turn into Plus once Google confirms them", async () => {
    const { json, google } = await sessionFor(active("ACTIVE", 20));
    expect(json).toMatchObject({ plan: "plus", remaining: { analysis: 4, plan: 2, measure: 1 } });
    expect(google.seen.at(-1)!.path).toBe(
      "/androidpublisher/v3/applications/com.example.water" +
        "/purchases/subscriptionsv2/tokens/purchase-token-1",
    );
    // Checked again within a day.
    expect(json.expires_at).toBeLessThanOrEqual(Date.now() / 1000 + 86_400);
  });

  it("last until the paid period ends after cancelling", async () => {
    const { json } = await sessionFor(active("CANCELED", 0.25));
    expect(json.plan).toBe("plus");
    expect(json.expires_at).toBeLessThanOrEqual(Date.now() / 1000 + 86_400 / 4 + 1);
  });

  it.each([
    ["expired", active("EXPIRED", -1)],
    ["on hold", active("ON_HOLD", 5)],
    ["pending", active("PENDING", 5)],
    ["for another product", active("ACTIVE", 20, "something_else")],
    ["unknown to Google", { status: 404, body: {} }],
    ["malformed", { status: 400, body: {} }],
  ])("stay free when %s", async (_, play) => {
    expect((await sessionFor(play)).json.plan).toBe("free");
  });

  it("report an outage instead of taking Plus away", async () => {
    expect((await sessionFor({ status: 500, body: {} })).status).toBe(502);
  });
});

describe("analysis", () => {
  it("sends the data apart from instructions that are the same for everyone", async () => {
    const token = await freeSession(env);
    const { json } = await call(env, "/v1/analysis", week, { token });
    expect(json).toEqual({ ...okReply, remaining: 1 });

    const sent = ai.seen[0]!.body;
    expect(sent.model).toBe("claude-opus-5-6");
    expect(sent.system).toHaveLength(2);
    expect(sent.system[1].cache_control).toEqual({ type: "ephemeral" });
    expect(JSON.stringify(sent.system)).not.toContain("07:30");
    expect(sent.messages[0].content[0].text).toContain('"wake":"07:30"');
    expect(sent.output_config.effort).toBe("medium");
    // No sampling or thinking settings: this model rejects them.
    for (const key of ["temperature", "top_p", "thinking"]) expect(sent).not.toHaveProperty(key);
  });

  it.each([
    ["keeps a new goal near the current one", { type: "set_goal", ml: 9000 }, { type: "set_goal", ml: 2900 }],
    ["drops a goal that changes nothing", { type: "set_goal", ml: 2400 }, null],
    ["limits the interval", { type: "set_interval", minutes: 1 }, { type: "set_interval", minutes: 30 }],
    ["limits the quiet time", { type: "set_quiet", minutes: 900 }, { type: "set_quiet", minutes: 180 }],
    ["passes on the offer of a plan", { type: "make_plan" }, { type: "make_plan" }],
  ])("%s", async (_, action, expected) => {
    answer = () => ({ body: modelReply({ ...okReply, actions: [action] }) });
    const { json } = await call(env, "/v1/analysis", week, { token: await freeSession(env) });
    expect(json.actions).toEqual(expected ? [expected] : []);
  });

  it("shows at most two different actions and four findings", async () => {
    answer = () => ({
      body: modelReply({
        ...okReply,
        findings: Array(7).fill(okReply.findings[0]),
        actions: [
          { type: "make_plan" },
          { type: "make_plan" },
          { type: "set_quiet", minutes: 60 },
          { type: "set_interval", minutes: 60 },
        ],
      }),
    });
    const { json } = await call(env, "/v1/analysis", week, { token: await freeSession(env) });
    expect(json.findings).toHaveLength(4);
    expect(json.actions.map((a: { type: string }) => a.type)).toEqual(["make_plan", "set_quiet"]);
  });

  it.each([
    ["empty", {}],
    ["with a huge log", { data: { x: "y".repeat(13_000) } }],
    ["not JSON", "{"],
  ])("refuses a request that is %s", async (_, body) => {
    const token = await freeSession(env);
    expect((await call(env, "/v1/analysis", body, { token })).status).toBe(400);
    expect(ai.seen).toHaveLength(0);
  });
});

describe("plan", () => {
  const wishes = "Pazartesi antrenman";
  const planned = async (slots: unknown[]) => {
    answer = () => ({ body: modelReply({ summary: "s", slots }) });
    return call(env, "/v1/plan", { ...week, wishes }, { token: await freeSession(env) });
  };

  it("puts the wishes next to the data", async () => {
    const { json } = await planned([slot("08:00"), slot("12:00"), slot("18:00")]);
    expect(json.slots).toHaveLength(3);
    expect(ai.seen[0]!.body.messages[0].content[0].text).toContain(`<wishes>\n"${wishes}"`);
  });

  it("is put in order, also past midnight, and stays within waking hours", async () => {
    const { json } = await planned([
      slot("00:10"),
      slot("12:00", 5000),
      slot("8:00", 20),
      slot("12:10"),
      slot("03:00"),
      slot("25:00"),
      slot("noon"),
    ]);
    expect(json.slots.map((s: { time: string; ml: number }) => [s.time, s.ml])).toEqual([
      ["08:00", 100],
      ["12:00", 500],
      ["00:10", 300],
    ]);
  });

  it("never adds up to more than four litres", async () => {
    const { json } = await planned(
      Array.from({ length: 12 }, (_, i) => slot(`${String(8 + i).padStart(2, "0")}:00`, 500)),
    );
    expect(json.slots).toHaveLength(8);
  });

  it("isn't charged when it is unusable", async () => {
    const bad = await planned([slot("03:00"), slot("04:00")]);
    expect(bad).toEqual({ status: 502, json: { error: "ai_bad_output" } });
    const { json } = await call(env, "/v1/session", { install_id: installId(1) });
    expect(json.remaining.plan).toBe(1);
  });
});

describe("measuring a glass", () => {
  const image = "A".repeat(400);
  const photo = { locale: "tr", media_type: "image/jpeg", image };

  it("reads a photo", async () => {
    const reply = { found: true, container: "Su bardağı", ml: 234, confidence: "high", note: "n" };
    answer = () => ({ body: modelReply(reply) });
    const { json } = await call(env, "/v1/measure", photo, { token: await freeSession(env) });
    expect(json).toEqual({ ...reply, ml: 230, remaining: 0 });
    expect(ai.seen[0]!.body.messages[0].content[0]).toEqual({
      type: "image",
      source: { type: "base64", media_type: "image/jpeg", data: image },
    });
  });

  it("refuses other file types", async () => {
    const token = await freeSession(env);
    const body = { ...photo, media_type: "image/svg+xml" };
    expect((await call(env, "/v1/measure", body, { token })).status).toBe(400);
  });
});

describe("when the model doesn't answer", () => {
  it.each([
    ["declines", () => ({ body: modelReply(okReply, "refusal") }), 422, "declined"],
    ["is cut short", () => ({ body: modelReply('{"headline": "Öğ', "max_tokens") }), 502, "ai_bad_output"],
    [
      "misses the schema",
      () => ({ body: modelReply("{}", "schema_enforcement_failed") }),
      502,
      "ai_bad_output",
    ],
    ["is not allowed", () => ({ status: 401, body: { error: { message: "secret detail" } } }), 502, "ai_unavailable"],
  ])("because it %s, the try isn't charged", async (_, next, status, error) => {
    const token = await freeSession(env);
    answer = next;
    const failed = await call(env, "/v1/analysis", week, { token });
    expect(failed.status).toBe(status);
    expect(failed.json).toEqual({ error });

    answer = () => ({ body: modelReply(okReply) });
    expect((await call(env, "/v1/analysis", week, { token })).json.remaining).toBe(1);
  });
});

describe("limits", () => {
  const usedUp = { status: 402, json: { error: "free_used_up" } };

  it("give free users each feature apart, and all of them again next month", async () => {
    vi.useFakeTimers({ toFake: ["Date"], now: new Date("2026-12-30T12:00:00Z") });
    const token = await freeSession(env);
    const analyse = (t = token) => call(env, "/v1/analysis", week, { token: t });
    expect((await analyse()).json.remaining).toBe(1);
    expect((await analyse()).json.remaining).toBe(0);
    expect(await analyse()).toEqual(usedUp);
    // A new token for the same install doesn't bring them back.
    expect(await analyse(await freeSession(env))).toEqual(usedUp);

    answer = () => ({
      body: modelReply({ summary: "s", slots: ["08:00", "12:00", "18:00"].map((t) => slot(t)) }),
    });
    expect((await call(env, "/v1/plan", { ...week, wishes: "" }, { token })).status).toBe(200);

    answer = () => ({ body: modelReply(okReply) });
    vi.setSystemTime(new Date("2027-01-01T00:10:00Z"));
    expect((await analyse()).json.remaining).toBe(1);
    vi.useRealTimers();
  });

  it("keep the analysis of a month for members", async () => {
    const month = { data: { ...week.data, period: "month" } };
    const free = await call(env, "/v1/analysis", month, { token: await freeSession(env) });
    expect(free).toEqual({ status: 402, json: { error: "plus_only" } });
    expect(ai.seen).toHaveLength(0);
    const plus = await signSession({ sub: "p:1", plan: "plus", exp: 9e9 }, env.SESSION_SECRET);
    expect((await call(env, "/v1/analysis", month, { token: plus })).status).toBe(200);
  });

  it("hold when many requests arrive at once", async () => {
    const token = await freeSession(env);
    const all = await Promise.all(
      Array.from({ length: 10 }, () => call(env, "/v1/analysis", week, { token })),
    );
    expect(all.filter((r) => r.status === 200)).toHaveLength(2);
  });

  it("stop one address from making up installs", async () => {
    let ok = 0;
    for (let n = 1; n <= 8; n++) {
      const token = await freeSession(env, n);
      if ((await call(env, "/v1/analysis", week, { token, ip: "203.0.113.7" })).status === 200) ok++;
    }
    expect(ok).toBe(5);
  });

  it("count each feature of a member per day", async () => {
    const token = await signSession(
      { sub: "p:1", plan: "plus", exp: Date.now() / 1000 + 100 },
      env.SESSION_SECRET,
    );
    answer = () => ({ body: modelReply({ summary: "s", slots: ["08:00", "12:00", "18:00"].map((t) => slot(t)) }) });
    const plan = () => call(env, "/v1/plan", { ...week, wishes: "" }, { token });
    expect((await plan()).json.remaining).toBe(1);
    expect((await plan()).json.remaining).toBe(0);
    expect(await plan()).toEqual({ status: 429, json: { error: "daily_limit" } });
    answer = () => ({ body: modelReply(okReply) });
    expect((await call(env, "/v1/analysis", week, { token })).json.remaining).toBe(3);
  });

  it("keep serving members after the free pool is empty", async () => {
    env.GLOBAL_FREE_CALLS_PER_DAY = "1";
    await call(env, "/v1/analysis", week, { token: await freeSession(env, 1) });
    const second = await freeSession(env, 2);
    expect((await call(env, "/v1/analysis", week, { token: second })).json.error).toBe("busy");
    const plus = await signSession(
      { sub: "p:1", plan: "plus", exp: Date.now() / 1000 + 100 },
      env.SESSION_SECRET,
    );
    expect((await call(env, "/v1/analysis", week, { token: plus })).status).toBe(200);
  });
});

it("stores a flagged text without saying who flagged it", async () => {
  const { d1, db } = memoryDb();
  env.DB = d1;
  const token = await freeSession(env, 9);
  expect((await call(env, "/v1/flag", { text: "Kötü yanıt" }, { token })).status).toBe(200);
  const rows = db.prepare("SELECT * FROM flagged_texts").all();
  expect(rows).toHaveLength(1);
  const { sub } = await readSession(
    new Request("https://x", { headers: { authorization: `Bearer ${token}` } }),
    env.SESSION_SECRET,
  );
  expect(JSON.stringify(rows)).not.toContain(sub);
});

it("answers 404 for anything else", async () => {
  expect((await call(env, "/v1/nope", {})).status).toBe(404);
});
