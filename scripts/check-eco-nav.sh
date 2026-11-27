#!/usr/bin/env bash
# ตรวจว่าสำเนา nav กลางใน repo อื่นตรงกับต้นฉบับ (src/lib/ecoNav.ts)
# ใช้: scripts/check-eco-nav.sh          ตรวจ
#      scripts/check-eco-nav.sh --sync   คัดลอกต้นฉบับไปทับสำเนา
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/src/lib/ecoNav.ts"
status=0
for copy in "$ROOT/../piwd-os/src/shared/ecoNav.ts" "$ROOT/../bs4u-auth/src/ecoNav.ts"; do
  if [ "${1:-}" = "--sync" ]; then mkdir -p "$(dirname "$copy")"; cp "$SRC" "$copy"; fi
  if cmp -s "$SRC" "$copy"; then echo "OK    $copy"; else echo "DIFF  $copy"; status=1; fi
done
exit $status
