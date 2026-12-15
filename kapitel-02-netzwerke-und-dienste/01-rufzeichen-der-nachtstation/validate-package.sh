#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "$0")"
for file in setup.sh verify.sh validate-package.sh; do
  bash -n "$file"
  [[ -x "$file" ]] || { echo "Nicht ausführbar: $file" >&2; exit 1; }
done
python3 -B - <<'PY'
import json, pathlib, re
root=pathlib.Path.cwd()
index=json.loads((root/'index.json').read_text())
assert index['backend']['imageid']=='ubuntu'
details=index['details']
entries=[details['intro'], *details['steps'], details['finish']]
assert len(details['steps'])==5
assert [i.get('verify') for i in details['steps']]==[None,None,None,None,'verify.sh']
image_refs=[]
for entry in entries:
    for key in ('text','foreground','background','verify'):
        if key in entry:
            p=root/entry[key]; assert p.is_file(), f'Fehlt: {p}'
    text=(root/entry['text']).read_text(encoding='utf-8')
    assert text.count('<details>')==text.count('</details>'), entry['text']
    assert text.count('```')%2==0, entry['text']
    for alt, ref in re.findall(r'!\[([^]]*)\]\(([^)]+)\)', text):
        assert alt.strip(), f'Alt-Text fehlt: {ref}'
        assert ref.startswith('./assets/') and pathlib.Path(ref).suffix=='.webp', ref
        p=root/ref
        assert p.is_file() and p.resolve().parent==(root/'assets').resolve(), ref
        with p.open('rb') as image:
            header=image.read(12)
        assert header[:4]==b'RIFF' and header[8:12]==b'WEBP', ref
        image_refs.append(p.resolve())
assert len(image_refs)==len(set(image_refs))==7
assert set(image_refs)=={p.resolve() for p in (root/'assets').glob('*.webp')}
assert not re.search(r'!\[[^]]*\]\(', (root/'challenge.md').read_text()), 'Challenge bleibt bildfrei'
assert (root/'challenge.md').read_text().count('<details>')>=4
for name in ('setup.sh', 'verify.sh'):
    assert (root/name).read_bytes().isascii(), f'Nicht-ASCII-Zeichen in {name}'
print('Paketstruktur: JSON, Referenzen, Schritte, Markdown-Grundstruktur, sieben WebP-Bildreferenzen und Skriptrechte OK.')
PY
python3 -B tests/test_verify.py
