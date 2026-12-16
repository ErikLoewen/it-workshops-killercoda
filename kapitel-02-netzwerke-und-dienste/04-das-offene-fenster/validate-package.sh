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
expected_steps=["step1-client-und-server.md","step2-http-dienst.md","step3-erreichbarkeit.md","step4-bind-adressen.md","challenge.md"]
assert [s["text"] for s in details["steps"]]==expected_steps
assert details["steps"][-1]["verify"]=="verify.sh"
assert all("verify" not in s for s in details["steps"][:-1])
images=[]
rendered=[]
for entry in [details["intro"],*details["steps"],details["finish"]]:
    for k in ("text","foreground","background","verify"):
        if k in entry:
            q=pathlib.Path(entry[k])
            assert not q.is_absolute() and ".." not in q.parts and (p/q).is_file() and not (p/q).is_symlink(),entry[k]
    rendered.append(entry["text"])
for name in ("solution.md","trainer-guide.md","test-plan.md","README.md","TEST-RESULTS.md","illustrations.md"):
    assert (p/name).is_file(),name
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
expected={"0204-01-offenes-fenster.webp","0204-02-client-und-server.webp","0204-03-loopback-bindung.webp",
          "0204-04-hafenrelais.webp","0204-05-bind-adressen.webp","0204-06-prozess-und-erreichbarkeit.webp",
          "0204-07-ausstehende-meldung.webp"}
assets=p/"assets"
assert assets.is_dir() and not assets.is_symlink(),"assets-Verzeichnis fehlt"
asset_files=[f for f in assets.iterdir() if f.name != ".gitkeep"]
files={f.name for f in asset_files}
assert all(f.is_file() and not f.is_symlink() and f.suffix==".webp" for f in asset_files),"Unerwartete Datei in assets"
assert not images and not files or len(images)==len(set(images))==7 and set(images)==expected==files,"Unvollstaendige, doppelte oder unpassende Bildreferenzen"
# Parse every embedded shell and Python script delivered through foreground / verify.
setup=(p/"setup.sh").read_text()
for marker in ("PY","RELAY","LAUNCHER","BASHRC"):
    pieces=re.findall(r"<<'"+marker+r"'[^\n]*\n(.*?)\n"+marker+r"\n",setup,re.S)
    assert pieces,marker
    for i,source in enumerate(pieces):
        if marker=="PY":
            compile(source,f"setup.sh:{marker}:{i}","exec")
        else:
            subprocess.run(["bash","-n"],input=source,text=True,check=True)
ver=(p/"verify.sh").read_text().split("<<'PYTHON'\n",1)[1].rsplit("\nPYTHON",1)[0]
compile(ver,"verify.sh:embedded","exec")
print("Paketstruktur, JSON, Referenzen, Markdown, Bash-/Python-Syntax, Rechte: OK")
print("Bildmodus:", "7 vollstaendige Bildreferenzen" if images else "bildlos (vor Illustration), keine offenen Referenzen")
PY
if [[ "${1:-}" != --static-only ]]; then
  PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v
fi
