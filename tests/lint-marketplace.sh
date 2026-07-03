#!/usr/bin/env bash
# Asserts marketplace.json is valid JSON and its name matches the documented install
# command (install is `<plugin>@<marketplace-name>`, so the name must be exactly 'pingteck').
set -euo pipefail
cd "$(dirname "$0")/.."

MKT=.claude-plugin/marketplace.json
[ -f "$MKT" ] || { echo "FAIL: missing $MKT"; exit 1; }
python3 -m json.tool "$MKT" >/dev/null 2>&1 || { echo "FAIL: $MKT is not valid JSON"; exit 1; }

python3 - "$MKT" <<'PY' || exit 1
import json, sys
m = json.load(open(sys.argv[1]))
assert m.get("name") == "pingteck", f"marketplace name must be 'pingteck' (install is touchstone@pingteck), got {m.get('name')!r}"
plugins = m.get("plugins", [])
assert len(plugins) == 1, f"expected exactly 1 plugin, got {len(plugins)}"
pl = plugins[0]
assert pl.get("name") == "touchstone", f"plugin entry name must be 'touchstone', got {pl.get('name')!r}"
src = pl.get("source")
# HTTPS url source (not github/SSH) so a public-repo clone is anonymous → zero-auth (F13).
assert src == {"source": "url", "url": "https://github.com/pingteck/touchstone.git"}, f"unexpected source: {src!r}"
PY

echo "OK: marketplace.json valid; name=pingteck; lists touchstone via HTTPS url source"
