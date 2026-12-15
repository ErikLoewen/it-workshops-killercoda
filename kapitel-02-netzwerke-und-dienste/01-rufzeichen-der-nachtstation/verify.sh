#!/usr/bin/env bash
# Read-only final CHECK. Drop root privileges before reading learner files.
set -Eeuo pipefail
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
if (( EUID == 0 )); then
  if ! id telegrafist >/dev/null 2>&1; then
    printf 'Technischer Fehler: Das Teilnehmerkonto fehlt. Starte eine frische Sitzung.\n' >&2
    exit 1
  fi
  runner=(runuser -u telegrafist -- /usr/bin/python3 -I -X utf8 -)
else
  runner=(/usr/bin/python3 -I -X utf8 -)
fi
"${runner[@]}" <<'PY_VERIFY'
import ipaddress
import json
import os
import pathlib
import pwd
import shutil
import socket
import stat
import subprocess
import sys

USER = 'telegrafist'
REGISTER = pathlib.Path('/home/telegrafist/nachtstation/stationsregister.txt')
FIELDS = (
    'Benutzername', 'Hostname', 'Loopback-Schnittstelle', 'Loopback-Adresse',
    'Weitere Netzwerkschnittstelle', 'IPv4-Adresse dieser Schnittstelle',
)
MAX_BYTES = 32768


def network_sets(links):
    """Return interface names, true loopback names, and all valid other pairs."""
    names, loop_names, loop_with_address, other_pairs = set(), set(), set(), set()
    if not isinstance(links, list):
        raise ValueError('unerwartete ip-Ausgabe')
    for link in links:
        name = link['ifname']
        names.add(name)
        is_loop = 'LOOPBACK' in link.get('flags', [])
        if is_loop:
            loop_names.add(name)
        for record in link.get('addr_info', []):
            if record.get('family') != 'inet':
                continue
            addr = ipaddress.IPv4Address(record['local'])
            if is_loop and str(addr) == '127.0.0.1':
                loop_with_address.add(name)
            elif not is_loop and not addr.is_loopback:
                other_pairs.add((name, str(addr)))
    if not loop_with_address or not other_pairs:
        raise ValueError('Loopback oder weitere IPv4-Schnittstelle fehlt')
    return names, loop_names, loop_with_address, other_pairs


def read_network():
    ip = shutil.which('ip', path='/usr/sbin:/usr/bin:/sbin:/bin:/usr/local/sbin:/usr/local/bin')
    if not ip:
        raise OSError('ip fehlt')
    output = subprocess.check_output([ip, '-j', '-4', 'address', 'show'], text=True, timeout=5)
    return network_sets(json.loads(output))


def read_register(path):
    # Avoid blocking on pipes/devices; read only a short regular text file.
    fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK)
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            raise ValueError('Das Register muss eine normale Textdatei sein.')
        with os.fdopen(fd, 'rb', closefd=False) as stream:
            data = stream.read(MAX_BYTES + 1)
    finally:
        os.close(fd)
    if len(data) > MAX_BYTES:
        raise ValueError('Das Register ist zu gross. Verwende die kurze Textvorlage (maximal 32 KiB).')
    return data.decode('utf-8')


def parse_register(text):
    found = {field: [] for field in FIELDS}
    for line in text.splitlines():
        key, sep, value = line.partition(':')
        if sep and key.strip() in found:
            found[key.strip()].append(value.strip())
    errors, values = [], {}
    for field in FIELDS:
        entries = found[field]
        if not entries:
            errors.append(f'Pflichtfeld fehlt: {field}. Lass den Feldnamen mit Doppelpunkt stehen.')
        elif len(entries) != 1:
            errors.append(f'Pflichtfeld mehrfach vorhanden: {field}. Behalte genau eine Zeile.')
        elif not entries[0]:
            errors.append(f'Pflichtfeld leer: {field}. Ergaenze den tatsaechlich beobachteten Wert.')
        else:
            values[field] = entries[0]
    return values, errors


def evaluate(text, username, hostname, network):
    values, errors = parse_register(text)
    if errors:
        return errors
    names, loop_names, loop_with_address, other_pairs = network
    if values['Benutzername'] != username:
        errors.append('Benutzername: Pruefe dein Teilnehmerkonto mit whoami.')
    if values['Hostname'] != hostname:
        errors.append('Hostname: Der eingetragene Name stimmt nicht. Pruefe hostname erneut.')
    loop_if = values['Loopback-Schnittstelle']
    if loop_if not in loop_with_address:
        errors.append('Loopback-Schnittstelle: Suche mit ip address den Loopback-Abschnitt mit 127.0.0.1. Verwende den Namen ohne @-Zusatz.')
    if values['Loopback-Adresse'] != '127.0.0.1':
        errors.append('Loopback-Adresse: Pruefe die IPv4-Adresse im Loopback-Abschnitt; ohne Praefix eintragen.')
    other_if = values['Weitere Netzwerkschnittstelle']
    other_ip = values['IPv4-Adresse dieser Schnittstelle']
    interface_ok = False
    if other_if in loop_names:
        errors.append('Weitere Netzwerkschnittstelle: Loopback zaehlt hier nicht. Waehle eine andere Schnittstelle mit IPv4-Adresse.')
    elif other_if not in names:
        errors.append('Weitere Netzwerkschnittstelle: Dieser Name ist nicht vorhanden. Pruefe die Abschnittsanfaenge; ohne @-Zusatz eintragen.')
    elif not any(name == other_if for name, _ in other_pairs):
        errors.append('Weitere Netzwerkschnittstelle: Dieser Schnittstelle ist keine geeignete Nicht-Loopback-IPv4-Adresse zugeordnet.')
    else:
        interface_ok = True
    try:
        address = ipaddress.IPv4Address(other_ip)
    except ValueError:
        errors.append('IPv4-Adresse dieser Schnittstelle: Trage eine IPv4-Adresse ohne /Praefix ein.')
    else:
        if address.is_loopback:
            errors.append('IPv4-Adresse dieser Schnittstelle: Eine Loopback-Adresse ist hier nicht geeignet.')
        elif interface_ok and (other_if, str(address)) not in other_pairs:
            errors.append('IPv4-Adresse dieser Schnittstelle: Die Adresse gehoert nicht zur eingetragenen Schnittstelle. Vergleiche die inet-Zeilen desselben Abschnitts.')
    return errors


def main():
    try:
        username = pwd.getpwuid(os.getuid()).pw_name
        if username != USER:
            raise ValueError('CHECK laeuft nicht unter dem Teilnehmerkonto')
        hostname = socket.gethostname()
        if not hostname or hostname == USER:
            raise ValueError('Benutzername und Hostname sind nicht unterscheidbar')
        network = read_network()
    except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError):
        print('Technischer Fehler: Der aktuelle Systemzustand konnte nicht geprueft werden. Pruefe die Sitzung; bei anhaltendem Fehler starte frisch.', file=sys.stderr)
        return 1
    try:
        text = read_register(REGISTER)
    except FileNotFoundError:
        print('stationsregister.txt fehlt. Pruefe mit pwd deinen Standort und den angegebenen Dateipfad.', file=sys.stderr)
        return 1
    except UnicodeDecodeError:
        print('stationsregister.txt ist nicht als UTF-8-Text lesbar. Speichere sie als normale Textdatei.', file=sys.stderr)
        return 1
    except ValueError as exc:
        print(str(exc), file=sys.stderr)
        return 1
    except OSError:
        print('stationsregister.txt ist nicht lesbar. Pruefe Datei und Zugriff.', file=sys.stderr)
        return 1
    errors = evaluate(text, username, hostname, network)
    if errors:
        print('Das Stationsregister ist noch nicht vollstaendig korrekt:', file=sys.stderr)
        for error in errors:
            print(f'- {error}', file=sys.stderr)
        return 1
    print('CHECK erfolgreich: Alle sechs Angaben entsprechen dem tatsaechlichen Systemzustand.')
    print('Benutzer, Hostname, Loopback und weitere IPv4-Zuordnung stimmen. Moin, das sieht ordentlich aus.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
PY_VERIFY
