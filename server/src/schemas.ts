import { z } from "zod";

// ---------------------------------------------------------------------------
// What the app sends. Sizes are capped so a tampered client can't run up a bill.

export const SessionRequest = z.object({
  install_id: z.string().regex(/^[A-Za-z0-9-]{16,64}$/),
  purchase: z
    .object({
      product_id: z.string().max(100),
      token: z.string().min(10).max(4000),
    })
    .nullish(),
  test_plus: z.boolean().optional(),
});

/** The summary is free-form JSON for the model; only its size is limited. */
const Digest = z
  .record(z.string(), z.unknown())
  .refine((v) => JSON.stringify(v).length <= 12_000, "data too large");

export const AnalysisRequest = z.object({ data: Digest });

export const PlanRequest = z.object({
  data: Digest,
  wishes: z.string().trim().max(500),
});

export const MeasureRequest = z.object({
  locale: z.string().max(10),
  media_type: z.enum(["image/jpeg", "image/png", "image/webp"]),
  /** Base64, about 1.5 MB of image at most. The app downsizes before sending. */
  image: z.string().min(100).max(2_000_000).regex(/^[A-Za-z0-9+/]+=*$/),
});

export const FlagRequest = z.object({ text: z.string().trim().min(1).max(4000) });

// ---------------------------------------------------------------------------
// What the model returns. Must match lib/ai/analysis.dart.

const Action = z.discriminatedUnion("type", [
  z.object({ type: z.literal("set_goal"), ml: z.number().int() }),
  z.object({ type: z.literal("set_interval"), minutes: z.number().int() }),
  z.object({ type: z.literal("set_quiet"), minutes: z.number().int() }),
  z.object({ type: z.literal("make_plan") }),
]);

export const AnalysisReply = z.object({
  headline: z.string(),
  summary: z.string(),
  findings: z.array(
    z.object({
      kind: z.enum(["strength", "pattern", "risk"]),
      title: z.string(),
      detail: z.string(),
    }),
  ),
  outlook: z.string(),
  actions: z.array(Action),
});
export type AnalysisReply = z.infer<typeof AnalysisReply>;

export const PlanReply = z.object({
  summary: z.string(),
  slots: z.array(z.object({ time: z.string(), ml: z.number().int(), note: z.string() })),
});
export type PlanReply = z.infer<typeof PlanReply>;

export const MeasureReply = z.object({
  found: z.boolean(),
  container: z.string(),
  ml: z.number().int(),
  confidence: z.enum(["low", "medium", "high"]),
  note: z.string(),
});
export type MeasureReply = z.infer<typeof MeasureReply>;

// ---------------------------------------------------------------------------
// The model's numbers are proposals: keep them within what is safe to follow.

const clamp = (v: number, lo: number, hi: number) => Math.min(hi, Math.max(lo, Math.round(v)));
const tens = (v: number) => Math.round(v / 10) * 10;

type Data = z.infer<typeof Digest>;

function setting(data: Data, key: string): unknown {
  const settings = data["settings"];
  return typeof settings === "object" && settings !== null
    ? (settings as Record<string, unknown>)[key]
    : undefined;
}

/** "09:05" → 545. Null for anything that isn't a time. */
function minutes(time: unknown): number | null {
  const m = typeof time === "string" ? /^(\d{1,2}):(\d{2})$/.exec(time) : null;
  if (!m) return null;
  const [h, min] = [Number(m[1]), Number(m[2])];
  return h < 24 && min < 60 ? h * 60 + min : null;
}

export function sanitizeAnalysis(r: AnalysisReply, data: Data): AnalysisReply {
  const goal = setting(data, "goal_ml");
  const seen = new Set<string>();
  return {
    ...r,
    findings: r.findings.slice(0, 4),
    actions: r.actions
      .flatMap((a): AnalysisReply["actions"] => {
        if (seen.has(a.type)) return [];
        seen.add(a.type);
        switch (a.type) {
          case "set_goal": {
            const near =
              typeof goal === "number" ? clamp(a.ml, goal - 500, goal + 500) : a.ml;
            const ml = tens(clamp(near, 1200, 4000));
            return ml === goal ? [] : [{ ...a, ml }];
          }
          case "set_interval":
            return [{ ...a, minutes: clamp(a.minutes, 30, 240) }];
          case "set_quiet":
            return [{ ...a, minutes: clamp(a.minutes, 30, 180) }];
          case "make_plan":
            return [a];
        }
      })
      .slice(0, 2),
  };
}

/** Null when too little of the plan is usable. */
export function sanitizePlan(r: PlanReply, data: Data): PlanReply | null {
  const wake = minutes(setting(data, "wake")) ?? 0;
  const sleep = minutes(setting(data, "sleep"));
  // Minutes since waking, so that a day may end after midnight.
  const awake = sleep === null ? 1440 : (sleep - wake + 1440) % 1440 || 1440;
  let last = -Infinity;
  let total = 0;
  const slots = r.slots
    .flatMap((s) => {
      const at = minutes(s.time);
      if (at === null || s.ml <= 0) return [];
      return [{ since: (at - wake + 1440) % 1440, at, slot: s }];
    })
    .filter((s) => s.since < awake)
    .sort((a, b) => a.since - b.since)
    .flatMap(({ since, at, slot }) => {
      const ml = tens(clamp(slot.ml, 100, 500));
      if (since - last < 30 || total + ml > 4000) return [];
      last = since;
      total += ml;
      const time = `${String(Math.floor(at / 60)).padStart(2, "0")}:${String(at % 60).padStart(2, "0")}`;
      return [{ ...slot, time, ml }];
    })
    .slice(0, 14);
  return slots.length < 3 ? null : { ...r, slots };
}

export function sanitizeMeasure(r: MeasureReply): MeasureReply {
  if (!r.found || r.ml <= 0) return { ...r, found: false, ml: 0 };
  return { ...r, ml: tens(clamp(r.ml, 50, 1500)) };
}
