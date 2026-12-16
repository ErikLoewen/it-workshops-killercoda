#!/usr/bin/env bash
set -Eeuo pipefail
export LC_ALL=C
station=lf0202-nacht
lab_user=telegrafist
state=/var/lib/labforge-0202
fail() { printf 'Technischer Prueffehler: %s\n' "$*" >&2; exit 1; }
[[ -f "$state/ready" && $(<"$state/ready") == '0202-v1.0-rc1' ]] || fail 'Uebungsnetz nicht vorbereitet.'
[[ -e "/run/netns/$station" ]] || fail 'Netzwerkumgebung fehlt.'
# A platform CHECK may run independently as root, outside the learner shell.
# Enter the same network namespace, then inspect the environment as learner.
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
import ipaddress
import json
import os
import re
import shutil
import stat
import subprocess
import sys

TARGET = "10.26.2.26"
CONTROL = "10.26.2.99"
FILE = "/home/telegrafist/nachtstation/verbindungsprotokoll.txt"
LIMIT = 32768
FIELDS = (
    "Zieladresse", "Ausgangsschnittstelle", "Naechster Hop",
    "IPv4-Quelladresse", "ICMP-Antwort", "Kontrolladresse", "ICMP-Kontrollantwort",
)
IP_FIELDS = {"Zieladresse", "Naechster Hop", "IPv4-Quelladresse", "Kontrolladresse"}


class LabError(Exception):
    pass


class DocumentError(Exception):
    pass


def read_document(path):
    try:
        # Nonblocking and no following symlinks: a CHECK never hangs on a FIFO
        # and never reads a participant-selected target of a symbolic link.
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
        raise DocumentError("verbindungsprotokoll.txt fehlt; pruefe den Arbeitsordner.") from exc
    except (OSError, UnicodeError) as exc:
        raise DocumentError("Protokoll nicht als regulaere UTF-8-Datei lesbar.") from exc


def parse_document(text):
    values = {}
    errors = []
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


def route_lookup(target, run=subprocess.run):
    ip = shutil.which("ip", path="/usr/sbin:/usr/bin:/sbin:/bin")
    # Tests inject a command runner; the production path requires the tool.
    if not ip:
        raise LabError("ip fehlt.")
    try:
        result = run([ip, "-j", "-4", "route", "get", target], capture_output=True,
                     text=True, timeout=5, check=False)
        if result.returncode:
            raise LabError(f"Keine Route zu {target} ermittelbar.")
        rows = json.loads(result.stdout)
        if len(rows) != 1 or not isinstance(rows[0], dict):
            raise LabError("Unerwartete Routenausgabe.")
        route = rows[0]
        if route.get("dst") != target:
            raise LabError("Routenziel stimmt nicht.")
        dev = route["dev"]
        gateway = str(ipaddress.IPv4Address(route["gateway"]))
        source = str(ipaddress.IPv4Address(route["prefsrc"]))
        if not isinstance(dev, str) or not dev:
            raise LabError("Ausgangsschnittstelle fehlt.")
        return dev, gateway, source
    except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError) as exc:
        raise LabError(f"Route zu {target} nicht auswertbar.") from exc


def ping_answer(target, run=subprocess.run):
    ping = shutil.which("ping", path="/usr/sbin:/usr/bin:/sbin:/bin")
    if not ping:
        raise LabError("ping fehlt.")
    try:
        result = run([ping, "-n", "-c", "3", "-W", "1", target],
                     capture_output=True, text=True, timeout=8, check=False)
    except (OSError, subprocess.SubprocessError) as exc:
        raise LabError(f"Ping-Test zu {target} konnte nicht ausgefuehrt werden.") from exc
    if result.returncode not in (0, 1):
        raise LabError(f"Ping-Test zu {target} meldet einen technischen Fehler.")
    summary = re.search(r"(?m)^(\d+) packets transmitted, (\d+) (?:packets )?received\b", result.stdout)
    if not summary or int(summary.group(1)) != 3:
        raise LabError(f"Ping-Ausgabe zu {target} nicht auswertbar.")
    received = int(summary.group(2))
    if not 0 <= received <= 3 or (result.returncode == 0) != (received > 0):
        raise LabError(f"Widerspruechlicher Ping-Befund zu {target}.")
    return "ja" if received else "nein"


def live_expected(route=route_lookup, ping=ping_answer):
    dev, gateway, source = route(TARGET)
    control_route = route(CONTROL)
    if control_route != (dev, gateway, source):
        raise LabError("Die beiden Pruefadressen haben nicht den erwarteten gemeinsamen Leitungsweg.")
    a, b = ping(TARGET), ping(CONTROL)
    if (a, b) != ("ja", "nein"):
        raise LabError("Pruefnetz liefert nicht die vorgesehenen ICMP-Befunde. Erneut CHECK versuchen; keine Routen aendern.")
    return dict(zip(FIELDS, (TARGET, dev, gateway, source, a, CONTROL, b)))


def compare(values, expected):
    errors = []
    for key, wanted in expected.items():
        value = values.get(key, "")
        if not value:
            continue
        if key in IP_FIELDS:
            try:
                ipaddress.IPv4Address(value)
            except ValueError:
                errors.append(f"{key}: Eine IPv4-Adresse ohne Praefix eintragen.")
                continue
        if key.startswith("ICMP-") and value not in ("ja", "nein"):
            errors.append(f"{key}: Nur ja oder nein eintragen.")
            continue
        if value == wanted:
            continue
        if key in ("Zieladresse", "Kontrolladresse"):
            hint = "Adresse im Arbeitsauftrag nachlesen."
        elif key == "Ausgangsschnittstelle":
            hint = "In ip route get hinter dev nachsehen."
        elif key == "Naechster Hop":
            hint = "In ip route get hinter via nachsehen."
        elif key == "IPv4-Quelladresse":
            hint = "In ip route get hinter src nachsehen."
        else:
            hint = "Begrenzten Ping-Test wiederholen und empfangene Echo-Antworten zaehlen."
        errors.append(f"{key}: Befund stimmt nicht. {hint}")
    return errors


def main():
    if os.getuid() == 0:
        print("Technischer Prueffehler: Verifier muss als Teilnehmer lesen.", file=sys.stderr)
        return 1
    try:
        values, errors = parse_document(read_document(FILE))
        if errors:
            print("\n".join(errors))
            return 1
        expected = live_expected()
        errors = compare(values, expected)
    except DocumentError as exc:
        print(f"Protokoll: {exc}")
        return 1
    except LabError as exc:
        print(f"Technischer Prueffehler: {exc}")
        return 1
    if errors:
        print("\n".join(errors))
        return 1
    print("CHECK bestanden: Route, Adressangaben und ICMP-Befunde stimmen.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
PYTHON
