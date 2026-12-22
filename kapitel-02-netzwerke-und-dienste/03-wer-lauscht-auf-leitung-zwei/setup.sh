#!/usr/bin/env bash
# Only intended for a fresh, disposable Killercoda Ubuntu VM.
set -Eeuo pipefail
export LC_ALL=C
lab_user=telegrafist
lab_home=/home/telegrafist
workdir="$lab_home/nachtstation"
state=/var/lib/labforge-0203
station=lf0203-nacht
gateway=lf0203-dach
relay=lf0203-hafen
version=0203-v1.0-rc1

fail() { printf 'Setup-Fehler: %s\n' "$*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || fail 'Die Vorbereitung benoetigt root in einer Wegwerf-VM.'

missing=()
for pair in ip:iproute2 ss:iproute2 ping:iputils-ping python3:python3 ps:procps sysctl:procps nano:nano clear:ncurses-bin; do
  command -v "${pair%%:*}" >/dev/null 2>&1 || missing+=("${pair#*:}")
done
if (("${#missing[@]}")); then
  command -v apt-get >/dev/null && command -v timeout >/dev/null || fail 'Pflichtwerkzeuge fehlen.'
  printf 'Fehlende Werkzeuge werden vorbereitet.\n'
  log=$(mktemp /tmp/labforge-0203-apt.XXXXXX)
  if ! timeout --kill-after=5s 90s env DEBIAN_FRONTEND=noninteractive bash -c '
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 update &&
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 -y --no-install-recommends install "$@"
  ' bash "${missing[@]}" >"$log" 2>&1; then
    printf 'Paketprotokoll: %s\n' "$log" >&2
    fail 'Werkzeuge konnten nicht innerhalb des Zeitlimits bereitgestellt werden.'
  fi
  rm -f -- "$log"
fi
for tool in ip ss ps ping nano clear sysctl runuser useradd userdel getent install timeout nohup; do
  command -v "$tool" >/dev/null || fail "Werkzeug fehlt: $tool"
done
[[ -x /usr/bin/python3 ]] || fail 'System-Python fehlt.'

namespace_exists() { [[ -e "/run/netns/$1" ]]; }
lab_as_user() { timeout --kill-after=1s 5s ip netns exec "$station" runuser -u "$lab_user" -- "$@"; }

# Terminalstandard v1: Die Laufzeitdateien liegen im hochgeladenen Asset-Ordner.
labforge_dir=""
for _ in {1..60}; do
  if [[ -f "/tmp/labforge-0203-assets/labforge/labforge-install" ]]; then
    labforge_dir="/tmp/labforge-0203-assets/labforge"
    break
  fi
  sleep 0.5
done
[[ -n "${labforge_dir}" ]] || fail 'Die Terminal-Laufzeitdateien wurden nicht als Asset gefunden.'
enter_lab() {
  # Terminalstandard v1: Guard und Session-Keeper installieren; der
  # Foreground startet daraus die Teilnehmer-Shell.
  bash "${labforge_dir}/labforge-install" \
    --user "$lab_user" --home "$lab_home" --rcfile "$lab_home/.labforge-bashrc" \
    --netns "$station" \
    --notice "$1"
  exit 0
}
check_ready() {
  local entry name uid home shell ignored1 ignored2 ignored3
  entry=$(getent passwd "$lab_user") || return 1
  IFS=: read -r name ignored1 uid ignored2 ignored3 home shell <<< "$entry"
  [[ "$name" == "$lab_user" && "$uid" != 0 && "$home" == "$lab_home" && "$shell" == /bin/bash ]] || return 1
  for ns in "$station" "$gateway" "$relay"; do namespace_exists "$ns" || return 1; done
  [[ -f "$lab_home/.labforge-bashrc" && -d "$workdir" ]] || return 1
  lab_as_user test -r "$workdir/dienstregister.txt" || return 1
  lab_as_user /usr/bin/python3 -I - <<'PY' || return 1
import json, re, subprocess, pathlib
def run(*args):
    return subprocess.check_output(args, text=True, timeout=3)
route = json.loads(run("ip","-j","-4","route","get","10.26.2.20"))[0]
if (route.get("dev"), route.get("gateway"), route.get("prefsrc")) != ("dach0","10.26.1.1","10.26.1.10"):
    raise SystemExit(1)
def rows(flags):
    return [line.split(None,5) for line in run("ss","-H","-4",flags).splitlines()]
expected = {"10.26.1.10:4101":"archivdienst.py","127.0.0.1:4102":"stationsdienst.py","127.0.0.1:4272":"leitung-zwei.py"}
# Exercise the same ps helper used by the participant, including narrow output.
process_output = run("/bin/bash", "-c",
                     '. /home/telegrafist/.labforge-bashrc\nCOLUMNS=80 ps aux')
processes = {}
for line in process_output.splitlines():
    fields = line.split(None, 10)
    if len(fields) == 11 and fields[1].isdigit():
        processes[fields[1]] = fields[10]
tcp = rows("-ltnp")
if len(tcp) != 3 or {r[3] for r in tcp} != set(expected):
    raise SystemExit(1)
def owns(row, name):
    if len(row) != 6:
        return False
    for pid in re.findall(r"\bpid=(\d+)", row[5]):
        try:
            args = pathlib.Path("/proc", pid, "cmdline").read_bytes().split(b"\0")
        except OSError:
            continue
        script = "/var/lib/labforge-0203/programs/" + name
        if script.encode() in args and script in processes.get(pid, ""):
            return True
    return False
if not all(r[0]=="LISTEN" and owns(r,expected[r[3]]) for r in tcp):
    raise SystemExit(1)
udp = rows("-lunp")
if len(udp)!=1 or udp[0][0]!="UNCONN" or udp[0][3]!="10.26.1.10:4101" or not owns(udp[0],"stationsdienst.py"):
    raise SystemExit(1)
est = [r for r in rows("-tanp") if r[0]=="ESTAB"]
if len(est)!=1 or est[0][3]!="10.26.1.10:4101" or not est[0][4].startswith("10.26.2.20:") or not owns(est[0],"archivdienst.py"):
    raise SystemExit(1)
PY
}
if [[ -f "$state/ready" ]]; then
  [[ $(<"$state/ready") == "$version" ]] || fail 'Andere Setup-Version vorhanden. Starte eine frische Sitzung.'
  check_ready || fail 'Vorbereitetes Uebungsnetz nicht mehr bereit. Starte eine frische Sitzung.'
  enter_lab 'Nachtstation bereit - bestehende Arbeitsunterlagen bleiben erhalten.'
fi
if getent passwd "$lab_user" >/dev/null || getent group "$lab_user" >/dev/null || [[ -e "$lab_home" || -L "$lab_home" || -e "$state" || -L "$state" ]]; then
  fail 'Vorgesehenes Konto oder Verzeichnis ist bereits anderweitig vorhanden.'
fi
for ns in "$station" "$gateway" "$relay"; do namespace_exists "$ns" && fail "Namespace bereits vorhanden: $ns"; done

created_namespaces=()
created_account=0
created_state=0
cleanup_failed_setup() {
  local rc=$? ns pid
  if ((rc != 0)); then
    printf 'Vorbereitung abgebrochen (Status %s). Nur neue Lab-Ressourcen werden entfernt.\n' "$rc" >&2
    for ns in "${created_namespaces[@]}"; do
      while read -r pid; do [[ "$pid" =~ ^[0-9]+$ ]] && kill -TERM "$pid" 2>/dev/null || true; done < <(ip netns pids "$ns" 2>/dev/null || true)
    done
    sleep 0.2
    for ns in "${created_namespaces[@]}"; do
      while read -r pid; do [[ "$pid" =~ ^[0-9]+$ ]] && kill -KILL "$pid" 2>/dev/null || true; done < <(ip netns pids "$ns" 2>/dev/null || true)
      ip netns del "$ns" 2>/dev/null || true
    done
    if ((created_account)); then userdel -r "$lab_user" >/dev/null 2>&1 || true; fi
    if ((created_state)); then rm -rf -- "$state"; fi
  fi
}
trap cleanup_failed_setup EXIT
trap 'printf "Setup-Fehler in Zeile %s.\n" "$LINENO" >&2' ERR

printf 'Das abgeschlossene Uebungsnetz wird eingerichtet.\n'
for ns in "$station" "$gateway" "$relay"; do
  ip netns add "$ns"
  created_namespaces+=("$ns")
  ip -n "$ns" link set lo up
done
# Every veth endpoint belongs to a lab namespace, never the platform network.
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
ip netns exec "$station" sysctl -qw 'net.ipv4.ping_group_range=0 2147483647'

install -d -m 0755 "$state"
created_state=1
install -d -m 0755 "$state/programs"
useradd -m -U -d "$lab_home" -s /bin/bash "$lab_user"
created_account=1
install -d -m 0755 -o "$lab_user" -g "$lab_user" "$workdir"
cat > "$workdir/dienstregister.txt" <<'TEXT'
NACHTSTATION - DIENSTREGISTER (AKTENVERMERK)

LEITUNG ZWEI
Empfangsprogramm: leitung-zwei.py
Dokumentierter Betriebsstatus: ausser Betrieb

Der Eintrag beschreibt die Unterlagen der Station,
nicht den tatsaechlichen aktuellen Zustand.
TEXT
cat > "$workdir/dienstprotokoll.txt" <<'TEXT'
NACHTSTATION - DIENSTPROTOKOLL

Dienst:
Protokoll:
Lokale IPv4-Adresse:
Port:
PID:
TCP-Verbindung (ESTAB):
TEXT
chmod 0644 "$workdir/"*.txt
chown "$lab_user:$lab_user" "$workdir/dienstprotokoll.txt"
cat > "$lab_home/.labforge-bashrc" <<'BASHRC'
export HOME=/home/telegrafist
cd /home/telegrafist/nachtstation || return 1
# Keep script names readable at any terminal width, also when piped to grep.
ps() { command ps -ww "$@"; }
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

# Real sockets; no simulated ss output. Each process runs the role named by
# its actual script path. Receive data but do not implement HTTP or story messages.
cat > "$state/programs/archivdienst.py" <<'PY'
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
PY
cp "$state/programs/archivdienst.py" "$state/programs/stationsdienst.py"
cp "$state/programs/archivdienst.py" "$state/programs/leitung-zwei.py"
cat > "$state/programs/archiv-client.py" <<'PY'
import socket
import time

# One real TCP connection from the isolated relay; no application request.
deadline = time.monotonic() + 10
while True:
    try:
        conn = socket.create_connection(("10.26.1.10", 4101), timeout=1,
                                        source_address=("10.26.2.20", 0))
        break
    except OSError:
        if time.monotonic() >= deadline:
            raise
        time.sleep(0.2)
with conn:
    conn.settimeout(None)
    # Wait until the archive closes; no periodic traffic or reconnects.
    while conn.recv(4096):
        pass
PY
chmod 0644 "$state/programs/"*.py
start_role() {
  local ns=$1 role=$2
  nohup ip netns exec "$ns" runuser -u "$lab_user" -- /usr/bin/python3 -I "$state/programs/$role" </dev/null >"$state/$role.log" 2>&1 &
}
start_role "$station" archivdienst.py
start_role "$station" stationsdienst.py
start_role "$station" leitung-zwei.py
start_role "$relay" archiv-client.py

ready=false
for _ in {1..20}; do
  if check_ready; then ready=true; break; fi
  sleep 0.25
done
[[ "$ready" == true ]] || fail 'Netzwerk- oder Dienst-Vorpruefung fehlgeschlagen. Siehe Lab-Protokolle.'
lab_as_user test -w "$workdir/dienstprotokoll.txt" || fail 'Protokoll nicht beschreibbar.'
ready_tmp=$(mktemp "$state/.ready.XXXXXX")
printf '%s\n' "$version" >"$ready_tmp"
chmod 0644 "$ready_tmp"
mv -f -- "$ready_tmp" "$state/ready"
trap - EXIT ERR
enter_lab 'Nachtstation bereit.'
