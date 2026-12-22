#!/usr/bin/env bash
set -Eeuo pipefail
export LC_ALL=C
station=lf0203-nacht
lab_user=telegrafist
state=/var/lib/labforge-0203
fail() { printf 'Technischer Prueffehler: %s\n' "$*" >&2; exit 1; }
[[ -f "$state/ready" && $(<"$state/ready") == '0203-v1.0-rc1' ]] || fail 'Uebungsnetz nicht vorbereitet.'
[[ -e "/run/netns/$station" ]] || fail 'Netzwerkumgebung fehlt.'
if [[ $EUID == 0 ]]; then
  runner=(ip netns exec "$station" runuser -u "$lab_user" -- /usr/bin/python3 -I -)
else
  [[ $(id -un) == "$lab_user" ]] || fail 'Falscher Pruefbenutzer.'
  self=$(stat -Lc '%d:%i' /proc/self/ns/net) || fail 'Eigene Umgebung nicht bestimmbar.'
  expected=$(stat -Lc '%d:%i' "/run/netns/$station") || fail 'Lab-Umgebung nicht bestimmbar.'
  [[ "$self" == "$expected" ]] || fail 'CHECK befindet sich ausserhalb des Uebungsnetzes.'
  runner=(/usr/bin/python3 -I -)
fi
"${runner[@]}" <<'PYTHON'
import os
import re
import stat
import subprocess
import sys
import ipaddress
from pathlib import Path

FILE = "/home/telegrafist/nachtstation/dienstprotokoll.txt"
LIMIT = 32768
FIELDS = ("Dienst", "Protokoll", "Lokale IPv4-Adresse", "Port", "PID", "TCP-Verbindung (ESTAB)")
SCRIPT = "/var/lib/labforge-0203/programs/leitung-zwei.py"

class LabError(Exception):
    pass

class DocumentError(Exception):
    pass

def read_document(path):
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK | os.O_NOFOLLOW)
        with os.fdopen(fd, "rb") as stream:
            meta = os.fstat(stream.fileno())
            if not stat.S_ISREG(meta.st_mode) or meta.st_size > LIMIT:
                raise DocumentError("Protokoll muss eine normale Textdatei bis 32 KiB sein.")
            raw = stream.read(LIMIT + 1)
        if len(raw) > LIMIT:
            raise DocumentError("Protokoll ist groesser als 32 KiB.")
        return raw.decode("utf-8")
    except FileNotFoundError as exc:
        raise DocumentError("dienstprotokoll.txt fehlt; pruefe den Arbeitsordner.") from exc
    except (OSError, UnicodeError) as exc:
        raise DocumentError("Protokoll nicht als regulaere UTF-8-Datei lesbar.") from exc

def parse_document(text):
    values, errors = {}, []
    for line in text.splitlines():
        if ":" not in line:
            continue
        key, value = (part.strip() for part in line.split(":", 1))
        if key not in FIELDS:
            continue
        if key in values:
            errors.append(f"{key}: Feld mehrfach vorhanden.")
            continue
        values[key] = value
        if not value:
            errors.append(f"{key}: Wert fehlt.")
    for key in FIELDS:
        if key not in values:
            errors.append(f"{key}: Pflichtfeld fehlt.")
    return values, errors

def socket_rows(flags, run=subprocess.run):
    try:
        result = run(["/usr/bin/ss", "-H", "-4", flags], capture_output=True,
                     text=True, timeout=5, check=False)
        if result.returncode:
            raise LabError("ss konnte nicht ausgefuehrt werden.")
        rows = []
        for line in result.stdout.splitlines():
            if not line.strip():
                continue
            row = line.split(None, 5)
            if len(row) < 5:
                raise LabError("Unerwartete ss-Ausgabe.")
            rows.append(row)
        return rows
    except (OSError, subprocess.SubprocessError) as exc:
        raise LabError("ss-Ausgabe nicht ermittelbar.") from exc

def process_matches(pid):
    try:
        proc = Path("/proc", str(pid))
        if proc.stat().st_uid != os.getuid():
            return False
        args = (proc / "cmdline").read_bytes().split(b"\0")
        return SCRIPT.encode() in args
    except OSError:
        return False

def pids(row):
    return [int(pid) for pid in re.findall(r"\bpid=(\d+)", row[5])] if len(row) == 6 else []

def live_expected(rows=socket_rows, owns=process_matches):
    listeners = rows("-ltnp")
    matches = [(r, pid) for r in listeners if r[0] == "LISTEN"
               for pid in set(pids(r)) if owns(pid)]
    if len(matches) != 1:
        raise LabError("Empfangsdienst nicht eindeutig als TCP-Listener sichtbar. Pruefe Lab-Bereitschaft.")
    row, pid = matches[0]
    try:
        address, port = row[3].rsplit(":", 1)
        address = str(ipaddress.IPv4Address(address))
        port = int(port)
    except (ValueError, IndexError) as exc:
        raise LabError("Lokaler Listener nicht auswertbar.") from exc
    # Fixed lab design: distinguish infrastructure drift from learner mistakes.
    if (address, port) != ("127.0.0.1", 4272):
        raise LabError("Empfangsdienst entspricht nicht dem vorbereiteten Lab-Zustand.")
    all_tcp = rows("-tanp")
    # Require the SAME listener with the same process in the second snapshot.
    if not any(r[0] == "LISTEN" and r[3] == row[3] and pid in pids(r)
               for r in all_tcp) or not owns(pid):
        raise LabError("Empfangsdienst hat sich waehrend der Pruefung veraendert.")
    established = any(r[0] == "ESTAB" and r[3] == row[3] for r in all_tcp)
    return dict(zip(FIELDS, ("leitung-zwei.py", "tcp", address, str(port), str(pid),
                             "ja" if established else "nein")))

HINTS = {
    "Dienst": "Skriptnamen im Dienstregister lesen, mit ps aux und grep den Python-Prozess suchen und dessen PID bei ss -ltnp zuordnen.",
    "Protokoll": "TCP-Listener mit ss -ltnp untersuchen.",
    "Lokale IPv4-Adresse": "Adresse vor dem Doppelpunkt in Local Address:Port lesen.",
    "Port": "Port hinter dem Doppelpunkt in derselben Listener-Zeile lesen.",
    "PID": "PID des Python-Prozesses aus ps aux mit pid= in der zugehoerigen ss-Zeile abgleichen.",
    "TCP-Verbindung (ESTAB)": "ss -tan mit der vollstaendigen lokalen Adresse samt Port vergleichen."
}

def compare(values, expected):
    errors = []
    for key in FIELDS:
        value = values.get(key, "")
        if value != expected[key]:
            if key == "TCP-Verbindung (ESTAB)" and value not in ("ja", "nein"):
                errors.append(f"{key}: Nur ja oder nein eintragen.")
            else:
                errors.append(f"{key}: Befund stimmt nicht. {HINTS[key]}")
    return errors

def main():
    if os.getuid() == 0:
        print("Technischer Prueffehler: Verifier muss als Teilnehmer lesen.", file=sys.stderr)
        return 1
    try:
        values, errors = parse_document(read_document(FILE))
        if not errors:
            errors = compare(values, live_expected())
    except DocumentError as exc:
        print(f"Protokoll: {exc}")
        return 1
    except LabError as exc:
        print(f"Technischer Prueffehler: {exc}")
        return 1
    if errors:
        print("\n".join(errors))
        return 1
    print("CHECK bestanden: Dienst, Listener, Prozess und TCP-Verbindungszustand stimmen.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
PYTHON
