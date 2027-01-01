# bob-api

The small backend behind the AI features and the Plus subscription. It runs as a
Cloudflare Worker with a D1 database.

The app never holds the Anthropic API key. It trades a random install id (and, for
members, the Google Play purchase token) for a short session token, and calls the
endpoints below with it.

| Endpoint | What it does |
| --- | --- |
| `POST /v1/session` | Checks the purchase with Google Play and returns a session token |
| `POST /v1/analysis` | Analysis of a week or month, with changes the app can apply |
| `POST /v1/plan` | A drinking plan for the day, from the log and the user's wishes |
| `POST /v1/measure` | Estimates from a photo how much a glass or bottle holds |
| `POST /v1/flag` | Stores a text a user reported, without saying who reported it |
| `GET /healthz` | Uptime check |

Logs, wishes and photos are passed on to Anthropic and not stored here. The database holds
usage counters under hashed ids, and the texts users chose to report.

The model's answers are proposals. `src/schemas.ts` keeps every number within safe limits
(a goal of 1.2 to 4 litres, at most half a litre away from the current one) before the app
sees it, and the user confirms each change.

## Run it locally, free of charge

```bash
npm install
cp .dev.vars.example .dev.vars
npm run db:local
npm run local       # the Worker on 127.0.0.1:8787, with made-up AI answers
```

Then point a debug build of the app at it. `10.0.2.2` is the computer as seen from the
Android emulator:

```bash
flutter run -t tool/demo.dart --dart-define=BOB_API_URL=http://10.0.2.2:8787
```

`tool/demo.dart` fills the app on that device with five weeks of sample history, because an
analysis needs at least three full days. Leave out `-t tool/demo.dart` to keep your own data.

`npm test` and `npm run typecheck` need no keys and no network.

## Deploy

1. Create the database and put the printed id in `wrangler.jsonc` as `database_id`:
   ```bash
   npx wrangler login
   npx wrangler d1 create bob
   npm run db:remote
   ```
2. Set the secrets. Wrangler asks for each value, so none ends up in a file:
   ```bash
   npx wrangler secret put ANTHROPIC_API_KEY
   npx wrangler secret put SESSION_SECRET          # e.g. the output of: openssl rand -hex 32
   npx wrangler secret put GOOGLE_SERVICE_ACCOUNT  # the whole JSON key, see below
   ```
3. Deploy, then build the app with the address it prints:
   ```bash
   npm run deploy
   flutter build appbundle --release --dart-define=BOB_API_URL=https://bob-api.<account>.workers.dev
   ```

A build without `BOB_API_URL` still works: the analysis and the plan are worked out on the
phone from fixed rules and labelled that way, and measuring by photo is hidden.

### Google Play

1. In Play Console create the subscription `bob_plus_monthly` with one auto-renewing base
   plan, billed monthly. Add an offer to it for new customers with a free trial of 3 days,
   and activate both. The app has no price or trial of its own: it shows what Play returns,
   and nothing can be bought until the plan is active. With another id, change
   `plusProductId` in `lib/state/premium_state.dart` and `PLUS_PRODUCTS` in `wrangler.jsonc`.
2. In Google Cloud enable the *Google Play Android Developer API* and create a service
   account with a JSON key.
3. In Play Console, under *Users and permissions*, invite that account and let it view
   financial data and manage orders and subscriptions.
4. Add your own account under *License testing* to buy without being charged.

Without `GOOGLE_SERVICE_ACCOUNT` the server can't verify purchases, so it treats everyone
as a free user.

## Settings

All in `wrangler.jsonc` under `vars`.

| Name | Default | Meaning |
| --- | --- | --- |
| `MODEL` | `claude-opus-5-6` | `claude-sonnet-5-6` and `claude-haiku-5-5` take the same request and cost less. Older models can reject the `effort` or `fallbacks` settings in `src/ai.ts` |
| `FREE_ANALYSES_PER_MONTH` | 1 | Weekly analyses a free user gets each calendar month. The analysis of a month is for members |
| `FREE_PLANS_PER_MONTH` | 1 | Personal plans, the same way |
| `FREE_PHOTOS_PER_MONTH` | 1 | Photos to measure, the same way |
| `PLUS_ANALYSES_PER_DAY` | 6 | Per member |
| `PLUS_PLANS_PER_DAY` | 6 | Per member |
| `PLUS_PHOTOS_PER_DAY` | 10 | Per member |
| `FREE_CALLS_PER_IP_PER_DAY` | 20 | Free calls from one address, against reinstalling for more |
| `GLOBAL_FREE_CALLS_PER_DAY` | 200 | All free users together |
| `GLOBAL_PLUS_CALLS_PER_DAY` | 1000 | All members together |

The two global limits cap the daily bill. Raise them as the number of users grows, and set
a spend limit in the Claude Console as well. Before switching to a cheaper model, try real
Turkish and English logs and a few photos of glasses on it.

`claude-opus-5-6` requires 30-day data retention at Anthropic, so it can't be used by an
organisation with zero data retention.
