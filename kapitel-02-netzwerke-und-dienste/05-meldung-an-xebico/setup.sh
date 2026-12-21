#!/usr/bin/env bash
# Intended only for a fresh, disposable Killercoda Ubuntu VM.
set -Eeuo pipefail
export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
lab_user=telegrafist
svc_user=xebico-svc
lab_home=/home/telegrafist
workdir="$lab_home/nachtstation"
state=/var/lib/labforge-0205
station=lf0205-nacht
gateway=lf0205-dach
relay=lf0205-hafen
version=0205-v1.0-rc2
status=/run/labforge-0205-rc2.status
[[ $EUID -eq 0 ]] || { printf 'Setup-Fehler: Vorbereitung benoetigt root in einer Wegwerf-VM.\n' >&2; exit 1; }

failure_reason='Unerwarteter Setup-Fehler; Creator Debug pruefen.'
status_write() {
  local tmp
  tmp=$(mktemp /run/.labforge-0205-rc2.XXXXXX)
  printf '%s\n' "$1" >"$tmp"
  chmod 0644 "$tmp"
  mv -f -- "$tmp" "$status"
}
fail() { failure_reason="$*"; printf 'Setup-Fehler: %s\n' "$*" >&2; exit 1; }

# Terminalstandard v1: Guard, Session-Keeper und Teilnehmer-Konfiguration installieren.
publish_terminal() {
  bash "${labforge_dir}/labforge-install" \
    --user "$lab_user" --home "$lab_home" --rcfile "$lab_home/.labforge-bashrc" \
    --netns "$station" --notice 'Nachtstation bereit.'
}

# Terminalstandard v1: Die Laufzeitdateien liegen im hochgeladenen Asset-Ordner.
labforge_dir=""
for _ in {1..60}; do
  if [[ -f "/tmp/labforge-0205-assets/labforge/labforge-install" ]]; then
    labforge_dir="/tmp/labforge-0205-assets/labforge"
    break
  fi
  sleep 0.5
done
[[ -n "${labforge_dir}" ]] || fail 'Die Terminal-Laufzeitdateien wurden nicht als Asset gefunden.'
status_write running
early_exit() {
  local rc=$?
  if ((rc != 0)); then status_write "error: $failure_reason" || true; fi
}
trap early_exit EXIT
trap 'failure_reason="Unerwarteter Setup-Fehler in Zeile $LINENO"; printf "%s\n" "$failure_reason" >&2' ERR

# Package preparation takes place outside the isolated lab, only if required.
missing=()
for pair in ip:iproute2 ss:iproute2 ping:iputils-ping python3:python3 ps:procps sysctl:procps curl:curl; do
  command -v "${pair%%:*}" >/dev/null 2>&1 || missing+=("${pair#*:}")
done
if (("${#missing[@]}")); then
  command -v apt-get >/dev/null && command -v timeout >/dev/null || fail 'Pflichtwerkzeuge fehlen.'
  log=$(mktemp /tmp/labforge-0205-apt.XXXXXX)
  if ! timeout --kill-after=5s 90s env DEBIAN_FRONTEND=noninteractive bash -c '
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 update &&
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 -y --no-install-recommends install "$@"
  ' bash "${missing[@]}" >"$log" 2>&1; then
    printf 'Paketprotokoll: %s\n' "$log" >&2
    fail 'Werkzeuge konnten nicht innerhalb des Zeitlimits bereitgestellt werden.'
  fi
  rm -f -- "$log"
fi
for tool in /usr/sbin/ip /usr/bin/ss /usr/bin/ps /usr/bin/ping /usr/bin/python3 /usr/bin/curl /usr/sbin/runuser /usr/bin/env /usr/sbin/nologin; do
  [[ -x "$tool" ]] || fail "Werkzeug nicht am erwarteten Systempfad: $tool"
done
for tool in useradd userdel getent install timeout nohup sysctl stat id; do
  command -v "$tool" >/dev/null || fail "Werkzeug fehlt: $tool"
done
/usr/bin/python3 -I -c 'import http.server, socket, uuid, json' || fail 'Python-Standardbibliothek unvollstaendig.'

namespace_exists() { [[ -e "/run/netns/$1" ]]; }
as_user() {
  local ns=$1 user=$2
  shift 2
  timeout --kill-after=1s 6s /usr/sbin/ip netns exec "$ns" /usr/sbin/runuser -u "$user" --     /usr/bin/env -i HOME="$lab_home" PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C "$@"
}
probe_status() {
  as_user "$station" "$lab_user" /usr/bin/curl -q --noproxy '*' --connect-timeout 2     --max-time 3 --max-filesize 4096 --silent --show-error --write-out '%{http_code}'     -- http://10.26.2.26:4282/status
}
check_ready() {
  local uid svcuid response
  ready_stage="Teilnehmer- und Dienstkonto"
  uid=$(id -u "$lab_user") || return 1
  svcuid=$(id -u "$svc_user") || return 1
  [[ "$uid" != 0 && "$svcuid" != 0 && "$uid" != "$svcuid" ]] || return 1
  [[ $(getent passwd "$lab_user" | cut -d: -f6-7) == "$lab_home:/bin/bash" ]] || return 1
  [[ $(getent passwd "$svc_user" | cut -d: -f7) == /usr/sbin/nologin ]] || return 1
  ready_stage="Network Namespaces"
  for ns in "$station" "$gateway" "$relay"; do namespace_exists "$ns" || return 1; done
  ready_stage="Dateien, Dienstkonto und Schreibschutz"
  [[ -f "$state/session" && -r "$lab_home/.labforge-bashrc" && -r "$workdir/uebermittlungsauftrag.txt" && -r "$state/evidence/requests.json" ]] || return 1
  [[ $(stat -c '%u:%a' "$state") == 0:755 && $(stat -c '%u:%a' "$state/session") == 0:644 ]] || return 1
  [[ $(stat -c '%u:%a' "$state/programs") == 0:755 && $(stat -c '%u:%a' "$state/programs/xebico-server.py") == 0:640 ]] || return 1
  [[ $(stat -c '%u:%a' "$state/evidence") == "$svcuid:755" && $(stat -c '%u:%a' "$state/evidence/requests.json") == "$svcuid:644" ]] || return 1
  as_user "$station" "$lab_user" /bin/bash -c '[[ -r "$1" && ! -w "$1" && ! -w "$2" && ! -w "$3" && ! -r "$4" && ! -w "$4" ]]' bash "$state/evidence/requests.json" "$state/evidence" "$state/session" "$state/programs/xebico-server.py" || return 1
  ready_stage="Stationsroute und Listener Leitung Zwei"
  as_user "$station" "$lab_user" /usr/bin/python3 -I - <<'PY' || return 1
import json, pathlib, re, subprocess
def run(*a): return subprocess.check_output(a, text=True, timeout=3)
route = json.loads(run("/usr/sbin/ip","-j","-4","route","get","10.26.2.26"))[0]
if (route.get("dev"), route.get("gateway"), route.get("prefsrc")) != ("dach0","10.26.1.1","10.26.1.10"):
    raise SystemExit(1)
rows = [x.split(None,5) for x in run("/usr/bin/ss","-H","-4","-ltnp").splitlines()]
line = [x for x in rows if len(x)==6 and x[0]=="LISTEN" and x[3]=="127.0.0.1:4272"]
if len(line)!=1: raise SystemExit(1)
pids = re.findall(r"\bpid=(\d+)",line[0][5])
if not any(b"/var/lib/labforge-0205/programs/leitung-zwei.py" in pathlib.Path("/proc", pid, "cmdline").read_bytes().split(b"\0") for pid in pids):
    raise SystemExit(1)
PY
  ready_stage="Rueckroute und Xebico-Listener"
  as_user "$relay" "$svc_user" /usr/bin/python3 -I - <<'PY' || return 1
import json, pathlib, re, subprocess
def run(*a): return subprocess.check_output(a, text=True, timeout=3)
route=json.loads(run("/usr/sbin/ip","-j","-4","route","get","10.26.1.10","from","10.26.2.26"))[0]
if (route.get("dev"),route.get("gateway"))!=("relais0","10.26.2.1"): raise SystemExit(1)
rows=[x.split(None,5) for x in run("/usr/bin/ss","-H","-ltnp").splitlines()]
target=[x for x in rows if len(x)>=5 and x[3].rsplit(":",1)[-1]=="4282"]
if len(target)!=1 or len(target[0])!=6 or target[0][3]!="10.26.2.26:4282": raise SystemExit(1)
pids=re.findall(r"\bpid=(\d+)",target[0][5])
if not any(b"/var/lib/labforge-0205/programs/xebico-server.py" in pathlib.Path("/proc",pid,"cmdline").read_bytes().split(b"\0") for pid in pids): raise SystemExit(1)
if any(len(x)>=5 and x[3].rsplit(":",1)[-1]=="4283" for x in rows): raise SystemExit(1)
PY
  ready_stage="ICMP-Hinweg und Rueckweg"
  as_user "$station" "$lab_user" /usr/bin/ping -n -c 1 -W 1 10.26.2.26 >/dev/null 2>&1 || return 1
  as_user "$relay" "$svc_user" /usr/bin/ping -n -c 1 -W 1 10.26.1.10 >/dev/null 2>&1 || return 1
  ready_stage="HTTP-Bereitschaft aus der Nachtstation"
  response=$(probe_status) || return 1
  [[ "$response" == $'XEBICO // LEITUNG BEREIT\n200' ]] || return 1
  ready_stage="Kontrollport 4283"
  local rc=0
  as_user "$station" "$lab_user" /usr/bin/curl -q --noproxy '*' --connect-timeout 2      --max-time 3 --silent --show-error -- http://10.26.2.26:4283/status >/dev/null 2>&1 || rc=$?
  [[ $rc == 7 ]] || return 1
  ready_stage="Sitzungskennung und Nachweis"
  /usr/bin/python3 -I - "$state" "$version" <<'PY' || return 1
import json, pathlib, sys
p=pathlib.Path(sys.argv[1])
s=(p/"session").read_text().strip()
d=json.loads((p/"evidence/requests.json").read_text())
if d.get("session")!=s or d.get("version")!=sys.argv[2] or d.get("client")!="10.26.1.10": raise SystemExit(1)
if any(type(d.get(k)) is not bool for k in ("auftrag","probe","meldung")): raise SystemExit(1)
PY
}
if [[ -f "$state/ready" ]]; then
  [[ $(<"$state/ready") == "$version" ]] || fail 'Andere Setup-Version vorhanden. Starte eine frische Sitzung.'
  check_ready || fail "Vorbereitung nicht mehr bereit: ${ready_stage:-unbekannt}. Starte eine frische Sitzung."
  publish_terminal
  status_write ready
  trap - EXIT ERR
  exit 0
fi
# Do not take over pre-existing resources.
for account in "$lab_user" "$svc_user"; do
  if getent passwd "$account" >/dev/null || getent group "$account" >/dev/null; then
    fail "Vorgesehenes Konto ist bereits vorhanden: $account."
  fi
done
for path in "$lab_home" "$state"; do
  [[ ! -e "$path" && ! -L "$path" ]] || fail "Datei oder Verzeichnis bereits vorhanden: $path"
done
for ns in "$station" "$gateway" "$relay"; do
  namespace_exists "$ns" && fail "Namespace bereits vorhanden: $ns"
done

created_namespaces=()
created_lab=0
created_svc=0
created_state=0
cleanup_failed_setup() {
  local rc=$? ns pid
  if ((rc != 0)); then
    status_write "error: $failure_reason" || true
    printf 'Vorbereitung abgebrochen (Status %s). Nur neue Lab-Ressourcen werden entfernt.\n' "$rc" >&2
    for ns in "${created_namespaces[@]}"; do
      while read -r pid; do [[ "$pid" =~ ^[0-9]+$ ]] && kill -TERM "$pid" 2>/dev/null || true; done < <(ip netns pids "$ns" 2>/dev/null || true)
    done
    sleep 0.2
    for ns in "${created_namespaces[@]}"; do
      while read -r pid; do [[ "$pid" =~ ^[0-9]+$ ]] && kill -KILL "$pid" 2>/dev/null || true; done < <(ip netns pids "$ns" 2>/dev/null || true)
      ip netns del "$ns" 2>/dev/null || true
    done
    if ((created_svc)); then userdel "$svc_user" >/dev/null 2>&1 || true; fi
    if ((created_lab)); then userdel -r "$lab_user" >/dev/null 2>&1 || true; fi
    if ((created_state)); then rm -rf -- "$state"; fi
  fi
}
trap cleanup_failed_setup EXIT
trap 'failure_reason="Unerwarteter Setup-Fehler in Zeile $LINENO"; printf "%s\n" "$failure_reason" >&2' ERR

printf 'Das abgeschlossene Uebungsnetz wird eingerichtet.\n'
for ns in "$station" "$gateway" "$relay"; do
  ip netns add "$ns"
  created_namespaces+=("$ns")
  ip -n "$ns" link set lo up
done
# Same isolated IPv4 topology as 02.02–02.04; no host/external connection.
ip link add dach0 netns "$station" type veth peer name nacht0 netns "$gateway"
ip link add hafen0 netns "$gateway" type veth peer name relais0 netns "$relay"
ip -n "$station" address add 10.26.1.10/24 dev dach0
ip -n "$station" link set dach0 up
ip -n "$gateway" address add 10.26.1.1/24 dev nacht0
ip -n "$gateway" link set nacht0 up
ip -n "$gateway" address add 10.26.2.1/24 dev hafen0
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
# No sudo helper or general administrator privileges are required here.
if id -nG "$lab_user" | tr ' ' '\n' | grep -Eq '^(sudo|wheel|root)$'; then
  fail 'Teilnehmer besitzt unerwuenschte Administratorgruppe.'
fi
if command -v sudo >/dev/null && as_user "$station" "$lab_user" /usr/bin/sudo -n -l >/dev/null 2>&1; then
  fail 'Teilnehmer besitzt unerwuenschte sudo-Berechtigung.'
fi
install -d -m 0755 -o "$lab_user" -g "$lab_user" "$workdir"
install -d -m 0755 -o "$svc_user" -g "$svc_user" "$state/evidence"
# Root-owned session identity; independent for every fresh VM.
session=$(/usr/bin/python3 -I -c 'import uuid; print(uuid.uuid4().hex)')
printf '%s\n' "$session" >"$state/session"
chmod 0644 "$state/session"
cat > "$workdir/uebermittlungsauftrag.txt" <<'TEXT'
NACHTSTATION // UEBERGABE
Pruefdienst: Freigabe abgeschlossen.
Leitung Zwei: TCP-Empfaenger unveraendert.
Gegenstelle fuer die HTTP-Uebermittlung:
Zieladresse: 10.26.2.26
TCP-Port: 4282
Protokoll: HTTP
Erste Ressource: /status
TEXT
chmod 0644 "$workdir/uebermittlungsauftrag.txt"
cat > "$lab_home/.labforge-bashrc" <<'BASHRC'
export HOME=/home/telegrafist
export PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
unset http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY no_proxy NO_PROXY CURL_HOME
cd /home/telegrafist/nachtstation || return 1
PS1='\u@\h:\w\$ '
if [[ -t 1 ]]; then
  clear 2>/dev/null || printf '\033[H\033[2J\033[3J'
fi
printf '%s\n' "${LABFORGE_NOTICE:-Nachtstation bereit.}"
unset LABFORGE_NOTICE
printf 'Du arbeitest im abgeschlossenen Uebungsnetz.\n'
BASHRC
chown "$lab_user:$lab_user" "$lab_home/.labforge-bashrc"
chmod 0644 "$lab_home/.labforge-bashrc"

# Real raw TCP receiver, identical to the program from 02.04.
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
cat > "$state/programs/xebico-server.py" <<'XEBICO'
"""Small purpose-built HTTP/1.1 application for the isolated 02.05 lab."""
import argparse
import json
import os
from pathlib import Path
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

VERSION = "0205-v1.0-rc2"
STATUS = "XEBICO // LEITUNG BEREIT\n"
PROBE = "XEBICO // PRUEFMELDUNG EMPFANGEN\n"
ORDER = ("XEBICO // UEBERMITTLUNGSAUFTRAG\n\n"
         "Methode: POST\nRessource: /meldung\nContent-Type: text/plain\n\n"
         "Meldung: NACHTSTATION EMPFAENGT.\n")
REPLY = "NACHTSTATION // MORGAN\n\nMELDUNG EMPFANGEN.\n\nBITTE BLEIBEN SIE AUF DER LEITUNG.\n"
METHODS = {"/status": "GET", "/probe": "POST", "/auftrag": "GET", "/meldung": "POST"}
ERRORS = {
    "path": (404, "RESSOURCE NICHT GEFUNDEN"),
    "method": (405, "METHODE NICHT ERLAUBT"),
    "type": (415, "CONTENT-TYPE text/plain ERWARTET"),
    "missing": (400, "MELDUNG FEHLT"),
    "body": (400, "MELDUNG ENTSPRICHT NICHT DEM AUFTRAG"),
    "framing": (400, "UNGUELTIGE REQUEST-DATEN"),
    "size": (413, "MELDUNG ZU GROSS"),
}
MAX_BODY = 1024

class Evidence:
    def __init__(self, path, session, client):
        self.path = Path(path)
        self.session = session
        self.client = client
        self.lock = threading.Lock()
        self.value = {
            "version": VERSION, "session": session, "client": client,
            "auftrag": False, "meldung": False, "probe": False,
            "last_error": None,
        }
        self.write(self.value)

    def write(self, value):
        fd, tmp = tempfile.mkstemp(prefix=".evidence-", dir=self.path.parent)
        try:
            with os.fdopen(fd, "w", encoding="utf-8") as f:
                json.dump(value, f, sort_keys=True)
                f.write("\n")
                f.flush()
                os.fchmod(f.fileno(), 0o644)
                os.fsync(f.fileno())
            os.replace(tmp, self.path)
        finally:
            if os.path.exists(tmp):
                os.unlink(tmp)

    def record(self, peer, event):
        # The real TCP peer, not a caller-supplied forwarding header.
        if peer != self.client:
            return
        with self.lock:
            data = self.value.copy()
            if event == "auftrag":
                if not data["auftrag"]:
                    data["last_error"] = None
                data["auftrag"] = True
            elif event in ("probe", "meldung"):
                data[event] = True
                if event == "meldung":
                    data["last_error"] = None
            else:
                data["last_error"] = event
            # Persist the accepted operation before reporting HTTP success.
            self.write(data)
            self.value = data

class LabServer(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True
    def __init__(self, addr, evidence):
        self.evidence = evidence
        super().__init__(addr, Handler)

    def get_request(self):
        sock, addr = super().get_request()
        sock.settimeout(3)
        return sock, addr

class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    server_version = "Xebico-Lab/1.0"
    sys_version = ""

    def log_message(self, fmt, *args):
        # No raw request data or arbitrary control characters in log messages.
        pass

    def send_text(self, status, text, allow=None):
        data = (text if text.endswith("\n") else text + "\n").encode("utf-8")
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

    def record(self, event):
        try:
            self.server.evidence.record(self.client_address[0], event)
        except OSError:
            self.send_text(500, "XEBICO // UEBERMITTLUNG KONNTE NICHT PROTOKOLLIERT WERDEN")
            return False
        print(f"peer={self.client_address[0]} event={event}", flush=True)
        return True

    def reject(self, error, allow=None):
        if self.record(error):
            status, body = ERRORS[error]
            self.send_text(status, body, allow)

    def read_body(self):
        lengths = self.headers.get_all("Content-Length", [])
        if self.headers.get_all("Transfer-Encoding") or len(lengths) != 1:
            self.reject("missing" if not lengths and not self.headers.get_all("Transfer-Encoding") else "framing")
            return None
        raw_len = lengths[0].strip()
        if not raw_len.isascii() or not raw_len.isdecimal() or len(raw_len)>10:
            self.reject("framing")
            return None
        n = int(raw_len)
        if n > MAX_BODY:
            self.reject("size")
            return None
        if n == 0:
            self.reject("missing")
            return None
        types = self.headers.get_all("Content-Type", [])
        if len(types) != 1 or self.headers.get_content_type().lower() != "text/plain":
            self.reject("type")
            return None
        charset = self.headers.get_content_charset()
        if charset and charset.lower() not in ("utf-8", "us-ascii"):
            self.reject("type")
            return None
        try:
            data = self.rfile.read(n)
        except (OSError, TimeoutError):
            self.reject("framing")
            return None
        if len(data) != n:
            self.reject("framing")
            return None
        try:
            body = data.decode("utf-8")
        except UnicodeDecodeError:
            self.reject("body")
            return None
        # One optional final line ending is harmless for a text message;
        # whitespace and letter case otherwise remain significant.
        if body.endswith("\r\n"):
            body = body[:-2]
        elif body.endswith("\n"):
            body = body[:-1]
        if not body:
            self.reject("missing")
            return None
        return body

    def dispatch(self):
        path = self.path
        allowed = METHODS.get(path)
        if not allowed:
            return self.reject("path")
        if self.command != allowed:
            return self.reject("method", allowed)
        if self.command == "GET":
            if path == "/status":
                return self.send_text(200, STATUS)
            if self.record("auftrag"):
                return self.send_text(200, ORDER)
            return
        body = self.read_body()
        if body is None:
            return
        expected, event, response = (
            ("PRUEFMELDUNG", "probe", PROBE) if path == "/probe"
            else ("NACHTSTATION EMPFAENGT.", "meldung", REPLY)
        )
        if body != expected:
            return self.reject("body")
        if self.record(event):
            self.send_text(200, response)

    do_GET = do_POST = do_HEAD = do_PUT = do_PATCH = do_DELETE = do_OPTIONS = dispatch

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--bind", required=True)
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--state", required=True)
    parser.add_argument("--session", required=True)
    parser.add_argument("--client", required=True)
    args = parser.parse_args()
    # Do not initialize evidence until the socket was successfully bound.
    # Setup never launches a second server over intact evidence.
    with LabServer((args.bind, args.port), None) as server:
        server.evidence = Evidence(args.state, args.session, args.client)
        print(f"Xebico bereit an {server.server_address[0]}:{server.server_address[1]}", flush=True)
        server.serve_forever()

if __name__ == "__main__":
    main()
XEBICO
chmod 0644 "$state/programs/leitung-zwei.py"
chown root:"$svc_user" "$state/programs/xebico-server.py"
chmod 0640 "$state/programs/xebico-server.py"
# Redirect all process output; neither receiver owns the participant TTY.
nohup ip netns exec "$station" runuser -u "$lab_user" -- /usr/bin/python3 -I "$state/programs/leitung-zwei.py" </dev/null >"$state/leitung-zwei.log" 2>&1 &
nohup ip netns exec "$relay" runuser -u "$svc_user" -- /usr/bin/python3 -I "$state/programs/xebico-server.py" \
  --bind 10.26.2.26 --port 4282 --state "$state/evidence/requests.json" --session "$session" --client 10.26.1.10 </dev/null >"$state/xebico-server.log" 2>&1 &

ready=false
for _ in {1..20}; do
  if check_ready; then ready=true; break; fi
  sleep 0.25
done
[[ "$ready" == true ]] || fail "Vorpruefung fehlgeschlagen: ${ready_stage:-unbekannt}. Creator Debug pruefen."
# No challenge requests were sent during setup.
/usr/bin/python3 -I - "$state/evidence/requests.json" <<'PY' || fail 'Unerwarteter Nachweis beim frischen Start.'
import json, sys
d=json.load(open(sys.argv[1]))
if d["auftrag"] or d["meldung"] or d["probe"] or d["last_error"] is not None: raise SystemExit(1)
PY
ready_tmp=$(mktemp "$state/.ready.XXXXXX")
printf '%s\n' "$version" >"$ready_tmp"
chmod 0644 "$ready_tmp"
mv -f -- "$ready_tmp" "$state/ready"
publish_terminal
status_write ready
trap - EXIT ERR
exit 0
