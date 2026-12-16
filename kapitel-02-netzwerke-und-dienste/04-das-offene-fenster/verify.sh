#!/usr/bin/env bash
set -Eeuo pipefail
export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
state=/var/lib/labforge-0204
station=lf0204-nacht
fail() { printf 'Technischer Prueffehler: %s\n' "$*" >&2; exit 1; }
[[ -f "$state/ready" && $(<"$state/ready") == '0204-v1.0-rc3' ]] || fail 'Uebungsnetz nicht vorbereitet.'
[[ -e "/run/netns/$station" && -e /run/netns/lf0204-hafen && -x "$state/relay-curl" ]] || fail 'Netzwerkumgebung oder Client-Wechsel fehlt.'
if [[ $EUID -ne 0 ]]; then
  [[ $(id -un) == telegrafist ]] || fail 'Falscher Pruefbenutzer.'
  self=$(stat -Lc '%d:%i' /proc/self/ns/net) || fail 'Eigene Umgebung nicht bestimmbar.'
  expected=$(stat -Lc '%d:%i' "/run/netns/$station") || fail 'Lab-Umgebung nicht bestimmbar.'
  [[ "$self" == "$expected" ]] || fail 'CHECK befindet sich ausserhalb des Uebungsnetzes.'
fi
/usr/bin/python3 -I - <<'PYTHON'
import os
import subprocess
import sys
from dataclasses import dataclass

PORT = "4281"
ADDRESS = "10.26.1.10"
URL = f"http://{ADDRESS}:{PORT}/status.txt"
LOOP_URL = f"http://127.0.0.1:{PORT}/status.txt"
EXPECTED = b"NACHTSTATION // FREIGABE BEREIT\n"
HELPER = "/var/lib/labforge-0204/relay-curl"
ENV = ["/usr/bin/env", "-i", "HOME=/home/telegrafist", "PATH=/usr/bin:/bin", "LC_ALL=C"]
CURL = ["/usr/bin/curl", "-q", "--noproxy", "*", "--connect-timeout", "2",
        "--max-time", "3", "--max-filesize", "32768", "--silent", "--show-error",
        "--write-out", "\n%{http_code}", "--"]

class LabError(Exception):
    pass

class TaskError(Exception):
    pass

def station_cmd(args, root):
    if root:
        return ["/usr/sbin/ip","netns","exec","lf0204-nacht",
                "/usr/sbin/runuser","-u","telegrafist","--",*ENV,*args]
    return [*ENV,*args]

def relay_cmd(root):
    args = [HELPER, "--check", URL]
    return args if root else ["/usr/bin/sudo","-n","--",*args]

def perform(args, run=subprocess.run):
    try:
        return run(args, capture_output=True, timeout=6, check=False)
    except (OSError, subprocess.SubprocessError) as exc:
        raise LabError("Pruefbefehl nicht ausfuehrbar oder Zeitlimit ueberschritten.") from exc

def listeners(root, run=subprocess.run):
    # Both address families: also reject unexpected IPv6 / dual-stack listeners.
    r = perform(station_cmd(["/usr/bin/ss","-H","-ltn"],root),run)
    if r.returncode:
        raise LabError("TCP-Listener konnten nicht gelesen werden.")
    found = []
    try:
        for line in r.stdout.decode("ascii").splitlines():
            if not line.strip():
                continue
            fields = line.split()
            if len(fields) < 5 or fields[0] != "LISTEN" or ":" not in fields[3]:
                raise ValueError("unexpected row")
            address, port = fields[3].rsplit(":",1)
            if port == PORT:
                found.append(address)
    except (UnicodeError, ValueError, IndexError) as exc:
        raise LabError("Unerwartete ss-Ausgabe.") from exc
    return found

@dataclass(frozen=True)
class Probe:
    rc: int
    status: int
    body: bytes

def parse_probe(result):
    body, sep, code = result.stdout.rpartition(b"\n")
    # Curl emits the status trailer even for connection failures. If it is
    # missing, it could instead be a failed namespace / sudo / execution.
    if not sep or len(code)!=3 or not code.isdigit():
        raise LabError("HTTP-Pruefung nicht auswertbar. Pruefe Lab-Bereitschaft.")
    return Probe(result.returncode, int(code), body)

def probe(args, run=subprocess.run):
    return parse_probe(perform(args,run))

def require_response(result, context):
    if result.rc:
        if result.rc in (6,7,28,52,55,56):
            raise TaskError(f"{context}: HTTP-Anfrage fehlgeschlagen (curl {result.rc}). Pruefe Listener, Bind-Adresse und Netzwerkweg.")
        if result.rc == 63:
            raise TaskError(f"{context}: Antwort uebersteigt das Prueflimit; kontrolliere das bereitgestellte Verzeichnis.")
        raise LabError(f"{context}: Client- oder Prueffehler (Status {result.rc}).")
    if result.status != 200:
        raise TaskError(f"{context}: Dienst antwortet, liefert aber nicht die erwartete Ressource (HTTP {result.status}).")
    if result.body != EXPECTED:
        raise TaskError(f"{context}: Antwortinhalt stimmt nicht. Pruefe Ressource und bereitgestelltes Verzeichnis.")

def validate(read_listeners, local_probe, remote_probe):
    current = read_listeners()
    if not current:
        raise TaskError("Auf Port 4281 wurde kein TCP-Listener gefunden. Pruefe mit ss, ob dein Freigabedienst noch laeuft.")
    if current != [ADDRESS]:
        shown = ", ".join(current)
        raise TaskError(f"Port 4281 lauscht an {shown}, nicht ausschliesslich an der geforderten Adresse. Pruefe --bind und weitere Listener.")
    require_response(local_probe(URL), "Nachtstation")
    require_response(remote_probe(), "Hafenrelais")
    loop = local_probe(LOOP_URL)
    if loop.rc != 7 or loop.status != 0:
        if loop.rc == 0 or loop.status != 0:
            raise TaskError("Unerwartete HTTP-Antwort ueber Loopback. Pruefe die zusaetzliche Bindung.")
        # A timeout is not equivalent to a refused connection; do not pass.
        raise LabError(f"Loopback-Pruefung liefert keinen eindeutigen TCP-Verbindungsfehler (curl {loop.rc}).")
    # A listener must still have the required address at the end of the probes.
    if read_listeners() != [ADDRESS]:
        raise TaskError("Der Listener hat sich waehrend der Pruefung veraendert. Lass den Freigabedienst laufen.")

def main():
    root = os.geteuid() == 0
    try:
        validate(lambda: listeners(root),
                 lambda url: probe(station_cmd([*CURL,url],root)),
                 lambda: probe(relay_cmd(root)))
    except TaskError as exc:
        print(f"CHECK noch nicht bestanden: {exc}")
        return 1
    except LabError as exc:
        print(f"Technischer Prueffehler: {exc}",file=sys.stderr)
        return 1
    print("CHECK bestanden: Bind-Adresse, TCP-Listener und HTTP-Antwort aus Nachtstation und Hafenrelais stimmen. Kein Loopback-Zugriff.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
PYTHON
