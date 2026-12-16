#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  ""|--static-only) ;;
  *) printf 'Verwendung: ./validate-package.sh [--static-only]\n' >&2; exit 64 ;;
esac
[[ "$#" -le 1 ]] || exit 64
for path in setup.sh foreground.sh verify.sh validate-package.sh; do
  bash -n "$path"
  test -x "$path"
done
python3 -I - <<'PY'
import json,pathlib,re,struct,subprocess
p=pathlib.Path(".")
d=json.loads((p/"index.json").read_text())
assert d["backend"]["imageid"]=="ubuntu"
details=d["details"]
assert details["intro"]=={"text":"intro.md","background":"setup.sh","foreground":"foreground.sh"}
assert details["finish"]=={"text":"finish.md"}
expected_steps=["step1-die-gegenstelle.md","step2-request-und-response.md","step3-http-fehler.md","step4-methode-header-und-body.md","challenge.md"]
assert [s["text"] for s in details["steps"]]==expected_steps
assert details["steps"][-1]["verify"]=="verify.sh"
assert all("verify" not in s for s in details["steps"][:-1])
rendered=[]
for entry in [details["intro"],*details["steps"],details["finish"]]:
    for k in ("text","foreground","background","verify"):
        if k in entry:
            q=pathlib.Path(entry[k])
            assert not q.is_absolute() and ".." not in q.parts and (p/q).is_file() and not (p/q).is_symlink(),entry[k]
    rendered.append(entry["text"])
for name in ("solution.md","trainer-guide.md","test-plan.md","README.md","TEST-RESULTS.md","illustrations.md"):
    assert (p/name).is_file(),name
for name in ("test_http.py","test_verify.py","test_startup.py","test_package.py","common.py"):
    assert (p/"tests"/name).is_file(),name
    compile((p/"tests"/name).read_text(),name,"exec")
images=[]
for f in sorted(p.glob("*.md")):
    t=f.read_text()
    assert t.count("<details>")==t.count("</details>")==t.count("<summary>")==t.count("</summary>"),f
    assert t.count("```")%2==0,f
    matches=re.findall(r"!\[([^\]]*)\]\(([^)]+)\)",t)
    assert t.count("![")==len(matches),f"Ungueltige Bildreferenz: {f}"
    for alt,src in matches:
        assert alt.strip(), f"Alt-Text fehlt: {src}"
        assert re.fullmatch(r"\./assets/[a-z0-9-]+\.webp",src), f"Bildpfad muss ./assets/dateiname.webp entsprechen: {src}"
        asset=p/src
        assert asset.is_file() and not asset.is_symlink(), f"Bild fehlt: {src}"
        data=asset.read_bytes()
        assert len(data)>=20 and data[:4]==b"RIFF" and data[8:12]==b"WEBP" and struct.unpack("<I",data[4:8])[0]+8==len(data),f"WebP-Header/Laenge ungueltig: {src}"
        assert f.name in rendered,f"Bildreferenz ausserhalb Teilnehmerpfad: {f}"
        images.append(asset.name)
assets=p/"assets"
assert assets.is_dir() and not assets.is_symlink(),"assets-Verzeichnis fehlt"
files=set()
for f in assets.iterdir():
    assert f.is_file() and not f.is_symlink(),f"Unerwartete Datei in assets: {f}"
    if f.name==".gitkeep":
        assert f.stat().st_size==0,".gitkeep muss leer sein"
        continue
    assert f.suffix==".webp",f"Unerwartete Datei in assets: {f}"
    files.add(f.name)
assert len(images)==len(set(images)) and set(images)==files,"Unvollstaendige, doppelte oder unpassende Bildreferenzen"
# Parse every embedded shell and Python script delivered through setup/verify.
setup=(p/"setup.sh").read_text()
for marker,count in (("PY",4),("RECEIVER",1),("XEBICO",1),("BASHRC",1)):
    pieces=re.findall(r"<<'"+marker+r"'[^\n]*\n(.*?)\n"+marker+r"\n",setup,re.S)
    assert len(pieces)==count, (marker,len(pieces))
    for i,source in enumerate(pieces):
        if marker=="BASHRC":
            subprocess.run(["bash","-n"],input=source,text=True,check=True)
        else:
            compile(source,f"setup.sh:{marker}:{i}","exec")
ver=(p/"verify.sh").read_text().split("<<'PYVERIFY'\n",1)[1].rsplit("\nPYVERIFY",1)[0]
compile(ver,"verify.sh:embedded","exec")
print("Paketstruktur, JSON, Referenzen, Markdown, Bash-/Python-Syntax, Rechte: OK")
print("Bildmodus:", f"{len(images)} vollstaendige Bildreferenzen" if images else "bildlos")
PY
if [[ "${1:-}" != --static-only ]]; then
  PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v
fi
