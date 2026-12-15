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
for entry in entries:
    for key in ('text','foreground','background','verify'):
        if key in entry:
            p=root/entry[key]; assert p.is_file(), f'Fehlt: {p}'
    text=(root/entry['text']).read_text(encoding='utf-8')
    assert text.count('<details>')==text.count('</details>'), entry['text']
    assert text.count('```')%2==0, entry['text']
    assert not re.search(r'!\[[^]]*\]\(',text), 'Keine Illustrationen in dieser Phase'
assert (root/'challenge.md').read_text().count('<details>')>=4
print('Paketstruktur: JSON, Referenzen, Schritte, Markdown-Grundstruktur und Skriptrechte OK.')
PY
python3 -B tests/test_verify.py
