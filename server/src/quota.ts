import { type Env, HttpError } from "./env";
import type { Session } from "./session";

export const KINDS = ["analysis", "plan", "measure"] as const;
export type Kind = (typeof KINDS)[number];

/** Free users get a taste of each feature every month; Plus members daily limits. */
function allowance(env: Env, session: Session, kind: Kind, today: string) {
  const [limit, period] =
    session.plan === "free"
      ? [
          {
            analysis: env.FREE_ANALYSES_PER_MONTH,
            plan: env.FREE_PLANS_PER_MONTH,
            measure: env.FREE_PHOTOS_PER_MONTH,
          }[kind],
          today.slice(0, 7),
        ]
      : [
          {
            analysis: env.PLUS_ANALYSES_PER_DAY,
            plan: env.PLUS_PLANS_PER_DAY,
            measure: env.PLUS_PHOTOS_PER_DAY,
          }[kind],
          today,
        ];
  return { bucket: kind, period, limit: Number(limit) };
}

const day = (now: number) => new Date(now).toISOString().slice(0, 10);

/** Adds one use if it still fits. The check and the write are one statement. */
async function take(db: D1Database, subject: string, bucket: string, period: string, limit: number) {
  if (limit <= 0) return null;
  const row = await db
    .prepare(
      `INSERT INTO usage (subject, bucket, period, used) VALUES (?1, ?2, ?3, 1)
       ON CONFLICT (subject, bucket, period) DO UPDATE SET used = used + 1 WHERE used < ?4
       RETURNING used`,
    )
    .bind(subject, bucket, period, limit)
    .first<{ used: number }>();
  return row ? limit - row.used : null;
}

const giveBack = (db: D1Database, subject: string, bucket: string, period: string) =>
  db
    .prepare(
      `UPDATE usage SET used = MAX(0, used - 1) WHERE subject = ?1 AND bucket = ?2 AND period = ?3`,
    )
    .bind(subject, bucket, period)
    .run();

/**
 * Runs [work] against the caller's quota and a daily ceiling for the whole
 * service, which caps the bill whatever happens. A failed call is not charged.
 */
export async function metered<T>(
  env: Env,
  session: Session,
  kind: Kind,
  work: () => Promise<T>,
  { caller = "", now = Date.now() }: { caller?: string; now?: number } = {},
): Promise<{ result: T; remaining: number }> {
  const today = day(now);
  const free = session.plan === "free";
  // An install id is easy to make up, an address less so.
  if (free && caller) {
    const left = await take(env.DB, `a:${caller}`, "free", today, Number(env.FREE_CALLS_PER_IP_PER_DAY));
    if (left === null) throw new HttpError(402, "free_used_up");
  }
  const a = allowance(env, session, kind, today);
  const remaining = await take(env.DB, session.sub, a.bucket, a.period, a.limit);
  if (remaining === null) {
    throw free ? new HttpError(402, "free_used_up") : new HttpError(429, "daily_limit");
  }
  // Counted apart, so a rush of free users can't lock out paying members.
  const ceiling = Number(free ? env.GLOBAL_FREE_CALLS_PER_DAY : env.GLOBAL_PLUS_CALLS_PER_DAY);
  const global = await take(env.DB, "global", session.plan, today, ceiling);
  if (global === null) {
    await giveBack(env.DB, session.sub, a.bucket, a.period);
    throw new HttpError(503, "busy");
  }
  try {
    return { result: await work(), remaining };
  } catch (e) {
    await giveBack(env.DB, session.sub, a.bucket, a.period);
    throw e;
  }
}

/** Uses left of every feature right now, for showing in the app. */
export async function remainingFor(env: Env, session: Session, now = Date.now()) {
  const left = await Promise.all(
    KINDS.map(async (kind) => {
      const a = allowance(env, session, kind, day(now));
      const row = await env.DB.prepare(
        `SELECT used FROM usage WHERE subject = ?1 AND bucket = ?2 AND period = ?3`,
      )
        .bind(session.sub, a.bucket, a.period)
        .first<{ used: number }>();
      return [kind, Math.max(0, a.limit - (row?.used ?? 0))] as const;
    }),
  );
  return Object.fromEntries(left) as Record<Kind, number>;
}

/** At most twenty reported texts a day per user. */
export async function countFlag(env: Env, session: Session, now = Date.now()) {
  return (await take(env.DB, session.sub, "flag", day(now), 20)) !== null;
}
