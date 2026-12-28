import { HttpError } from "./env";

export type Plan = "free" | "plus";

export interface Session {
  /** Who the quota is counted against. */
  sub: string;
  plan: Plan;
  /** Unix seconds. */
  exp: number;
}

const encoder = new TextEncoder();

export const base64url = (bytes: ArrayBuffer | Uint8Array): string => {
  const view = bytes instanceof Uint8Array ? bytes : new Uint8Array(bytes);
  let s = "";
  for (const b of view) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
};

const fromBase64url = (s: string): Uint8Array<ArrayBuffer> =>
  Uint8Array.from(atob(s.replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));

const hmacKey = (secret: string) =>
  crypto.subtle.importKey("raw", encoder.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, [
    "sign",
    "verify",
  ]);

export async function sha256Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", encoder.encode(text));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

/** Short-lived signed token, so AI calls don't have to ask Google every time. */
export async function signSession(session: Session, secret: string): Promise<string> {
  const payload = base64url(encoder.encode(JSON.stringify(session)));
  const signature = await crypto.subtle.sign("HMAC", await hmacKey(secret), encoder.encode(payload));
  return `${payload}.${base64url(signature)}`;
}

export async function readSession(
  request: Request,
  secret: string,
  now = Date.now(),
): Promise<Session> {
  const invalid = () => new HttpError(401, "invalid_session");
  const token = request.headers.get("authorization")?.match(/^Bearer (.+)$/)?.[1];
  const [payload, signature] = token?.split(".") ?? [];
  if (!payload || !signature) throw invalid();
  let session: Session;
  try {
    const valid = await crypto.subtle.verify(
      "HMAC",
      await hmacKey(secret),
      fromBase64url(signature),
      encoder.encode(payload),
    );
    if (!valid) throw invalid();
    session = JSON.parse(new TextDecoder().decode(fromBase64url(payload))) as Session;
  } catch {
    throw invalid();
  }
  if (session.exp * 1000 <= now) throw new HttpError(401, "session_expired");
  return session;
}
