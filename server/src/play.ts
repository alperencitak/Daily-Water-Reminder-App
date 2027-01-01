import { type Env, HttpError } from "./env";
import { base64url } from "./session";

interface ServiceAccount {
  client_email: string;
  private_key: string;
}

/** The fields we use of purchases.subscriptionsv2. */
interface SubscriptionPurchaseV2 {
  subscriptionState?: string;
  lineItems?: { productId?: string; expiryTime?: string }[];
}

const encoder = new TextEncoder();

/** Entitled while paid for: also in the grace period, and after cancelling until it runs out. */
const ENTITLED = new Set([
  "SUBSCRIPTION_STATE_ACTIVE",
  "SUBSCRIPTION_STATE_IN_GRACE_PERIOD",
  "SUBSCRIPTION_STATE_CANCELED",
]);

let cachedToken: { value: string; expires: number; account: string } | undefined;

async function accessToken(env: Env, now: number): Promise<string> {
  if (!env.GOOGLE_SERVICE_ACCOUNT) throw new HttpError(503, "billing_not_configured");
  const account = JSON.parse(env.GOOGLE_SERVICE_ACCOUNT) as ServiceAccount;
  if (cachedToken?.account === account.client_email && cachedToken.expires > now + 60_000) {
    return cachedToken.value;
  }

  const tokenUrl = env.GOOGLE_TOKEN_URL ?? "https://oauth2.googleapis.com/token";
  const iat = Math.floor(now / 1000);
  const part = (v: object) => base64url(encoder.encode(JSON.stringify(v)));
  const unsigned = `${part({ alg: "RS256", typ: "JWT" })}.${part({
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/androidpublisher",
    aud: "https://oauth2.googleapis.com/token",
    iat,
    exp: iat + 3600,
  })}`;
  const der = Uint8Array.from(
    atob(account.private_key.replace(/-----[^-]+-----|\s/g, "")),
    (c) => c.charCodeAt(0),
  );
  const key = await crypto.subtle.importKey(
    "pkcs8",
    der,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, encoder.encode(unsigned));

  const response = await fetch(tokenUrl, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${unsigned}.${base64url(signature)}`,
    }),
  });
  if (!response.ok) {
    console.error("google token", response.status);
    throw new HttpError(502, "store_unavailable");
  }
  const body = (await response.json()) as { access_token: string; expires_in: number };
  cachedToken = {
    value: body.access_token,
    expires: now + body.expires_in * 1000,
    account: account.client_email,
  };
  return cachedToken.value;
}

/** Asks Google Play whether the purchase is valid. Returns its expiry (ms), or null. */
export async function verifySubscription(
  env: Env,
  purchaseToken: string,
  now = Date.now(),
): Promise<number | null> {
  const base = env.GOOGLE_API_BASE ?? "https://androidpublisher.googleapis.com";
  const response = await fetch(
    `${base}/androidpublisher/v3/applications/${encodeURIComponent(env.PACKAGE_NAME)}` +
      `/purchases/subscriptionsv2/tokens/${encodeURIComponent(purchaseToken)}`,
    { headers: { authorization: `Bearer ${await accessToken(env, now)}` } },
  );
  // Unknown, malformed or long-expired tokens.
  if (response.status === 400 || response.status === 404 || response.status === 410) return null;
  if (!response.ok) {
    console.error("play api", response.status);
    throw new HttpError(502, "store_unavailable");
  }
  const purchase = (await response.json()) as SubscriptionPurchaseV2;
  if (!ENTITLED.has(purchase.subscriptionState ?? "")) return null;

  const products = new Set(env.PLUS_PRODUCTS.split(","));
  const expiry = Math.max(
    0,
    ...(purchase.lineItems ?? [])
      .filter((i) => products.has(i.productId ?? ""))
      .map((i) => Date.parse(i.expiryTime ?? "") || 0),
  );
  return expiry > now ? expiry : null;
}
