---
name: run-bs4u-tech-www
description: Build, run, and drive www.bs4u-tech.com (Astro SSR Hub on Cloudflare Pages/Workers with D1 + R2). Use when asked to start the site, run it locally with real D1/R2 bindings, smoke-test the public pages and API, exercise the admin-auth and Spoke-story-submission endpoints, or verify a content/API change actually works end-to-end.
---

This is an Astro SSR app (`@astrojs/cloudflare` adapter) deployed as a single
Cloudflare Pages Worker, backed by D1 (`bs4u-tech-cms`) and R2 (`pwd-bucket`).
`astro dev` has **no D1/R2 bindings** — anything hitting the DB 404s/500s
under it. The only way to run this app with working data is `wrangler pages
dev` against a built `dist/`, with local D1 state that has migrations
applied. Drive it with `curl` (no browser needed — it's server-rendered HTML
+ JSON API, no client JS interactivity worth scripting). All paths below are
relative to the repo root.

## Prerequisites

Node 20+ (repo pins this via `.node-version`; this container had Node 25 and
it worked fine). No OS packages needed — `npm install` pulls a local
`wrangler` that runs Miniflare for D1/R2 simulation.

```bash
npm install
```

## Run (agent path) — the smoke driver

```bash
.claude/skills/run-bs4u-tech-www/smoke.sh
```

This does everything: builds, applies local D1 migrations (idempotent —
already-applied errors are swallowed), launches `wrangler pages dev` on
`:8788` in the background, waits for the "Ready on http" log line, runs curl
checks against every page/API route including the admin-auth gate and the
full Spoke→Hub story submit→approve/reject loop, cleans up test data, and
kills the server on exit (`trap ... EXIT`, keyed off the listening port —
safe to rely on even if the script is interrupted). Prints `PASS`/`FAIL` per
check and exits non-zero on the first failure. Ends with `ALL PASS`.

Override the port with `PORT=8789 .claude/skills/run-bs4u-tech-www/smoke.sh`.
Wrangler's log is written to `/tmp/bs4u-www-wrangler.log`.

If `.dev.vars` doesn't exist, the script creates one with test tokens
(`ADMIN_TOKEN=test-admin-token`, `SPOKE_SHARED_TOKEN=test-spoke-token`) —
`.dev.vars` is gitignored, matching the pattern the repo's own README uses.

### Driving it manually after the server is up

Start it yourself instead of the full script when you want to poke around
interactively:

```bash
npm run build
npx wrangler pages dev dist --port 8788 &   # background; "Ready on http://localhost:8788" in the log means it's up
```

Public pages (all plain SSR HTML, no JS needed to see content):
`/`, `/foundations`, `/foundations/computer-vision`,
`/foundations/computer-vision/01-intro`, `/tools`, `/blog`, `/tutorials`,
`/stories`. Legacy `/learn` 301-redirects to `/foundations/computer-vision`
(verify with `curl -L`).

Public JSON API: `GET /api/subjects`, `GET /api/blog`, `GET
/api/foundations/:subject[/:slug]`, `GET /api/tools/:subject`, `GET
/api/stories`.

Admin API (Bearer `ADMIN_TOKEN` from `.dev.vars`), e.g.:

```bash
curl -H "Authorization: Bearer test-admin-token" http://localhost:8788/api/admin/subjects
```

Spoke→Hub story submission (Bearer `SPOKE_SHARED_TOKEN`) — lands as
`status: "pending"`, invisible on `/stories` until an admin approves it:

```bash
curl -X POST http://localhost:8788/api/stories/submit \
  -H "Authorization: Bearer test-spoke-token" -H "Content-Type: application/json" \
  -d '{"project_slug":"terra","title":"t","summary":"s","source_url":"https://terra.bs4u-tech.com/x"}'
# → {"id":<N>,"status":"pending"}
```

Approve/reject (note: `POST` with `{id, action}` in the body — **not**
`PATCH`/`DELETE`, there's no route for those methods):

```bash
curl -X POST http://localhost:8788/api/admin/stories \
  -H "Authorization: Bearer test-admin-token" -H "Content-Type: application/json" \
  -d '{"id":<N>,"action":"approve"}'   # or "action":"reject"
```

Stop the server by killing the port's listener (the `&` PID is wrangler's
wrapper, which doesn't forward signals to the Miniflare process it spawns):

```bash
lsof -ti:8788 -sTCP:LISTEN | xargs -r kill
```

## Run (human path)

```bash
npm run dev       # astro dev — fast iteration on markup/CSS, but every DB-backed
                   # route 404s/500s here; only useful for layout/static work
npm run build && npx wrangler pages dev dist   # real bindings, foreground
```

## Test / Deploy

No unit test suite in this repo — `smoke.sh` above is the verification path.
Deploy is `npm run deploy` (builds then `wrangler pages deploy dist
--project-name=bs4u-tech`) — not exercised by this skill; it pushes to
production and needs the real `ADMIN_TOKEN`/`SPOKE_SHARED_TOKEN` secrets set
via `wrangler pages secret put`.

## Gotchas

- **`astro dev` is a dead end for anything but static markup.** No D1/R2
  binding exists under it. Always use `wrangler pages dev dist` (after
  `npm run build`) to touch any route that reads content.
- **Local D1 state persists across sessions** in `.wrangler/state/v3/d1` —
  re-running the migration files against it throws `table already exists` /
  `UNIQUE constraint failed`. That's expected on a second run; `smoke.sh`
  swallows these errors. If `.wrangler/` genuinely doesn't have the schema
  yet (fresh clone), the same loop applies each `migrations/*.sql` in order
  and succeeds cleanly.
- **Admin story moderation is `POST` with an `action` field, not REST
  verbs.** `PATCH`/`DELETE` on `/api/admin/stories` both 404 — the route
  file only exports `GET`/`POST`. Body is `{id, action: "approve"|"reject"}`.
- **`/admin/*` HTML pages return 200 even without a token** — the
  password gate for the *page* is client-side JS (per the repo's recent
  "hide admin forms until logged in" commits); the actual protection is
  server-side on the `/api/admin/*` endpoints, which correctly 401 without
  `Authorization: Bearer <ADMIN_TOKEN>`. Don't mistake a 200 on the admin
  page for "unauthenticated access to admin data" — check the API calls
  instead.
- **Foundation article slugs don't match blog slugs.** They look similar
  (`01-intro` for foundations vs `01-intro-cv-colab` for blog) — hitting
  `/foundations/computer-vision/01-intro-cv-colab` 404s. Get the real slug
  from `GET /api/foundations/computer-vision` first.
