#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"
for path in setup.sh verify.sh validate-package.sh; do
  bash -n "$path"
  test -x "$path"
done
python3 - <<'PY'
import json,re,pathlib
p=pathlib.Path(".")
d=json.loads((p/"index.json").read_text())
assert d["backend"]["imageid"]=="ubuntu"
details=d["details"]
assert len(details["steps"])==5
assert details["intro"]["background"]=="setup.sh"
assert details["intro"]["foreground"]=="foreground.sh"
assert details["steps"][-1]["verify"]=="verify.sh"
assert all("verify" not in s for s in details["steps"][:-1])
images=[]
for entry in [details["intro"],*details["steps"],details["finish"]]:
    for k in ("text","foreground","background","verify"):
        if k in entry: assert (p/entry[k]).is_file(),entry[k]
    if "text" in entry:
        t=(p/entry["text"]).read_text()
        assert t.count("<details>")==t.count("</details>")
        assert t.count("```")%2==0
        for alt,src in re.findall(r"!\[([^\]]*)\]\(([^)]+)\)",t):
            assert alt.strip(), src
            assert src.startswith("./assets/") and src.endswith(".webp"), src
            f=p/src
            assert f.is_file(), src
            header=f.read_bytes()[:12]
            assert header[:4]==b"RIFF" and header[8:12]==b"WEBP", src
            images.append(f.name)
assert len(images)==len(set(images))==7
assert set(images)=={f.name for f in (p/"assets").glob("*.webp")}
for name in ("solution.md","trainer-guide.md","test-plan.md","README.md","TEST-RESULTS.md","illustrations.md"):
    assert (p/name).is_file(),name
print("Paketstruktur, JSON, Referenzen, Markdown-Grundstruktur, sieben Bildreferenzen und Bash-Syntax: OK")
PY
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v
