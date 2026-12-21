#!/usr/bin/env bash
# Only run in a fresh disposable Killercoda Ubuntu VM.
set -Eeuo pipefail
export LC_ALL=C PATH=/usr/sbin:/usr/bin:/sbin:/bin
lab_user=telegrafist
svc_user=xebico-svc
lab_home=/home/telegrafist
workdir="$lab_home/nachtstation"
state=/var/lib/labforge-0206
station=lf0206-nacht
gateway=lf0206-dach
relay=lf0206-hafen
config="/etc/netns/$station"
version=0206-v1.0-rc2
status=/run/labforge-0206-rc2.status
[[ $EUID -eq 0 ]] || { echo 'Setup-Fehler: Nur root in einer frischen Wegwerf-VM.' >&2; exit 1; }
exec 9>/run/labforge-0206.lock
flock -n 9 || { echo 'Setup laeuft bereits.' >&2; exit 1; }
status_write() {
  local tmp
  tmp=$(mktemp /run/.labforge-0206-rc2.XXXXXX)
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
  if [[ -f "/tmp/labforge-0206-assets/labforge/labforge-install" ]]; then
    labforge_dir="/tmp/labforge-0206-assets/labforge"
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
  log=$(mktemp /tmp/labforge-0206-apt.XXXXXX)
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
install -d -m 0755 "$state/programs"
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
# Store in root-owned directories. Participant can modify only hosts contents.
install -d -m 0755 "$config"
created_config=1
cat > "$config/hosts" <<'HOSTS'
127.0.0.1 localhost
10.26.1.10 nachtstation

# Lokale Stationszuordnungen
10.26.2.20 status.xebico.example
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
Leitung Zwei: TCP-Empfaenger unveraendert.
Meldung an Xebico: erfolgreich angenommen.
HTTP-Gegenstelle: 10.26.2.26:4282
Ressource: /status
Statusname: status.xebico.example
DNS-Server der Nachtstation: 10.26.2.20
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

# Context is evaluated in the real participant namespace, before the shell
# opens and whenever CHECK runs. No privileged participant helper.
cat > "$state/programs/context.py" <<'CONTEXT'
"""Read-only isolation guard."""
import os
from pathlib import Path
import pwd
import sys

STATE = Path("/var/lib/labforge-0206")
CONFIG = Path("/etc/netns/lf0206-nacht")

def identity(path):
    s = path.stat()
    return f"{s.st_dev}:{s.st_ino}"

def inspect_context():
    if os.getuid() != pwd.getpwnam("telegrafist").pw_uid or os.getuid() == 0:
        raise ValueError("Falscher Teilnehmerbenutzer.")
    if identity(Path("/proc/self/ns/net")) != identity(Path("/run/netns/lf0206-nacht")):
        raise ValueError("Falscher Netzwerk-Namespace.")
    original = (STATE / "host-inodes").read_text().splitlines()
    for i, name in enumerate(("hosts", "nsswitch.conf", "resolv.conf")):
        view = Path("/etc") / name
        source = CONFIG / name
        if identity(view) != identity(source) or identity(view) == original[i]:
            raise ValueError(f"{name}: Lab-Mount fehlt oder zeigt auf den Host.")
    if not os.access("/etc/hosts", os.W_OK):
        raise ValueError("Isolierte Hosts-Datei ist nicht schreibbar.")
    for name in ("nsswitch", "resolv"):
        path = Path("/etc") / (name + ".conf")
        if os.access(path, os.W_OK) or path.read_bytes() != (STATE / (name + ".expected")).read_bytes():
            raise ValueError(f"{name}.conf ist veraendert oder ungeschuetzt.")
    if os.access(CONFIG, os.W_OK) or os.access(STATE / "programs", os.W_OK):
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

cat > "$state/programs/check.py" <<'CHECKPY'
"""Read-only state assessment. Run as the participant; no repair operations."""
import ipaddress
import subprocess
from pathlib import Path
import sys

DNS = "10.26.2.20"
TARGET = "10.26.2.26"
STATUS = "XEBICO // LEITUNG BEREIT\n"
REGISTER = "XEBICO // REGISTER\n\nSTATIONSREFERENZ: H-26\nPERSONALREFERENZ: JOHN MORGAN\n"
TASKS = (("status.xebico.example", "/status", STATUS),
         ("xebico.example", "/register", REGISTER))

class AssessmentError(Exception):
    pass

def run(*args):
    return subprocess.run(args, text=True, capture_output=True, timeout=5, check=False)

def parse_hosts(text, name):
    """Allow comments, aliases, whitespace, case-insensitive names, and removal."""
    values = set()
    for line in text.splitlines():
        fields = line.partition("#")[0].split()
        if len(fields) >= 2 and name.lower().rstrip(".") in [n.lower().rstrip(".") for n in fields[1:]]:
            try:
                values.add(str(ipaddress.ip_address(fields[0])))
            except ValueError:
                raise AssessmentError(f"Ungueltige Adresse fuer {name} in der Hosts-Datei.")
    return values

def check_hosts(text):
    for name, addr in (("localhost", "127.0.0.1"), ("nachtstation", "10.26.1.10")):
        if parse_hosts(text, name) != {addr}:
            raise AssessmentError(f"Urspruenglichen Eintrag fuer {name} erhalten.")
    for name, _, _ in TASKS:
        values = parse_hosts(text, name)
        if values and values != {TARGET}:
            raise AssessmentError(f"Lokale Zuordnung fuer {name} stimmt noch nicht. Vergleiche dig und getent hosts.")

def check_dns(name):
    for protocol in ((), ("+tcp",)):
        result = run("/usr/bin/dig", "-r", "@" + DNS, name, "A", "+time=1", "+tries=1", "+short", *protocol)
        if result.returncode or result.stdout.split() != [TARGET]:
            raise AssessmentError(f"DNS-Server oder A-Record fuer {name} nicht wie vorgesehen. Kursleitung informieren.")

def check_nss(name):
    result = run("/usr/bin/getent", "hosts", name)
    addresses = {line.split()[0] for line in result.stdout.splitlines() if line.split()}
    if result.returncode or addresses != {TARGET}:
        raise AssessmentError(f"Systemaufloesung fuer {name} stimmt noch nicht. Pruefe /etc/hosts.")
    # curl generally uses getaddrinfo; assert the matching IPv4 NSS database too.
    result = run("/usr/bin/getent", "ahostsv4", name)
    addresses = {line.split()[0] for line in result.stdout.splitlines() if line.split()}
    if result.returncode or addresses != {TARGET}:
        raise AssessmentError(f"IPv4-Systemaufloesung fuer {name} stimmt noch nicht.")

def check_http(name, path, body):
    result = run("/usr/bin/curl", "-q", "--noproxy", "*", "--connect-timeout", "2",
                 "--max-time", "3", "--max-filesize", "4096", "--silent", "--show-error",
                 "--write-out", "%{http_code} %{remote_ip}", "--",
                 f"http://{name}:4282{path}")
    if result.returncode:
        raise AssessmentError(f"HTTP-Zugriff auf {name}{path} fehlgeschlagen. Pruefe die Namensaufloesung und den Port.")
    if result.stdout != body + "200 " + TARGET:
        raise AssessmentError(f"Falsche HTTP-Antwort oder Zieladresse fuer {name}{path}. Kursleitung informieren.")

def assess(hosts):
    for name, _, _ in TASKS:
        check_dns(name)
    check_hosts(hosts)
    for name, path, body in TASKS:
        check_nss(name)
        check_http(name, path, body)

def main():
    try:
        # Keep the read bounded even if the participant accidentally writes a large file.
        with open("/etc/hosts", encoding="utf-8") as f:
            hosts = f.read(65537)
        if len(hosts) > 65536:
            raise AssessmentError("Hosts-Datei unerwartet gross.")
        assess(hosts)
    except AssessmentError as exc:
        print(f"CHECK noch nicht bestanden: {exc}")
        return 1
    except (OSError, UnicodeError, subprocess.SubprocessError) as exc:
        print(f"Technischer Prueffehler: {exc}", file=sys.stderr)
        return 1
    print("CHECK bestanden: Beide Namen fuehren zur richtigen HTTP-Anwendung; Registerreferenz gueltig.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
CHECKPY

cat > "$state/programs/xebico-server.py" <<'HTTPPY'
"""Read-only HTTP application. Status remains identical to 02.05."""
import argparse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

STATUS = "XEBICO // LEITUNG BEREIT\n"
REGISTER = "XEBICO // REGISTER\n\nSTATIONSREFERENZ: H-26\nPERSONALREFERENZ: JOHN MORGAN\n"
RESPONSES = {"/status": STATUS, "/register": REGISTER}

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
            self.send_text(200, RESPONSES[self.path])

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
pid-file=/var/lib/labforge-0206/dnsmasq.pid
log-facility=-
DNSCONF
chmod 0644 "$state/dnsmasq.conf"
# Check config before starting; no host dnsmasq service is touched.
/usr/sbin/dnsmasq --test --conf-file="$state/dnsmasq.conf"
cat > "$state/programs/bashrc" <<'BASHRC'
export HOME=/home/telegrafist
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
unset http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY no_proxy NO_PROXY CURL_HOME
if ! /usr/bin/python3 -I /var/lib/labforge-0206/programs/context.py; then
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
# Confirm exact initial contradiction and that actual curl follows the override.
for name in status.xebico.example xebico.example; do
  [[ $(as_user /usr/bin/getent hosts "$name" | awk '{print $1}') == 10.26.2.20 ]] || fail "Startzuordnung fehlt: $name"
  code=0
  probe_http "http://$name:4282/status" >/dev/null 2>&1 || code=$?
  [[ $code == 7 ]] || fail "HTTP-Fehler durch falsche Zuordnung nicht reproduzierbar: $name"
done
[[ "$(host_snapshot)" == "$host_before" ]] || fail 'Host-Konfiguration hat sich geaendert.'
tmp=$(mktemp "$state/.ready.XXXXXX")
printf '%s\n' "$version" >"$tmp"
chmod 0644 "$tmp"
mv -f -- "$tmp" "$state/ready"
publish_terminal
status_write ready
