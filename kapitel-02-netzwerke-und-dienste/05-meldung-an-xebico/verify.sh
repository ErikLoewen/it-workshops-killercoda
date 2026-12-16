#!/usr/bin/env bash
set -Eeuo pipefail
export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
state=/var/lib/labforge-0205
station=lf0205-nacht
fail() { printf 'Technischer Prueffehler: %s\n' "$*" >&2; exit 1; }
[[ -f "$state/ready" && $(<"$state/ready") == 0205-v1.0-rc1 ]] || fail 'Uebungsnetz nicht vorbereitet.'
[[ -e "/run/netns/$station" && -e /run/netns/lf0205-hafen ]] || fail 'Uebungsnetz fehlt.'
if [[ $EUID -ne 0 ]]; then
  [[ $(id -un) == telegrafist ]] || fail 'Falscher Pruefbenutzer.'
  self=$(stat -Lc '%d:%i' /proc/self/ns/net) || fail 'Eigene Umgebung nicht bestimmbar.'
  expected=$(stat -Lc '%d:%i' "/run/netns/$station") || fail 'Lab-Umgebung nicht bestimmbar.'
  [[ "$self" == "$expected" ]] || fail 'CHECK befindet sich ausserhalb des Uebungsnetzes.'
fi
svcuid=$(id -u xebico-svc) || fail 'Dienstkonto fehlt.'
[[ $svcuid != 0 ]] || fail 'Ungueltiges Dienstkonto.'
[[ -f "$state/session" && ! -L "$state/session" && -f "$state/evidence/requests.json" && ! -L "$state/evidence/requests.json" ]] || fail 'Uebermittlungsstatus fehlt.'
[[ $(stat -c '%u:%a' "$state") == 0:755 && $(stat -c '%u:%a' "$state/session") == 0:644 && $(stat -c '%u:%a' "$state/evidence") == "$svcuid:755" && $(stat -c '%u:%a' "$state/evidence/requests.json") == "$svcuid:644" ]] || fail 'Uebermittlungsstatus hat unerwartete Besitzrechte.'
/usr/bin/python3 -I - <<'PYVERIFY'
"""Read-only assessment of genuine, accepted HTTP operations."""
import json
import os
from pathlib import Path
import sys

VERSION = "0205-v1.0-rc1"
CLIENT = "10.26.1.10"
ERROR_HINTS = {
    "path": "Ressource nicht gefunden. Vergleiche den Pfad mit dem Uebermittlungsauftrag.",
    "method": "Methode nicht erlaubt. Pruefe die erwartete HTTP-Methode.",
    "type": "Datenformat nicht unterstuetzt. Pruefe den Content-Type.",
    "missing": "Meldung fehlt. Uebermittle den geforderten Request-Body.",
    "body": "Meldung stimmt nicht. Vergleiche deinen Text mit dem Auftrag.",
    "framing": "Request-Daten ungueltig. Pruefe den Aufbau deiner Anfrage.",
    "size": "Meldung zu gross. Verwende den kurzen Text aus dem Auftrag.",
}
class LabError(Exception): pass

def evaluate(data, session):
    if (not isinstance(data, dict) or data.get("session") != session
            or data.get("version") != VERSION or data.get("client") != CLIENT
            or any(type(data.get(k)) is not bool for k in ("auftrag","probe","meldung"))
            or "last_error" not in data
            or (data["last_error"] is not None and
                (not isinstance(data["last_error"], str) or data["last_error"] not in ERROR_HINTS))):
        raise LabError("Uebermittlungsstatus ist ungueltig. Bitte informiere die Kursleitung.")
    if not data["auftrag"]:
        return False, "Rufe den Uebermittlungsauftrag unter /auftrag erfolgreich ab."
    if not data["meldung"]:
        if data["last_error"]:
            return False, ERROR_HINTS[data["last_error"]]
        return False, "Die eigentliche Meldung wurde noch nicht angenommen. Nutze den Auftrag."
    return True, "Uebermittlungsauftrag abgerufen und Meldung erfolgreich von Xebico verarbeitet."

def main():
    state = Path("/var/lib/labforge-0205")
    try:
        # The evidence and session identifier are written only by setup and
        # the separate service UID. Nothing is written during CHECK.
        session = (state / "session").read_text().strip()
        if len(session) != 32 or any(c not in "0123456789abcdef" for c in session):
            raise LabError("Sitzungskennung fehlt oder ist ungueltig.")
        data = json.loads((state / "evidence" / "requests.json").read_text())
        ok, message = evaluate(data, session)
    except (OSError, UnicodeError, ValueError, LabError) as exc:
        print(f"Technischer Prueffehler: {exc}", file=sys.stderr)
        return 1
    print(("CHECK bestanden: " if ok else "CHECK noch nicht bestanden: ") + message)
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
PYVERIFY
