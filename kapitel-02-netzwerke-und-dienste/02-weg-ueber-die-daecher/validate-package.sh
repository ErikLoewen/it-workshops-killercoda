#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"
for path in setup.sh verify.sh validate-package.sh; do
  bash -n "$path"
  test -x "$path"
done
python3 - <<'PY'
import json
from pathlib import Path
p = Path(".")
data = json.loads((p/"index.json").read_text())
assert data["backend"]["imageid"] == "ubuntu"
d = data["details"]
assert len(d["steps"]) == 5
assert d["intro"]["foreground"] == "setup.sh"
assert d["steps"][-1]["verify"] == "verify.sh"
assert all("verify" not in s for s in d["steps"][:-1])
for entry in [d["intro"], *d["steps"], d["finish"]]:
    for k in ("text","foreground","background","verify"):
        if k in entry:
            assert (p/entry[k]).is_file(), entry[k]
    if "text" in entry:
        t = (p/entry["text"]).read_text()
        assert t.count("<details>") == t.count("</details>")
        assert t.count("```") % 2 == 0
for name in ("solution.md","trainer-guide.md","test-plan.md","README.md"):
    assert (p/name).is_file()
print("Paketstruktur, JSON, Referenzen, Markdown-Grundstruktur und Bash-Syntax: OK")
PY
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v
