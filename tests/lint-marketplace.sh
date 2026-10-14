#!/usr/bin/env bash
# Asserts marketplace.json is valid JSON and its name matches the documented install
# command (install is `<plugin>@<marketplace-name>`, so the name must be exactly 'pingteck').
set -euo pipefail
cd "$(dirname "$0")/.."

MKT=.claude-plugin/marketplace.json
[ -f "$MKT" ] || { echo "FAIL: missing $MKT"; exit 1; }
python3 -m json.tool "$MKT" >/dev/null 2>&1 || { echo "FAIL: $MKT is not valid JSON"; exit 1; }

python3 - "$MKT" README.md <<'PY' || exit 1
import json, sys
m = json.load(open(sys.argv[1])); readme = open(sys.argv[2]).read()
assert m.get("name") == "pingteck", f"marketplace name must be 'pingteck' (install is <plugin>@pingteck), got {m.get('name')!r}"
EXPECTED = {"touchstone", "wayfinding"}          # every listed plugin; add a name here when listing one
plugins = m.get("plugins", [])
names = [p.get("name") for p in plugins]
assert len(names) == len(set(names)), f"duplicate plugin entries: {names}"
assert set(names) == EXPECTED, f"plugin set must be exactly {sorted(EXPECTED)}, got {sorted(names)}"
for pl in plugins:
    n = pl["name"]
    # HTTPS url source (not github/SSH) so a public-repo clone is anonymous -> zero-auth (F13).
    want = {"source": "url", "url": f"https://github.com/pingteck/{n}.git"}
    assert pl.get("source") == want, f"{n}: unexpected source {pl.get('source')!r}, want {want!r}"
    assert (pl.get("description") or "").strip(), f"{n}: missing description"
    assert f"[`{n}`](https://github.com/pingteck/{n})" in readme, f"{n}: not in README's Plugins table"
PY

echo "OK: marketplace.json valid; name=pingteck; every listed plugin has an HTTPS url source, a description, and a README row"
