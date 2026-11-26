#!/usr/bin/env bash
# Driver for www.bs4u-tech.com (Astro SSR on Cloudflare Pages/Workers).
# Builds, launches `wrangler pages dev` with local D1/R2 simulation,
# smoke-tests pages + API + the admin-auth story-approval loop, then
# stops the server. Run from the repo root.
#
# Usage: .claude/skills/run-bs4u-tech-www/smoke.sh
set -euo pipefail

PORT="${PORT:-8788}"
BASE="http://localhost:${PORT}"
LOG=/tmp/bs4u-www-wrangler.log

pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1"; exit 1; }

expect_code() {
  local desc="$1" url="$2" want="$3" extra="${4:-}"
  local got
  got=$(eval curl -s -o /dev/null -w "'%{http_code}'" "$extra" "'$url'")
  [ "$got" = "$want" ] && pass "$desc ($got)" || fail "$desc — expected $want, got $got"
}

if [ ! -f .dev.vars ]; then
  cat > .dev.vars <<'EOF'
ADMIN_TOKEN=test-admin-token
SPOKE_SHARED_TOKEN=test-spoke-token
EOF
  echo "wrote .dev.vars with test tokens (gitignored)"
fi
ADMIN_TOKEN=$(grep '^ADMIN_TOKEN=' .dev.vars | cut -d= -f2)
SPOKE_TOKEN=$(grep '^SPOKE_SHARED_TOKEN=' .dev.vars | cut -d= -f2)

echo "--- build ---"
npm run build

echo "--- apply local D1 migrations (idempotent — errors on already-applied are expected/ignored) ---"
for f in migrations/*.sql; do
  npx wrangler d1 execute bs4u-tech-cms --local --file="$f" >/dev/null 2>&1 || true
done

echo "--- launch wrangler pages dev on :$PORT ---"
npx wrangler pages dev dist --port "$PORT" > "$LOG" 2>&1 &
WRANGLER_PID=$!
trap 'lsof -ti:'"$PORT"' -sTCP:LISTEN | xargs -r kill 2>/dev/null; true' EXIT

for i in $(seq 1 30); do
  grep -q "Ready on http" "$LOG" 2>/dev/null && break
  sleep 1
done
grep -q "Ready on http" "$LOG" || { cat "$LOG"; fail "server never became ready"; }

echo "--- pages ---"
expect_code "home"                    "$BASE/"                        200
expect_code "foundations index"       "$BASE/foundations"             200
expect_code "foundations subject"     "$BASE/foundations/computer-vision" 200
expect_code "foundations article"     "$BASE/foundations/computer-vision/01-intro" 200
expect_code "tools index"             "$BASE/tools"                   200
expect_code "blog index"              "$BASE/blog"                    200
expect_code "tutorials index"         "$BASE/tutorials"               200
expect_code "stories index"           "$BASE/stories"                 200
expect_code "legacy /learn redirects" "$BASE/learn" 200 "-L"

echo "--- public API ---"
expect_code "GET /api/subjects" "$BASE/api/subjects" 200
expect_code "GET /api/blog"     "$BASE/api/blog"      200

echo "--- admin auth gate ---"
expect_code "admin API rejects no token"   "$BASE/api/admin/subjects" 401
expect_code "admin API accepts token"      "$BASE/api/admin/subjects" 200 "-H 'Authorization: Bearer $ADMIN_TOKEN'"

echo "--- Spoke -> Hub story submit + admin approve/reject loop ---"
expect_code "submit rejects no token" "$BASE/api/stories/submit" 401 \
  "-X POST -H 'Content-Type: application/json' -d '{\"project_slug\":\"terra\",\"title\":\"x\",\"summary\":\"y\",\"source_url\":\"https://terra.bs4u-tech.com/x\"}'"

SUBMIT_RES=$(curl -s -X POST "$BASE/api/stories/submit" \
  -H "Authorization: Bearer $SPOKE_TOKEN" -H "Content-Type: application/json" \
  -d '{"project_slug":"terra","title":"Smoke test story","summary":"driver smoke test","source_url":"https://terra.bs4u-tech.com/build-log/smoke"}')
STORY_ID=$(echo "$SUBMIT_RES" | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])")
[ -n "$STORY_ID" ] && pass "submit created story id=$STORY_ID" || fail "submit response missing id: $SUBMIT_RES"

curl -s http://localhost:$PORT/stories | grep -q "Smoke test story" && fail "pending story should NOT be public yet" || pass "pending story correctly hidden from /stories"

curl -s -X POST "$BASE/api/admin/stories" \
  -H "Authorization: Bearer $ADMIN_TOKEN" -H "Content-Type: application/json" \
  -d "{\"id\":$STORY_ID,\"action\":\"approve\"}" | grep -q '"ok":true' && pass "admin approve" || fail "admin approve failed"

curl -s "$BASE/stories" | grep -q "Smoke test story" && pass "approved story now public" || fail "approved story missing from /stories"

curl -s -X POST "$BASE/api/admin/stories" \
  -H "Authorization: Bearer $ADMIN_TOKEN" -H "Content-Type: application/json" \
  -d "{\"id\":$STORY_ID,\"action\":\"reject\"}" | grep -q '"ok":true' && pass "admin reject" || fail "admin reject failed"

echo "--- cleanup test story ---"
npx wrangler d1 execute bs4u-tech-cms --local --command="DELETE FROM stories WHERE title='Smoke test story';" >/dev/null 2>&1 || true

echo "ALL PASS"
