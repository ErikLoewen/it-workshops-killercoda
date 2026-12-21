#!/usr/bin/env bash
# Only intended for a fresh, disposable Killercoda Ubuntu VM.
set -Eeuo pipefail
export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
lab_user=telegrafist
lab_home=/home/telegrafist
workdir="$lab_home/nachtstation"
state=/var/lib/labforge-0204
station=lf0204-nacht
gateway=lf0204-dach
relay=lf0204-hafen
version=0204-v1.0-rc5
launcher=/usr/local/bin/hafen-curl
sudoers_file=/etc/sudoers.d/labforge-0204

[[ $EUID -eq 0 ]] || { printf 'Setup-Fehler: Die Vorbereitung benoetigt root in einer Wegwerf-VM.\n' >&2; exit 1; }
# The background job must terminate; the foreground job alone owns the TTY.
status=/run/labforge-0204-rc5.status
failure_reason='Unerwarteter Setup-Fehler; Creator Debug pruefen.'
status_write() {
  local tmp
  tmp=$(mktemp /run/.labforge-0204-rc5.XXXXXX)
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
  if [[ -f "/tmp/labforge-0204-assets/labforge/labforge-install" ]]; then
    labforge_dir="/tmp/labforge-0204-assets/labforge"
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

# No network or user modification before checking prerequisites.
missing=()
for pair in ip:iproute2 ss:iproute2 ping:iputils-ping python3:python3 ps:procps sysctl:procps curl:curl sudo:sudo clear:ncurses-bin; do
  command -v "${pair%%:*}" >/dev/null 2>&1 || missing+=("${pair#*:}")
done
if (("${#missing[@]}")); then
  command -v apt-get >/dev/null && command -v timeout >/dev/null || fail 'Pflichtwerkzeuge fehlen.'
  printf 'Fehlende Werkzeuge werden vorbereitet.\n'
  log=$(mktemp /tmp/labforge-0204-apt.XXXXXX)
  if ! timeout --kill-after=5s 90s env DEBIAN_FRONTEND=noninteractive bash -c '
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 update &&
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 -y --no-install-recommends install "$@"
  ' bash "${missing[@]}" >"$log" 2>&1; then
    printf 'Paketprotokoll: %s\n' "$log" >&2
    fail 'Werkzeuge konnten nicht innerhalb des Zeitlimits bereitgestellt werden.'
  fi
  rm -f -- "$log"
fi
for tool in /usr/sbin/ip /usr/bin/ss /usr/bin/ps /usr/bin/ping /usr/bin/python3 /usr/bin/curl /usr/bin/sudo /usr/sbin/visudo /usr/sbin/runuser /usr/bin/env; do
  [[ -x "$tool" ]] || fail "Werkzeug nicht am erwarteten Systempfad: $tool"
done
for tool in useradd userdel getent install timeout nohup sysctl stat clear; do
  command -v "$tool" >/dev/null || fail "Werkzeug fehlt: $tool"
done
/usr/bin/python3 -I -c 'import http.server, socket' || fail 'Python-HTTP-Modul fehlt.'

namespace_exists() { [[ -e "/run/netns/$1" ]]; }
lab_as_user() {
  timeout --kill-after=1s 5s /usr/sbin/ip netns exec "$1" /usr/sbin/runuser -u "$lab_user" -- "${@:2}"
}
check_ready() {
  local entry name ignored uid gid home shell
  ready_stage="Teilnehmerkonto"
  entry=$(getent passwd "$lab_user") || return 1
  IFS=: read -r name ignored uid gid ignored home shell <<< "$entry"
  [[ "$name" == "$lab_user" && "$uid" != 0 && "$home" == "$lab_home" && "$shell" == /bin/bash ]] || return 1
  ready_stage="Network Namespaces"
  for ns in "$station" "$gateway" "$relay"; do namespace_exists "$ns" || return 1; done
  ready_stage="Dateien und Client-Rechte"
  [[ -r "$lab_home/.labforge-bashrc" && -x "$launcher" && -x "$state/relay-curl" && -f "$sudoers_file" ]] || return 1
  [[ $(stat -c '%u:%a' "$state/relay-curl") == 0:755 && $(stat -c '%u:%a' "$sudoers_file") == 0:440 ]] || return 1
  ready_stage="ICMP Nachtstation zum Hafenrelais"
  lab_as_user "$station" /usr/bin/ping -n -c 1 -W 1 10.26.2.20 >/dev/null 2>&1 || return 1
  ready_stage="ICMP Hafenrelais zur Nachtstation"
  lab_as_user "$relay" /usr/bin/ping -n -c 1 -W 1 10.26.1.10 >/dev/null 2>&1 || return 1
  ready_stage="Stationsroute, Listener 4272 oder Arbeitsdateien"
  lab_as_user "$station" /usr/bin/python3 -I - <<'PY' || return 1
import json, pathlib, re, subprocess
def run(*args):
    return subprocess.check_output(args, text=True, timeout=3)
route = json.loads(run("/usr/sbin/ip","-j","-4","route","get","10.26.2.20"))[0]
if (route.get("dev"), route.get("gateway"), route.get("prefsrc")) != ("dach0","10.26.1.1","10.26.1.10"):
    raise SystemExit(1)
rows = [x.split(None,5) for x in run("/usr/bin/ss","-H","-4","-ltnp").splitlines()]
line = [x for x in rows if len(x)==6 and x[0]=="LISTEN" and x[3]=="127.0.0.1:4272"]
if len(line)!=1:
    raise SystemExit(1)
pids = re.findall(r"\bpid=(\d+)",line[0][5])
if not any(b"/var/lib/labforge-0204/programs/leitung-zwei.py" in pathlib.Path("/proc", pid, "cmdline").read_bytes().split(b"\0") for pid in pids):
    raise SystemExit(1)
for d, content in (("pruefdienst","NACHTSTATION // PRUEFDIENST BEREIT\n"),("freigabedienst","NACHTSTATION // FREIGABE BEREIT\n")):
    f=pathlib.Path("/home/telegrafist/nachtstation",d,"status.txt")
    if f.read_text()!=content:
        raise SystemExit(1)
PY
  ready_stage="Rueckroute vom Hafenrelais"
  lab_as_user "$relay" /usr/bin/python3 -I - <<'PY' || return 1
import json, subprocess
route = json.loads(subprocess.check_output(["/usr/sbin/ip","-j","-4","route","get","10.26.1.10","from","10.26.2.20"],text=True,timeout=3))[0]
if (route.get("dev"),route.get("gateway")) != ("relais0","10.26.2.1"):
    raise SystemExit(1)
PY
  # Query sudo policy, not a network request. Existing participant HTTP jobs are left alone.
  ready_stage="sudo-Clientfreigabe auf Port 4280"
  lab_as_user "$station" /usr/bin/sudo -n -l -- "$state/relay-curl" http://10.26.1.10:4280/status.txt >/dev/null || return 1
}
if [[ -f "$state/ready" ]]; then
  [[ $(<"$state/ready") == "$version" ]] || fail 'Andere Setup-Version vorhanden. Starte eine frische Sitzung.'
  check_ready || fail 'Vorbereitetes Uebungsnetz nicht mehr bereit. Starte eine frische Sitzung.'
  publish_terminal
  status_write ready
  trap - EXIT ERR
  exit 0
fi
if getent passwd "$lab_user" >/dev/null || getent group "$lab_user" >/dev/null || [[ -e "$lab_home" || -L "$lab_home" || -e "$state" || -L "$state" ]]; then
  fail 'Vorgesehenes Konto oder Verzeichnis ist bereits anderweitig vorhanden.'
fi
for path in "$launcher" "$sudoers_file"; do
  [[ ! -e "$path" && ! -L "$path" ]] || fail "Datei bereits vorhanden: $path"
done
for ns in "$station" "$gateway" "$relay"; do namespace_exists "$ns" && fail "Namespace bereits vorhanden: $ns"; done

created_namespaces=()
created_account=0
created_state=0
created_launcher=0
created_sudoers=0
cleanup_failed_setup() {
  local rc=$? ns pid
  if ((rc != 0)); then
    status_write "error: $failure_reason" || true
    printf 'Vorbereitung abgebrochen (Status %s). Nur neue Lab-Ressourcen werden entfernt.\n' "$rc" >&2
    if ((created_sudoers)); then rm -f -- "$sudoers_file"; fi
    if ((created_launcher)); then rm -f -- "$launcher"; fi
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
trap 'failure_reason="Unerwarteter Setup-Fehler in Zeile $LINENO"; printf "%s\n" "$failure_reason" >&2' ERR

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
for ns in "$station" "$relay"; do
  ip netns exec "$ns" sysctl -qw 'net.ipv4.ping_group_range=0 2147483647'
done

install -d -m 0755 "$state"
created_state=1
install -d -m 0755 "$state/programs"
useradd -m -U -d "$lab_home" -s /bin/bash "$lab_user"
created_account=1
install -d -m 0755 -o "$lab_user" -g "$lab_user" "$workdir"
# Both document roots contain only the harmless exercise resource.
install -d -m 0755 "$workdir/pruefdienst" "$workdir/freigabedienst"
printf 'NACHTSTATION // PRUEFDIENST BEREIT\n' > "$workdir/pruefdienst/status.txt"
printf 'NACHTSTATION // FREIGABE BEREIT\n' > "$workdir/freigabedienst/status.txt"
chmod 0644 "$workdir/"{pruefdienst,freigabedienst}/status.txt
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

# Real raw TCP receiver retained from 02.03: not HTTP, no invented messages.
cat > "$state/programs/leitung-zwei.py" <<'PY'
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
chmod 0644 "$state/programs/leitung-zwei.py"
nohup ip netns exec "$station" runuser -u "$lab_user" -- /usr/bin/python3 -I "$state/programs/leitung-zwei.py" </dev/null >"$state/leitung-zwei.log" 2>&1 &

# Root-owned helper with exact URL/mode allowlist. It switches netns, then
# drops privileges BEFORE running curl. No user-controlled options, environment,
# redirections, paths, shell or arbitrary command. No general sudo permission.
cat > "$state/relay-curl" <<'RELAY'
#!/usr/bin/env bash
set -Eeuo pipefail
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
export LC_ALL=C
validate_request() {
  case "$#" in
    1)
      [[ "$1" == http://10.26.1.10:4280/status.txt || "$1" == http://10.26.1.10:4281/status.txt ]]
      ;;
    2)
      [[ "$1" == --check && "$2" == http://10.26.1.10:4281/status.txt ]]
      ;;
    *) return 1 ;;
  esac
}
if ! validate_request "$@"; then
  printf 'Erlaubt: hafen-curl http://10.26.1.10:4280/status.txt oder Port 4281.\n' >&2
  exit 64
fi
[[ $EUID -eq 0 ]] || { printf 'Technischer Fehler: Client-Wechsel nicht autorisiert.\n' >&2; exit 65; }
opts=(--fail)
if [[ "$#" == 2 ]]; then
  opts=(--write-out '\n%{http_code}')
  shift
fi
exec /usr/sbin/ip netns exec lf0204-hafen /usr/sbin/runuser -u telegrafist -- \
  /usr/bin/env -i HOME=/home/telegrafist PATH=/usr/bin:/bin LC_ALL=C \
  /usr/bin/curl -q --noproxy '*' --interface 10.26.2.20 --connect-timeout 2 --max-time 3 \
    --max-filesize 32768 --silent --show-error "${opts[@]}" -- "$1"
RELAY
chown root:root "$state/relay-curl"
chmod 0755 "$state/relay-curl"

# User-facing launcher has no elevated permissions of its own.
cat > "$state/hafen-curl" <<'LAUNCHER'
#!/usr/bin/env bash
set -Eeuo pipefail
if [[ "$#" != 1 ]] || [[ "$1" != http://10.26.1.10:4280/status.txt && "$1" != http://10.26.1.10:4281/status.txt ]]; then
  printf 'Verwendung: hafen-curl http://10.26.1.10:4280/status.txt (oder Port 4281).\n' >&2
  exit 64
fi
exec /usr/bin/sudo -n -- /var/lib/labforge-0204/relay-curl "$1"
LAUNCHER
install -o root -g root -m 0755 "$state/hafen-curl" "$launcher"
created_launcher=1
cat > "$state/sudoers-0204" <<'SUDOERS'
# Exact arguments only. No shell, wildcard, or general ip/netns permission.
telegrafist ALL=(root) NOPASSWD: NOSETENV: /var/lib/labforge-0204/relay-curl http\://10.26.1.10\:4280/status.txt, /var/lib/labforge-0204/relay-curl http\://10.26.1.10\:4281/status.txt, /var/lib/labforge-0204/relay-curl --check http\://10.26.1.10\:4281/status.txt
SUDOERS
chmod 0440 "$state/sudoers-0204"
/usr/sbin/visudo -cf "$state/sudoers-0204" >/dev/null || fail 'Gezielte sudo-Regel ungueltig.'
install -o root -g root -m 0440 "$state/sudoers-0204" "$sudoers_file"
created_sudoers=1
/usr/sbin/visudo -c >/dev/null || fail 'sudo-Konfiguration ungueltig.'

ready=false
for _ in {1..20}; do
  if check_ready; then ready=true; break; fi
  sleep 0.25
done
[[ "$ready" == true ]] || fail "Vorpruefung fehlgeschlagen: ${ready_stage:-unbekannter Schritt}. Creator Debug pruefen."
# A fresh session must have neither of the participant-owned HTTP listeners.
# Exercise the exact unprivileged client path; refusal proves the target
# responds at TCP level but does NOT prove application success.
for port in 4280 4281; do
  if lab_as_user "$station" "$launcher" "http://10.26.1.10:$port/status.txt" >/dev/null 2>&1; then
    fail "HTTP-Dienst auf Port $port bereits aktiv."
  else
    rc=$?
    [[ "$rc" == 7 ]] || fail "Client-Pfad zu Port $port liefert nicht den erwarteten Verbindungsfehler (Status $rc)."
  fi
done
if lab_as_user "$station" /usr/bin/sudo -n -l -- "$state/relay-curl" http://10.26.1.10:9999/status.txt >/dev/null 2>&1; then
  fail 'Client-Regel erlaubt ein nicht vorgesehenes Ziel.'
fi
if lab_as_user "$station" /usr/bin/sudo -n -l -- /bin/bash >/dev/null 2>&1; then
  fail 'Teilnehmer besitzt unerwuenschte allgemeine Root-Berechtigung.'
fi
ready_tmp=$(mktemp "$state/.ready.XXXXXX")
printf '%s\n' "$version" >"$ready_tmp"
chmod 0644 "$ready_tmp"
mv -f -- "$ready_tmp" "$state/ready"
publish_terminal
status_write ready
trap - EXIT ERR
exit 0
