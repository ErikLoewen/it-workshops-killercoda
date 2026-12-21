#!/usr/bin/env bash
# Only run in a fresh disposable Killercoda Ubuntu VM.
set -Eeuo pipefail
export LC_ALL=C PATH=/usr/sbin:/usr/bin:/sbin:/bin
lab_user=telegrafist
svc_user=xebico-svc
lab_home=/home/telegrafist
workdir="$lab_home/nachtstation"
state=/var/lib/labforge-0208
station=lf0208-nacht
gateway=lf0208-dach
relay=lf0208-hafen
config="/etc/netns/$station"
version=0208-v1.0-rc1
status=/run/labforge-0208-rc1.status
[[ $EUID -eq 0 ]] || { echo 'Setup-Fehler: Nur root in einer frischen Wegwerf-VM.' >&2; exit 1; }
exec 9>/run/labforge-0208.lock
flock -n 9 || { echo 'Setup laeuft bereits.' >&2; exit 1; }
status_write() {
  local tmp
  tmp=$(mktemp /run/.labforge-0208-rc1.XXXXXX)
  printf '%s\n' "$1" >"$tmp"
  chmod 0644 "$tmp"
  mv -f -- "$tmp" "$status"
}
failure='Unerwarteter Setup-Fehler.'
fail() { failure="$*"; printf 'Setup-Fehler: %s\n' "$*" >&2; exit 1; }

# Terminalstandard v1: Guard, Session-Keeper und Teilnehmer-Konfiguration installieren.
publish_terminal() {
  bash "${labforge_dir}/labforge-install" \
    --user "$lab_user" --home "$lab_home" --rcfile "$state/programs/bashrc" \
    --netns "$station" --notice 'Nachtstation bereit.'
}

# Terminalstandard v1: Die Laufzeitdateien liegen im hochgeladenen Asset-Ordner.
labforge_dir=""
for _ in {1..60}; do
  if [[ -f "/tmp/labforge-0208-assets/labforge/labforge-install" ]]; then
    labforge_dir="/tmp/labforge-0208-assets/labforge"
    break
  fi
  sleep 0.5
done
[[ -n "${labforge_dir}" ]] || fail 'Die Terminal-Laufzeitdateien wurden nicht als Asset gefunden.'
created_ns=()
created_lab=0
created_svc=0
created_state=0
created_config=0
cleanup() {
  local rc=$? ns pid
  if ((rc)); then
    status_write "error: $failure" || true
    for ns in "${created_ns[@]}"; do
      while read -r pid; do [[ "$pid" =~ ^[0-9]+$ ]] && kill -TERM "$pid" 2>/dev/null || true; done < <(ip netns pids "$ns" 2>/dev/null || true)
    done
    sleep 0.2
    for ns in "${created_ns[@]}"; do
      while read -r pid; do [[ "$pid" =~ ^[0-9]+$ ]] && kill -KILL "$pid" 2>/dev/null || true; done < <(ip netns pids "$ns" 2>/dev/null || true)
      ip netns del "$ns" 2>/dev/null || true
    done
    if ((created_config)); then rm -rf -- "$config"; fi
    if ((created_svc)); then userdel "$svc_user" >/dev/null 2>&1 || true; fi
    if ((created_lab)); then userdel -r "$lab_user" >/dev/null 2>&1 || true; fi
    if ((created_state)); then rm -rf -- "$state"; fi
  fi
}
trap cleanup EXIT
trap 'failure="Unerwarteter Setup-Fehler in Zeile $LINENO"; printf "%s\n" "$failure" >&2' ERR
status_write running

# Require existing mount targets; never create or replace global resolver files.
for path in /etc/hosts /etc/nsswitch.conf /etc/resolv.conf; do
  [[ -f "$path" && -r "$path" ]] || fail "Mount-Ziel nicht lesbar: $path"
done
host_snapshot() {
  for path in /etc/hosts /etc/nsswitch.conf /etc/resolv.conf; do
    printf '%s\n' "$(readlink -f "$path")"
    stat -Lc '%d:%i:%u:%g:%a' "$path"
    sha256sum "$path"
  done
}
# Snapshot before package provisioning and before any Lab mounts.
host_before=$(host_snapshot)
# Packages prepared on the host ONLY if absent. dnsmasq-base has no
# system service; never install the dnsmasq service package.
missing=()
for pair in ip:iproute2 ss:iproute2 ping:iputils-ping python3:python3 curl:curl dig:bind9-dnsutils dnsmasq:dnsmasq-base nano:nano; do
  command -v "${pair%%:*}" >/dev/null 2>&1 || missing+=("${pair#*:}")
done
if (("${#missing[@]}")); then
  command -v apt-get >/dev/null || fail 'Pflichtwerkzeuge fehlen.'
  log=$(mktemp /tmp/labforge-0208-apt.XXXXXX)
  if ! timeout --kill-after=5s 90s env DEBIAN_FRONTEND=noninteractive bash -c '
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 update &&
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 -y --no-install-recommends install "$@"
  ' bash "${missing[@]}" >"$log" 2>&1; then
    echo "Paketprotokoll: $log" >&2
    fail 'Werkzeuge konnten nicht innerhalb des Zeitlimits bereitgestellt werden.'
  fi
  rm -f -- "$log"
fi
for tool in /usr/sbin/ip /usr/bin/ss /usr/bin/ping /usr/bin/python3 /usr/bin/curl /usr/bin/dig /usr/sbin/dnsmasq /usr/bin/nano /usr/bin/getent /usr/sbin/runuser /usr/bin/env /usr/sbin/nologin /usr/bin/timeout; do
  [[ -x "$tool" ]] || fail "Werkzeug nicht vorhanden: $tool"
done
/usr/bin/python3 -I -c 'import os,signal; assert hasattr(os,"pidfd_open") and hasattr(signal,"pidfd_send_signal"); fd=os.pidfd_open(os.getpid()); os.close(fd)' || fail 'PID-sichere Dienstverwaltung wird nicht unterstuetzt.'
for tool in useradd userdel install timeout nohup sysctl stat id flock sha256sum readlink; do
  command -v "$tool" >/dev/null || fail "Werkzeug fehlt: $tool"
done
# ip netns exec binds the per-namespace files in a private mount namespace.
# An absent/dangling destination or host-side NSS cache must fail closed.
for path in /etc/hosts /etc/nsswitch.conf /etc/resolv.conf; do
  [[ -f "$path" && -r "$path" ]] || fail "Mount-Ziel nicht lesbar: $path"
done
if [[ -S /run/nscd/socket || -S /var/run/nscd/socket ]]; then
  fail 'Aktiver Host-NSS-Cache. Keine isolierte Aufloesung garantiert.'
fi
[[ "$(host_snapshot)" == "$host_before" ]] || fail 'Host-Konfiguration hat sich bei der Paketvorbereitung geaendert.'
as_user() {
  timeout --kill-after=1s 6s /usr/sbin/ip netns exec "$station" /usr/sbin/runuser -u "$lab_user" -- \
    /usr/bin/env -i HOME="$lab_home" PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C "$@"
}
probe_http() {
  as_user /usr/bin/curl -q --noproxy '*' --connect-timeout 2 --max-time 3 \
    --silent --show-error --max-filesize 4096 --write-out '%{http_code} %{remote_ip}' -- "$1"
}
probe_dns() {
  as_user /usr/bin/dig -r @10.26.2.20 "$1" A +time=1 +tries=1 +short "${@:2}"
}
check_ready() {
  local ns expected actual
  ready_stage="Konten und Netzwerk-Namespaces"
  [[ $(id -u "$lab_user") != 0 && $(id -u "$svc_user") != 0 && $(id -u "$lab_user") != "$(id -u "$svc_user")" ]] || return 1
  for ns in "$station" "$gateway" "$relay"; do [[ -e "/run/netns/$ns" ]] || return 1; done
  ready_stage="Mount-Isolation und Berechtigungen"
  as_user /usr/bin/python3 -I "$state/programs/context.py" || return 1
  ready_stage="Route und Listener"
  as_user /usr/bin/python3 -I - <<'PYROUTE' || return 1
import json, subprocess
def run(*a): return subprocess.check_output(a, text=True, timeout=3)
route=json.loads(run("/usr/sbin/ip","-j","-4","route","get","10.26.2.26"))[0]
if (route.get("dev"),route.get("gateway"),route.get("prefsrc")) != ("dach0","10.26.1.1","10.26.1.10"):
    raise SystemExit(1)
rows=run("/usr/bin/ss","-H","-4","-ltn").splitlines()
if not any(x.split()[3]=="127.0.0.1:4272" for x in rows if len(x.split())>=5):
    raise SystemExit(1)
PYROUTE
  ready_stage="DNS UDP und TCP"
  [[ $(probe_dns hafenrelais.example) == 10.26.2.20 ]] || return 1
  for name in status.xebico.example xebico.example; do
    [[ $(probe_dns "$name") == 10.26.2.26 && $(probe_dns "$name" +tcp) == 10.26.2.26 ]] || return 1
  done
  [[ $(as_user /usr/bin/getent hosts status.xebico.example | awk '{print $1}') == 10.26.2.26 ]] || return 1
  actual=$(as_user /usr/bin/getent hosts xebico.example | awk '{print $1}') || return 1
  [[ "$actual" == 10.26.2.20 || "$actual" == 10.26.2.26 ]] || return 1
  # The DNS-only name proves actual NSS fallback works in this environment.
  [[ $(as_user /usr/bin/getent hosts hafenrelais.example | awk '{print $1}') == 10.26.2.20 ]] || return 1
  ready_stage="HTTP-Anwendung und Kontrolladresse"
  expected=$'XEBICO // LEITUNG BEREIT\n200 10.26.2.26'
  actual=$(probe_http http://10.26.2.26:4282/status) || return 1
  [[ "$actual" == "$expected" ]] || return 1
  local code=0
  probe_http http://10.26.2.20:4282/status >/dev/null 2>&1 || code=$?
  [[ $code == 7 ]] || return 1
}
if [[ -f "$state/ready" ]]; then
  [[ $(<"$state/ready") == "$version" ]] || fail 'Andere Setup-Version. Starte eine frische Sitzung.'
  check_ready || fail "Vorbereitung nicht mehr bereit: ${ready_stage:-unbekannt}. Starte eine frische Sitzung."
  [[ "$(host_snapshot)" == "$host_before" ]] || fail 'Host-Konfiguration hat sich geaendert.'
  publish_terminal
  status_write ready
  exit 0
fi
# Do not take over pre-existing resources.
for account in "$lab_user" "$svc_user"; do
  if getent passwd "$account" >/dev/null || getent group "$account" >/dev/null; then
    fail "Vorgesehenes Konto ist bereits vorhanden: $account."
  fi
done
for path in "$lab_home" "$state" "$config"; do
  [[ ! -e "$path" && ! -L "$path" ]] || fail "Pfad bereits vorhanden: $path"
done
for ns in "$station" "$gateway" "$relay"; do
  [[ ! -e "/run/netns/$ns" ]] || fail "Namespace bereits vorhanden: $ns"
done

for ns in "$station" "$gateway" "$relay"; do
  ip netns add "$ns"
  created_ns+=("$ns")
  ip -n "$ns" link set lo up
done
# Same IPv4 topology as 02.05, no veth/NAT to the host.
ip link add dach0 netns "$station" type veth peer name nacht0 netns "$gateway"
ip link add hafen0 netns "$gateway" type veth peer name relais0 netns "$relay"
ip -n "$station" address add 10.26.1.10/24 dev dach0
ip -n "$station" link set dach0 up
ip -n "$gateway" address add 10.26.1.1/24 dev nacht0
ip -n "$gateway" address add 10.26.2.1/24 dev hafen0
ip -n "$gateway" link set nacht0 up
ip -n "$gateway" link set hafen0 up
ip -n "$relay" address add 10.26.2.20/24 dev relais0
ip -n "$relay" address add 10.26.2.26/24 dev relais0
ip -n "$relay" link set relais0 up
ip -n "$station" route add default via 10.26.1.1 dev dach0
ip -n "$relay" route add 10.26.1.0/24 via 10.26.2.1 dev relais0
ip netns exec "$gateway" sysctl -qw net.ipv4.ip_forward=1
for ns in "$station" "$relay"; do
  ip netns exec "$ns" sysctl -qw 'net.ipv4.ping_group_range=0 2147483647'
done

install -d -m 0755 "$state"
created_state=1
install -d -m 0755 "$state/programs" "$state/bin"
useradd -m -U -d "$lab_home" -s /bin/bash "$lab_user"
created_lab=1
useradd -r -M -U -d /nonexistent -s /usr/sbin/nologin "$svc_user"
created_svc=1
if id -nG "$lab_user" | tr ' ' '\n' | grep -Eq '^(sudo|wheel|root)$'; then
  fail 'Teilnehmer besitzt unerwuenschte Administratorgruppe.'
fi
if command -v sudo >/dev/null && runuser -u "$lab_user" -- sudo -n -l >/dev/null 2>&1; then
  fail 'Teilnehmer besitzt unerwuenschte sudo-Berechtigung.'
fi
install -d -m 0755 "$workdir" "$workdir/archiv"
install -d -o "$lab_user" -g "$lab_user" -m 0700 "$workdir/dienste" "$workdir/protokolle" "$workdir/laufzeit"
# Store in root-owned directories. Only the isolated hosts file is writable.
install -d -m 0755 "$config"
created_config=1
cat > "$config/hosts" <<'HOSTS'
127.0.0.1 localhost
10.26.1.10 nachtstation

# Lokale Stationszuordnungen
10.26.2.26 status.xebico.example
10.26.2.20 xebico.example
HOSTS
chown root:"$lab_user" "$config/hosts"
chmod 0664 "$config/hosts"
# Preserve the non-host databases from the host, replace only hosts:.
awk '!/^[[:space:]]*hosts[[:space:]]*:/' /etc/nsswitch.conf > "$config/nsswitch.conf"
printf '\nhosts: files dns\n' >> "$config/nsswitch.conf"
cat > "$config/resolv.conf" <<'RESOLV'
nameserver 10.26.2.20
options timeout:1 attempts:1
RESOLV
chmod 0644 "$config/nsswitch.conf" "$config/resolv.conf"
# Immutable reference copies for protected configuration comparison.
install -m 0644 "$config/nsswitch.conf" "$state/nsswitch.expected"
install -m 0644 "$config/resolv.conf" "$state/resolv.expected"
# Host file inode identity: compare with participant view; no host edits.
for name in hosts nsswitch.conf resolv.conf; do
  stat -Lc '%d:%i' "/etc/$name"
done > "$state/host-inodes"
chmod 0644 "$state/host-inodes"

cat > "$workdir/uebergabe.txt" <<'TEXT'
NACHTSTATION // UEBERGABE

Leitung Zwei: TCP-Empfaenger unveraendert (127.0.0.1:4272).
Letzte Uebertragung unvollstaendig. Die aktuelle Zuordnung und
der Betriebszustand der Dienste muessen untersucht werden.

HTTP-Gegenstelle: 10.26.2.26:4282
Statusname: status.xebico.example
Nachrichtenname: xebico.example
DNS-Server: 10.26.2.20

Stoerungsmeldung: Pruefdienst und Nachtzentrale liefern keine
vollstaendige Status- und Nachrichtenantwort.
Letzter Uebertragungsvermerk: ABSCHLUSSPROTOKOLL AUSSTEHEND.
Den Vorfallbericht H-26 nicht an die Gegenstelle uebermitteln.
Wartungsanleitung: wartungsanleitung.txt
TEXT
cat > "$workdir/stationsregister.txt" <<'TEXT'
NACHTSTATION // STATIONSREGISTER

Referenz: H-26
Gegenstelle: xebico.example
Adresse: 10.26.2.26

Zugeordneter Telegraphist: John Morgan

Siehe archivierten Vorfallbericht:
archiv/vorfall-H-26.txt
TEXT
cat > "$workdir/archiv/vorfall-H-26.txt" <<'TEXT'
NACHTSTATION // PERSONALARCHIV

Name: John Morgan
Funktion: Telegraphist
Registerreferenz: H-26

Vorfall: Vor vier Tagen.
Tod aerztlich bestaetigt.

Der Personalbestand wurde entsprechend
berichtigt.

Morgan ist nicht laenger im Dienstregister
der Station zu fuehren.
TEXT
chmod 0644 "$workdir/uebergabe.txt" "$workdir/stationsregister.txt" "$workdir/archiv/vorfall-H-26.txt"
cat > "$workdir/wartungsanleitung.txt" <<'TEXT'
NACHTSTATION // WARTUNGSANLEITUNG

Die beiden lokalen HTTP-Dienste nutzen dasselbe Programm.
Pruefdienst:   127.0.0.1:4280/status
Nachtzentrale: 127.0.0.1:4281/status und /nachricht

Beide beziehen Daten von der vorgesehenen HTTP-Gegenstelle:
UPSTREAM_HOST=xebico.example
UPSTREAM_PORT=4282

Die Konfigurationsdateien liegen unter dienste/:
pruefdienst.conf, nachtzentrale.conf
Die Betriebsprotokolle liegen unter protokolle/:
pruefdienst.log, nachtzentrale.log

dienstctl NAME status | start | stop | restart | check-config
Dieses lokale Lab-Werkzeug verwaltet nur die beiden genannten
Teilnehmerprozesse. Es ist kein systemctl-Ersatz fuer den Rechner.

Eine gueltige Konfiguration benoetigt genau UPSTREAM_HOST und
UPSTREAM_PORT. '#' kennzeichnet einen Kommentar.
Als Ports sind 4282 (Soll) und 4283 (Kontrollport) im Lab zugelassen.
Die Validierung prueft die Datei, aber nicht die Erreichbarkeit.
Die Anwendung liest die Konfiguration beim Start.

Nur die isolierte /etc/hosts und die Dateien in dienste/
duerfen berichtigt werden. Leitung Zwei, DNS-Server,
nsswitch.conf, resolv.conf und Netzwerk bleiben unveraendert.
TEXT
cat > "$workdir/dienste/pruefdienst.conf" <<'CONF'
# Pruefdienst
UPSTREAM_HOST=xebico.example
UPSTREAM_PORT=4282
CONF
cat > "$workdir/dienste/nachtzentrale.conf" <<'CONF'
# Nachtzentrale
UPSTREAM_HOST=xebico.example
UPSTREAM_PORT=4283
CONF
chown "$lab_user:$lab_user" "$workdir/dienste/"*.conf
chmod 0644 "$workdir/dienste/"*.conf "$workdir/wartungsanleitung.txt"


# Context is evaluated in the real participant namespace, before the shell
# opens and whenever CHECK runs. No privileged participant helper.
cat > "$state/programs/context.py" <<'CONTEXT'
"""Read-only isolation guard."""
import os
from pathlib import Path
import pwd
import sys

STATE = Path("/var/lib/labforge-0208")
CONFIG = Path("/etc/netns/lf0208-nacht")

def identity(path):
    s = path.stat()
    return f"{s.st_dev}:{s.st_ino}"

def inspect_context():
    if os.getuid() != pwd.getpwnam("telegrafist").pw_uid or os.getuid() == 0:
        raise ValueError("Falscher Teilnehmerbenutzer.")
    if identity(Path("/proc/self/ns/net")) != identity(Path("/run/netns/lf0208-nacht")):
        raise ValueError("Falscher Netzwerk-Namespace.")
    original = (STATE / "host-inodes").read_text().splitlines()
    for i, name in enumerate(("hosts", "nsswitch.conf", "resolv.conf")):
        view = Path("/etc") / name
        source = CONFIG / name
        if identity(view) != identity(source) or identity(view) == original[i]:
            raise ValueError(f"{name}: Lab-Mount fehlt oder zeigt auf den Host.")
    path = Path("/etc/hosts")
    st = path.stat()
    if not os.access(path, os.W_OK) or st.st_uid != 0 or st.st_gid != pwd.getpwnam("telegrafist").pw_gid or st.st_mode & 0o777 != 0o664:
        raise ValueError("Isolierte Hosts-Datei hat falsche Berechtigungen.")
    for name in ("nsswitch", "resolv"):
        path = Path("/etc") / (name + ".conf")
        if os.access(path, os.W_OK) or path.read_bytes() != (STATE / (name + ".expected")).read_bytes():
            raise ValueError(f"{name}.conf ist veraendert oder ungeschuetzt.")
    if os.access(CONFIG, os.W_OK) or os.access(STATE / "programs", os.W_OK) or os.access(STATE / "bin", os.W_OK):
        raise ValueError("Lab-Verzeichnisse sind ungeschuetzt.")
    if os.access(STATE, os.W_OK):
        raise ValueError("Lab-Status ist ungeschuetzt.")
    if Path("/run/nscd/socket").exists() or Path("/var/run/nscd/socket").exists():
        raise ValueError("Host-NSS-Cache vorhanden.")

def main():
    try:
        inspect_context()
    except (OSError, ValueError, KeyError, IndexError) as exc:
        print(f"Technischer Prueffehler: {exc}", file=sys.stderr)
        return 1
    return 0

if __name__ == "__main__":
    sys.exit(main())
CONTEXT

cat > "$state/programs/dienst.py" <<'DIENSTPY'
"""Small LabForge process manager and actual HTTP forwarding application.
Not systemd. Runs only as telegrafist inside the prepared lab context.
"""
import contextlib
import datetime
import fcntl
import http.client
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import signal
import subprocess
import socket
import sys
import tempfile
import time

ROOT = Path("/home/telegrafist/nachtstation")
PROGRAM = Path(__file__).resolve()
PYTHON = "/usr/bin/python3"
BIND = "127.0.0.1"
PORTS = {"pruefdienst": 4280, "nachtzentrale": 4281}
UPSTREAM = "xebico.example"
STATUS = "XEBICO // LEITUNG BEREIT\n"
# Only used to constrain the proxy; its actual peer is selected by NSS.
LAB_PEERS = {"10.26.2.20", "10.26.2.26"}
ALLOWED = {"/status", "/nachricht"}

class LabError(Exception):
    pass

def config_path(name):
    return ROOT / "dienste" / (name + ".conf")

def log_path(name):
    return ROOT / "protokolle" / (name + ".log")

def runtime(name, suffix):
    return ROOT / "laufzeit" / (name + suffix)

def log(text):
    print(f"[{datetime.datetime.now().astimezone().isoformat(timespec='seconds')}] {text}", flush=True)

def read_config(name):
    with config_path(name).open(encoding="utf-8") as f:
        text = f.read(8193)
    if len(text) > 8192:
        raise LabError("Konfigurationsdatei zu gross.")
    values = {}
    for line in text.splitlines():
        line = line.partition("#")[0].strip()
        if not line:
            continue
        key, sep, value = line.partition("=")
        key, value = key.strip(), value.strip()
        if not sep or key not in {"UPSTREAM_HOST", "UPSTREAM_PORT"} or key in values:
            raise LabError(f"Ungueltige oder doppelte Einstellung: {line[:100]}")
        values[key] = value
    if set(values) != {"UPSTREAM_HOST", "UPSTREAM_PORT"}:
        raise LabError("UPSTREAM_HOST und UPSTREAM_PORT muessen angegeben sein.")
    if values["UPSTREAM_HOST"] != UPSTREAM:
        raise LabError("UPSTREAM_HOST muss im Lab xebico.example sein.")
    value = values["UPSTREAM_PORT"]
    if not value.isascii() or not value.isdecimal() or len(value) > 5:
        raise LabError("UPSTREAM_PORT muss eine Zahl sein.")
    port = int(value)
    if not 1 <= port <= 65535:
        raise LabError("UPSTREAM_PORT muss zwischen 1 und 65535 liegen.")
    # Only the two explicitly assigned lab endpoints may be contacted.
    if port not in (4282, 4283):
        raise LabError("Im Lab sind nur die Gegenstellenports 4282 und 4283 freigegeben.")
    return UPSTREAM, port

def atomic_json(path, value):
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=".tmp-")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(value, f)
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)

def read_json(path):
    try:
        with path.open(encoding="utf-8") as f:
            return json.loads(f.read(4096))
    except (OSError, ValueError):
        return None

def expected_cmd(name):
    return [PYTHON, "-I", str(PROGRAM), "serve", name]

def inspect_pid(pid, name):
    """Return real process starttime if PID belongs to this exact lab service."""
    if type(pid) is not int or pid <= 1:
        return None
    proc = Path("/proc") / str(pid)
    try:
        stat = (proc / "stat").read_text()
        fields = stat.rsplit(")", 1)[1].split()
        if fields[0] in {"Z", "X"} or proc.stat().st_uid != os.getuid():
            return None
        if not os.path.samestat((proc / "ns/net").stat(), Path("/proc/self/ns/net").stat()):
            return None
        # ip netns exec creates a new mount namespace for each invocation.
        # Compare the actual lab resolver views, not mount namespace IDs.
        for filename in ("hosts", "nsswitch.conf", "resolv.conf"):
            if not os.path.samestat((proc / "root/etc" / filename).stat(),
                                    (Path("/etc") / filename).stat()):
                return None
        cmd = (proc / "cmdline").read_bytes().rstrip(b"\0").split(b"\0")
        if cmd != [os.fsencode(x) for x in expected_cmd(name)]:
            return None
        if not os.path.samestat((proc / "exe").stat(), Path(PYTHON).stat()):
            return None
        return fields[19]
    except (OSError, IndexError, ValueError):
        return None

def active_pid(name):
    data = read_json(runtime(name, ".pid.json"))
    if not isinstance(data, dict):
        return None
    pid = data.get("pid")
    stamp = inspect_pid(pid, name)
    return pid if stamp is not None and stamp == data.get("starttime") else None

@contextlib.contextmanager
def locked(name):
    with runtime(name, ".lock").open("a") as f:
        try:
            fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            raise LabError("Eine andere Dienstaktion laeuft bereits.")
        yield

def local_health(name):
    conn = http.client.HTTPConnection(BIND, PORTS[name], timeout=0.25)
    try:
        conn.request("GET", "/health")
        response = conn.getresponse()
        return response.status == 200 and response.read(256) == (name + "\n").encode()
    except (OSError, http.client.HTTPException):
        return False
    finally:
        conn.close()

def start(name):
    if active_pid(name):
        print(f"{name}: bereits aktiv.")
        return 0
    with log_path(name).open("a", encoding="utf-8") as out:
        child = subprocess.Popen(expected_cmd(name), stdin=subprocess.DEVNULL,
                                 stdout=out, stderr=out, start_new_session=True,
                                 close_fds=True)
    deadline = time.monotonic() + 4
    while time.monotonic() < deadline:
        code = child.poll()
        if code is not None:
            atomic_json(runtime(name, ".last.json"), {"result": "failed", "exit": code})
            print(f"{name}: Start fehlgeschlagen (Exit {code}). Lies {log_path(name).name}.")
            return 1
        stamp = inspect_pid(child.pid, name)
        if stamp is not None and local_health(name) and child.poll() is None:
            atomic_json(runtime(name, ".pid.json"), {"pid": child.pid, "starttime": stamp})
            atomic_json(runtime(name, ".last.json"), {"result": "started"})
            print(f"{name}: gestartet (PID {child.pid}).")
            return 0
        time.sleep(0.08)
    # Popen identifies our child, not an arbitrary PID from a file.
    if child.poll() is None:
        child.terminate()
        try:
            child.wait(timeout=1)
        except subprocess.TimeoutExpired:
            child.kill()
            child.wait(timeout=1)
    atomic_json(runtime(name, ".last.json"), {"result": "failed", "exit": child.returncode})
    print(f"{name}: kein bereiter Listener innerhalb des Zeitlimits.")
    return 1

def stop(name):
    pid = active_pid(name)
    if pid is None:
        return
    data = read_json(runtime(name, ".pid.json"))
    # pidfd avoids signalling a different process after PID reuse.
    try:
        fd = os.pidfd_open(pid)
    except ProcessLookupError:
        return
    try:
        if not isinstance(data, dict) or inspect_pid(pid, name) != data.get("starttime"):
            raise LabError("Prozessidentitaet nicht bestaetigt. Kein Signal gesendet.")
        try:
            signal.pidfd_send_signal(fd, signal.SIGTERM)
        except ProcessLookupError:
            return
        deadline = time.monotonic() + 3
        while time.monotonic() < deadline:
            if active_pid(name) is None:
                break
            time.sleep(0.05)
        else:
            raise LabError("Dienst beendet sich nicht rechtzeitig. Kursleitung informieren.")
    finally:
        os.close(fd)
    runtime(name, ".pid.json").unlink(missing_ok=True)
    atomic_json(runtime(name, ".last.json"), {"result": "stopped"})

def show_status(name):
    pid = active_pid(name)
    print(f"Dienst: {name}")
    if pid is not None:
        print(f"Prozess: aktiv (PID {pid})")
        print("Hinweis: Ein aktiver Prozess beweist noch keine funktionierende Weiterleitung.")
    else:
        print("Prozess: nicht aktiv")
        last = read_json(runtime(name, ".last.json"))
        if isinstance(last, dict):
            if last.get("result") == "failed":
                print(f"Letzter Startversuch: fehlgeschlagen (Exit {last.get('exit')})")
            elif last.get("result") == "stopped":
                print("Letzte Aktion: kontrolliert gestoppt")
            elif last.get("result") == "started":
                print("Letzter Start war erfolgreich; Prozess ist nicht mehr aktiv.")
    return 0

class Server(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True
    def get_request(self):
        conn, peer = super().get_request()
        conn.settimeout(3)
        return conn, peer

class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, fmt, *args):
        # Actual failures/startup are explicitly logged below.
        pass
    def send_text(self, status, body):
        self.close_connection = True
        self.send_response(status)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Connection", "close")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)
    def do_GET(self):
        name = self.server.role
        if self.path == "/health":
            self.send_text(200, (name + "\n").encode())
            return
        if self.path not in ALLOWED or (name == "pruefdienst" and self.path != "/status"):
            self.send_text(404, b"RESSOURCE NICHT GEFUNDEN\n")
            return
        host, port = self.server.upstream
        conn = None
        try:
            peers = {row[4][0] for row in socket.getaddrinfo(host, port, socket.AF_INET, socket.SOCK_STREAM)}
            if len(peers) != 1 or not peers <= LAB_PEERS:
                raise LabError("Namensaufloesung verweist nicht eindeutig auf ein Lab-Ziel.")
            peer = next(iter(peers))
            conn = http.client.HTTPConnection(peer, port, timeout=1.5)
            conn.request("GET", self.path, headers={"Host": f"{host}:{port}"})
            response = conn.getresponse()
            body = response.read(4097)
            if response.status != 200 or len(body) > 4096:
                raise LabError(f"Unerwartete Gegenstellenantwort: HTTP {response.status}")
        except (OSError, http.client.HTTPException, LabError) as exc:
            log(f"ERROR: {name}: Abruf http://{host}:{port}{self.path} fehlgeschlagen: {exc}")
            self.send_text(502, b"NACHTSTATION // GEGENSTELLE NICHT ERREICHT\n")
        else:
            self.send_text(200, body)
        finally:
            if conn is not None:
                conn.close()
    def do_POST(self):
        self.send_text(405, b"METHODE NICHT ERLAUBT\n")

def serve(name):
    # Config is loaded once at startup, not re-read per request.
    upstream = read_config(name)
    with Server((BIND, PORTS[name]), Handler) as server:
        server.role, server.upstream = name, upstream
        log(f"INFO: {name} lauscht auf {BIND}:{PORTS[name]}; Gegenstelle {upstream[0]}:{upstream[1]}")
        server.serve_forever()

def main():
    # Protected script and same participant namespace as the existing chapter.
    sys.path.insert(0, str(PROGRAM.parent))
    from context import inspect_context
    try:
        inspect_context()
        args = sys.argv[1:]
        if len(args) == 2 and args[0] == "serve" and args[1] in PORTS:
            serve(args[1])
            return 0
        if len(args) != 2 or args[0] not in PORTS:
            raise LabError("Aufruf: dienstctl NAME status|start|stop|restart|check-config")
        name, action = args
        if action == "status":
            return show_status(name)
        if action == "check-config":
            read_config(name)
            print("Konfiguration gueltig. Die Erreichbarkeit wurde nicht geprueft.")
            return 0
        with locked(name):
            if action == "start":
                return start(name)
            if action == "stop":
                stop(name)
                return 0
            if action == "restart":
                read_config(name)  # Do not stop a running service for invalid config.
                stop(name)
                return start(name)
        raise LabError("Unbekannte Aktion.")
    except (OSError, ValueError, LabError) as exc:
        log(f"ERROR: {exc}")
        return 1

if __name__ == "__main__":
    sys.exit(main())
DIENSTPY
cat > "$state/programs/check.py" <<'CHECKPY'
"""Read-only assessment; report symptoms without printing the final telegram."""
from pathlib import Path
import ipaddress
import json
import re
import subprocess
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from context import inspect_context
import dienst

class AssessmentError(Exception):
    pass

TARGET = "10.26.2.26"
STATION = "10.26.1.10"
NAMES = ("status.xebico.example", "xebico.example")
FINAL = ("XEBICO // ABSCHLUSSPROTOKOLL\n\nOBJEKT: SOL-III\nBEZEICHNUNG: XEBICO\n\n"
         "KONTAKTSTELLE: NACHTSTATION\nKONTAKTADRESSE: 10.26.1.10\n\n"
         "EMPFANG BESTAETIGT.\nKONTAKT HERGESTELLT.\n\nDIE LEITUNG WIRD NICHT MEHR BENOETIGT.\n")

def run(*args):
    return subprocess.run(args, text=True, capture_output=True, timeout=5)

def http(url, peer, expected):
    result = run("/usr/bin/curl", "-q", "--noproxy", "*", "--connect-timeout", "2",
                 "--max-time", "3", "--max-filesize", "4096", "--silent", "--show-error",
                 "--write-out", "%{http_code} %{remote_ip}", "--", url)
    return result.returncode == 0 and result.stdout == expected + "200 " + peer

def check_hosts(text):
    """Allow correct aliases, comments, whitespace or removing either override."""
    if len(text) > 65536:
        raise AssessmentError("Hosts-Datei unerwartet gross.")
    permitted = {"localhost": "127.0.0.1", "nachtstation": STATION,
                 **dict.fromkeys(NAMES, TARGET)}
    seen = {}
    for line in text.splitlines():
        fields = line.partition("#")[0].split()
        if not fields:
            continue
        if len(fields) < 2:
            raise AssessmentError("Unvollstaendige Hosts-Zeile. Pruefe /etc/hosts.")
        addr, *names = fields
        try:
            addr = str(ipaddress.IPv4Address(addr))
        except ValueError as exc:
            raise AssessmentError("Ungueltige Lab-IPv4-Adresse in /etc/hosts.") from exc
        for name in names:
            name = name.lower()
            if name not in permitted or permitted[name] != addr:
                raise AssessmentError(f"Namenszuordnung fuer {name} stimmt nicht. Vergleiche DNS und Hosts-Datei.")
            seen.setdefault(name, set()).add(addr)
    for name in ("localhost", "nachtstation"):
        if seen.get(name) != {permitted[name]}:
            raise AssessmentError(f"Urspruengliche Hosts-Zuordnung fuer {name} fehlt.")

def check_route():
    result = run("/usr/sbin/ip", "-j", "-4", "route", "get", TARGET)
    if result.returncode:
        raise AssessmentError("Netzwerkweg fehlt. Pruefe den Lab-Kontext; Kursleitung informieren.")
    routes = json.loads(result.stdout)
    if len(routes) != 1 or tuple(routes[0].get(x) for x in ("dev", "gateway", "prefsrc")) != ("dach0", "10.26.1.1", STATION):
        raise AssessmentError("Netzwerkidentitaet oder vorgesehener Weg fehlt. Kursleitung informieren.")
    result = run("/usr/bin/ping", "-n", "-c", "1", "-W", "1", TARGET)
    if result.returncode:
        raise AssessmentError("Gegenstelle antwortet nicht auf ICMP im Lab. Kursleitung informieren.")

def check_dns():
    for name in NAMES:
        for extra in ((), ("+tcp",)):
            result = run("/usr/bin/dig", "-r", "@10.26.2.20", name, "A", "+time=1", "+tries=1", "+short", *extra)
            if result.returncode or result.stdout.split() != [TARGET]:
                raise AssessmentError("DNS-Dienst nicht wie vorgesehen. Kursleitung informieren.")

def check_names():
    with open("/etc/hosts", encoding="utf-8") as f:
        check_hosts(f.read(65537))
    for name in NAMES:
        result = run("/usr/bin/getent", "ahostsv4", name)
        addresses = {line.split()[0] for line in result.stdout.splitlines() if line.split()}
        if result.returncode or addresses != {TARGET}:
            raise AssessmentError(f"Namensaufloesung fuer {name} stimmt nicht. Vergleiche dig und getent hosts.")
    if not http("http://status.xebico.example:4282/status", TARGET, dienst.STATUS):
        raise AssessmentError("Statusname liefert nicht die erwartete HTTP-Antwort.")
    if not http("http://xebico.example:4282/status", TARGET, dienst.STATUS):
        raise AssessmentError("Nachrichtenname liefert nicht die erwartete HTTP-Antwort.")

def listeners():
    rows = run("/usr/bin/ss", "-H", "-4", "-ltnp")
    if rows.returncode:
        raise AssessmentError("Listener konnten nicht gelesen werden.")
    return [line.split() for line in rows.stdout.splitlines()]

def check_receiver(lines):
    if not any(len(line) >= 5 and line[3] == "127.0.0.1:4272" for line in lines):
        raise AssessmentError("Leitung Zwei fehlt. Kursleitung informieren.")

def check_service(name, label, port, lines):
    try:
        config = dienst.read_config(name)
    except (OSError, ValueError, dienst.LabError) as exc:
        raise AssessmentError(f"Konfiguration {label} ungueltig: {exc}") from exc
    if config != ("xebico.example", 4282):
        raise AssessmentError(f"Ziel {label} stimmt nicht. Vergleiche Betriebsprotokoll und Wartungsanleitung.")
    pid = dienst.active_pid(name)
    if pid is None:
        raise AssessmentError(f"{label} nicht aktiv. Pruefe Dienststatus und Betriebsprotokoll.")
    if not any(len(line) >= 5 and line[3] == f"127.0.0.1:{port}" and
               re.search(rf"pid={pid},", " ".join(line[5:])) for line in lines):
        raise AssessmentError(f"{label} lauscht nicht wie vorgesehen. Pruefe ss -ltnp.")
    if not http(f"http://127.0.0.1:{port}/status", "127.0.0.1", dienst.STATUS):
        raise AssessmentError(f"{label} liefert keinen erfolgreichen Status. Pruefe Namensaufloesung, angewendete Konfiguration und Log.")

def assess(report=None):
    if report is None:
        report = lambda _text: None
    check_route()
    check_dns()
    if not http("http://10.26.2.26:4282/status", TARGET, dienst.STATUS):
        raise AssessmentError("Direkte Gegenstelle nicht erreichbar. Kursleitung informieren.")
    report("[OK] Netzwerkweg, DNS und direkte HTTP-Gegenstelle")
    check_names()
    report("[OK] Namensaufloesung und HTTP-Zugriff ueber beide Namen")
    lines = listeners()
    check_receiver(lines)
    report("[OK] Leitung Zwei")
    check_service("pruefdienst", "Pruefdienst", 4280, lines)
    report("[OK] Pruefdienst")
    check_service("nachtzentrale", "Nachtzentrale", 4281, lines)
    report("[OK] Nachtzentrale")
    if not http("http://127.0.0.1:4281/nachricht", "127.0.0.1", FINAL):
        raise AssessmentError("Nachrichtenabruf ueber die Nachtzentrale fehlgeschlagen. Pruefe den Dienst und die Antwort.")
    report("[OK] Vollstaendiger Nachrichtenabruf")

def main():
    try:
        inspect_context()
        assess(print)
    except AssessmentError as exc:
        print(f"CHECK noch nicht bestanden: {exc}")
        return 1
    except (OSError, ValueError, subprocess.SubprocessError) as exc:
        print(f"Technischer Prueffehler: {exc}", file=sys.stderr)
        return 1
    print("CHECK bestanden: Netzwerk, Namensaufloesung, Leitung Zwei, beide Dienste und Nachrichtenabruf funktionsfaehig.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
CHECKPY
cat > "$state/bin/dienstctl" <<'CTL'
#!/usr/bin/env bash
exec /usr/bin/python3 -I /var/lib/labforge-0208/programs/dienst.py "$@"
CTL
chmod 0755 "$state/bin/dienstctl"

cat > "$state/programs/xebico-server.py" <<'HTTPPY'
"""Read-only HTTP application. Status remains identical to 02.05."""
import argparse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

STATUS = "XEBICO // LEITUNG BEREIT\n"
REGISTER = "XEBICO // REGISTER\n\nSTATIONSREFERENZ: H-26\nPERSONALREFERENZ: JOHN MORGAN\n"
def final_message(peer):
    return ("XEBICO // ABSCHLUSSPROTOKOLL\n\nOBJEKT: SOL-III\nBEZEICHNUNG: XEBICO\n\n"
            f"KONTAKTSTELLE: NACHTSTATION\nKONTAKTADRESSE: {peer}\n\n"
            "EMPFANG BESTAETIGT.\nKONTAKT HERGESTELLT.\n\nDIE LEITUNG WIRD NICHT MEHR BENOETIGT.\n")

RESPONSES = {"/status": STATUS, "/register": REGISTER, "/nachricht": None}

class Server(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True
    def get_request(self):
        conn, peer = super().get_request()
        conn.settimeout(3)
        return conn, peer

class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    server_version = "Xebico-Lab/1.0"
    sys_version = ""

    def log_message(self, fmt, *args):
        pass

    def send_text(self, status, text, allow=None):
        data = text.encode("utf-8")
        self.close_connection = True
        self.send_response(status)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Connection", "close")
        self.send_header("Cache-Control", "no-store")
        if allow:
            self.send_header("Allow", allow)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    def dispatch(self):
        if self.path not in RESPONSES:
            self.send_text(404, "RESSOURCE NICHT GEFUNDEN\n")
        elif self.command != "GET":
            self.send_text(405, "METHODE NICHT ERLAUBT\n", "GET")
        else:
            body = final_message(self.client_address[0]) if self.path == "/nachricht" else RESPONSES[self.path]
            self.send_text(200, body)

    do_GET = do_POST = do_HEAD = do_PUT = do_PATCH = do_DELETE = do_OPTIONS = dispatch

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--bind", required=True)
    parser.add_argument("--port", type=int, required=True)
    args = parser.parse_args()
    with Server((args.bind, args.port), Handler) as server:
        server.serve_forever()

if __name__ == "__main__":
    main()
HTTPPY

cat > "$state/programs/leitung-zwei.py" <<'RECEIVER'
import os
import socket
import threading

def tcp_listener(address, port):
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    sock.bind((address, port))
    sock.listen(8)
    return sock

def receive(conn):
    with conn:
        while conn.recv(4096):
            pass

def serve_tcp(sock):
    with sock:
        while True:
            conn, _ = sock.accept()
            threading.Thread(target=receive, args=(conn,), daemon=True).start()

def serve_udp(sock):
    with sock:
        while True:
            sock.recvfrom(4096)

def main():
    name = os.path.basename(__file__)
    if name == "archivdienst.py":
        serve_tcp(tcp_listener("10.26.1.10", 4101))
    elif name == "stationsdienst.py":
        tcp = tcp_listener("127.0.0.1", 4102)
        udp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        udp.bind(("10.26.1.10", 4101))
        threading.Thread(target=serve_udp, args=(udp,), daemon=True).start()
        serve_tcp(tcp)
    elif name == "leitung-zwei.py":
        serve_tcp(tcp_listener("127.0.0.1", 4272))
    else:
        raise SystemExit("Unbekannte Dienstrolle")

if __name__ == "__main__":
    main()
RECEIVER
chmod 0644 "$state/programs/"*.py

cat > "$state/dnsmasq.conf" <<'DNSCONF'
port=53
listen-address=10.26.2.20
bind-interfaces
no-resolv
no-hosts
no-poll
local=/example/
local-ttl=0
host-record=hafenrelais.example,10.26.2.20
host-record=status.xebico.example,xebico.example,10.26.2.26
user=xebico-svc
group=xebico-svc
pid-file=/var/lib/labforge-0208/dnsmasq.pid
log-facility=-
DNSCONF
chmod 0644 "$state/dnsmasq.conf"
# Check config before starting; no host dnsmasq service is touched.
/usr/sbin/dnsmasq --test --conf-file="$state/dnsmasq.conf"
cat > "$state/programs/bashrc" <<'BASHRC'
export HOME=/home/telegrafist
export PATH=/var/lib/labforge-0208/bin:/usr/bin:/bin:/usr/sbin:/sbin
unset http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY no_proxy NO_PROXY CURL_HOME
if ! /usr/bin/python3 -I /var/lib/labforge-0208/programs/context.py; then
    printf 'Teilnehmerkontext nicht sicher. Starte eine frische Sitzung.\n' >&2
    exit 1
fi
cd /home/telegrafist/nachtstation || exit 1
PS1='\u@\h:\w\$ '
if [[ -t 1 ]]; then
  clear 2>/dev/null || printf '\033[H\033[2J\033[3J'
fi
printf 'Nachtstation bereit.\nDu arbeitest im abgeschlossenen Uebungsnetz.\n'
BASHRC
chmod 0644 "$state/programs/bashrc"
# File descriptors: close setup lock fd in each persistent child.
nohup ip netns exec "$station" runuser -u "$lab_user" -- /usr/bin/python3 -I "$state/programs/leitung-zwei.py" </dev/null >"$state/leitung-zwei.log" 2>&1 9>&- &
nohup ip netns exec "$relay" runuser -u "$svc_user" -- /usr/bin/python3 -I "$state/programs/xebico-server.py" --bind 10.26.2.26 --port 4282 </dev/null >"$state/xebico-server.log" 2>&1 9>&- &
# Start DNS on a privileged port, then dnsmasq drops to the service account.
nohup ip netns exec "$relay" /usr/sbin/dnsmasq --keep-in-foreground --conf-file="$state/dnsmasq.conf" </dev/null >"$state/dnsmasq.log" 2>&1 9>&- &

ready=false
for _ in {1..12}; do
  if check_ready; then ready=true; break; fi
  sleep 0.25
done
[[ "$ready" == true ]] || fail "Vorpruefung fehlgeschlagen: ${ready_stage:-unbekannt}."
# Produce and check the three actual fault states before publishing readiness.
ctl="$state/bin/dienstctl"
[[ $(as_user /usr/bin/getent hosts xebico.example | awk '{print $1}') == 10.26.2.20 ]] || fail 'Geplanter Namensfehler fehlt.'
code=0
probe_http http://xebico.example:4282/status >/dev/null 2>&1 || code=$?
[[ $code == 7 ]] || fail 'Geplanter Namensfehler nicht reproduzierbar.'
code=0
probe_http http://10.26.2.26:4283/status >/dev/null 2>&1 || code=$?
[[ $code == 7 ]] || fail 'Kontrollport 4283 nicht frei.'
as_user "$ctl" pruefdienst check-config || fail 'Pruefdienst-Konfiguration sollte gueltig sein.'
as_user "$ctl" pruefdienst start || fail 'Pruefdienst konnte nicht starten.'
[[ $(probe_http http://127.0.0.1:4280/status) == $'NACHTSTATION // GEGENSTELLE NICHT ERREICHT\n502 127.0.0.1' ]] || fail 'Gemeinsamer Namensfehler nicht reproduzierbar.'
as_user "$ctl" pruefdienst stop || fail 'Pruefdienst konnte nicht gestoppt werden.'
[[ $(as_user "$ctl" pruefdienst status) == *'kontrolliert gestoppt'* ]] || fail 'Pruefdienst sollte gestoppt sein.'
code=0
probe_http http://127.0.0.1:4280/status >/dev/null 2>&1 || code=$?
[[ $code == 7 ]] || fail 'Pruefdienst darf nicht lauschen.'
as_user "$ctl" nachtzentrale start || fail 'Nachtzentrale konnte nicht starten.'
[[ $(as_user "$ctl" nachtzentrale status) == *'Prozess: aktiv'* ]] || fail 'Nachtzentrale nicht aktiv.'
expected=$'NACHTSTATION // GEGENSTELLE NICHT ERREICHT\n502 127.0.0.1'
[[ $(probe_http http://127.0.0.1:4281/status) == "$expected" ]] || fail 'Weiterleitungsfehler nicht reproduzierbar.'
grep -Fq 'http://xebico.example:4283/status' "$workdir/protokolle/nachtzentrale.log" || fail 'Weiterleitungsfehler nicht protokolliert.'
[[ "$(host_snapshot)" == "$host_before" ]] || fail 'Host-Konfiguration hat sich geaendert.'
tmp=$(mktemp "$state/.ready.XXXXXX")
printf '%s\n' "$version" >"$tmp"
chmod 0644 "$tmp"
mv -f -- "$tmp" "$state/ready"
publish_terminal
status_write ready
