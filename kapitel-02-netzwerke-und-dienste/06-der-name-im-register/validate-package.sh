#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  ""|--static-only) ;;
  *) echo 'Verwendung: ./validate-package.sh [--static-only]' >&2; exit 64 ;;
esac
[[ "$#" -le 1 ]] || exit 64
for f in setup.sh foreground.sh verify.sh validate-package.sh; do
  bash -n "$f"
  test -x "$f"
done
export PYTHONDONTWRITEBYTECODE=1
python3 -m json.tool index.json >/dev/null
python3 -m unittest discover -s tests -p test_package.py -v
if [[ "${1:-}" != --static-only ]]; then
  python3 -m unittest discover -s tests -v
fi
