#!/usr/bin/env bash
# Intended only for a fresh, disposable Killercoda Ubuntu lab.
set -Eeuo pipefail

lab_user=telegrafist
lab_home=/home/telegrafist
workdir="$lab_home/nachtstation"
state=/var/lib/labforge-0202
station=lf0202-nacht
gateway=lf0202-dach
relay=lf0202-hafen
export LC_ALL=C

fail() { printf 'Setup-Fehler: %s\n' "$*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || fail 'Die Vorbereitung benoetigt root in der Wegwerf-VM.'

# Package preparation takes place outside the isolated lab, never in the
# participant shell. No installs are needed if the backend has these tools.
missing=()
for pair in ip:iproute2 ping:iputils-ping python3:python3 nano:nano clear:ncurses-bin sysctl:procps; do
  command -v "${pair%%:*}" >/dev/null 2>&1 || missing+=("${pair#*:}")
done
if (("${#missing[@]}")); then
  command -v apt-get >/dev/null && command -v timeout >/dev/null || fail 'Pflichtwerkzeuge fehlen.'
  printf 'Fehlende Werkzeuge werden vorbereitet.\n'
  log=$(mktemp /tmp/labforge-0202-apt.XXXXXX)
  if ! timeout --kill-after=5s 90s env DEBIAN_FRONTEND=noninteractive bash -c '
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 update &&
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 -y --no-install-recommends install "$@"
  ' bash "${missing[@]}" >"$log" 2>&1; then
    printf 'Paketprotokoll: %s\n' "$log" >&2
    fail 'Werkzeuge konnten nicht innerhalb des Zeitlimits bereitgestellt werden.'
  fi
  rm -f -- "$log"
fi
for tool in ip ping nano clear sysctl runuser useradd userdel getent install timeout; do
  command -v "$tool" >/dev/null || fail "Werkzeug fehlt: $tool"
done
[[ -x /usr/bin/python3 ]] || fail 'System-Python fehlt.'

namespace_exists() { [[ -e "/run/netns/$1" ]]; }
lab_as_user() {
  timeout --kill-after=1s 8s ip netns exec "$station" runuser -u "$lab_user" -- "$@"
}
check_ready() {
  local entry name uid home shell ignored1 ignored2 ignored3
  entry=$(getent passwd "$lab_user") || return 1
  IFS=: read -r name ignored1 uid ignored2 ignored3 home shell <<< "$entry"
  [[ "$name" == "$lab_user" && "$uid" != 0 && "$home" == "$lab_home" && "$shell" == /bin/bash ]] || return 1
  for ns in "$station" "$gateway" "$relay"; do namespace_exists "$ns" || return 1; done
  [[ -f "$lab_home/.labforge-bashrc" && -d "$workdir" ]] || return 1
  lab_as_user test -r "$workdir/leitungsplan.txt" || return 1
  # Exercise the same JSON route lookup used by CHECK before exposing the lab.
  lab_as_user /usr/bin/python3 -I - <<'ROUTES' || return 1
import json
import subprocess
def route(address):
    return json.loads(subprocess.check_output(
        ["ip", "-j", "-4", "route", "get", address], text=True, timeout=4))[0]
for address in ("10.26.2.20", "10.26.2.26", "10.26.2.99"):
    row = route(address)
    if (row.get("dst"), row.get("dev"), row.get("gateway"), row.get("prefsrc")) != (address, "dach0", "10.26.1.1", "10.26.1.10"):
        raise SystemExit("Unerwartete Route im vorbereiteten Uebungsnetz.")
row = route("10.26.1.1")
if row.get("dev") != "dach0" or row.get("gateway") or row.get("prefsrc") != "10.26.1.10":
    raise SystemExit("Direkte Route zum Dachrelais fehlt.")
ROUTES
  for target in 10.26.1.1 10.26.2.20 10.26.2.26; do
    lab_as_user ping -n -c 1 -W 2 "$target" >/dev/null || return 1
  done
  local result=0
  lab_as_user ping -n -c 1 -W 2 10.26.2.99 >/dev/null 2>&1 || result=$?
  [[ "$result" == 1 ]] || return 1
}

# Terminalstandard v1: Die Laufzeitdateien liegen im hochgeladenen Asset-Ordner.
labforge_dir=""
for _ in {1..60}; do
  if [[ -f "/tmp/labforge-0202-assets/labforge/labforge-install" ]]; then
    labforge_dir="/tmp/labforge-0202-assets/labforge"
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
if [[ -f "$state/ready" ]]; then
  [[ $(<"$state/ready") == '0202-v1.0-rc3' ]] || fail 'Andere Setup-Version vorhanden. Starte eine frische Sitzung.'
  check_ready || fail 'Vorbereitetes Uebungsnetz ist nicht mehr funktionsbereit. Starte eine frische Sitzung.'
  enter_lab 'Nachtstation bereit - bestehende Arbeitsunterlagen bleiben erhalten.'
fi
# Do not take over an existing account, directory, or namespace.
if getent passwd "$lab_user" >/dev/null || getent group "$lab_user" >/dev/null || [[ -e "$lab_home" || -L "$lab_home" || -e "$state" || -L "$state" ]]; then
  fail 'Vorgesehenes Konto oder Verzeichnis ist bereits anderweitig vorhanden.'
fi
for ns in "$station" "$gateway" "$relay"; do
  namespace_exists "$ns" && fail "Namespace bereits vorhanden: $ns"
done

created_namespaces=()
created_account=0
created_state=0
cleanup_failed_setup() {
  local rc=$?
  if ((rc != 0)); then
    printf 'Vorbereitung abgebrochen (Status %s). Nur neue Lab-Ressourcen werden entfernt.\n' "$rc" >&2
    for ns in "${created_namespaces[@]}"; do ip netns del "$ns" 2>/dev/null || true; done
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

# Both ends of every virtual cable are lab namespaces; the platform network
# and its default route are never modified. No bridge to the host or Internet.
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

# Only this lab router forwards; the station is an unprivileged ping client.
ip netns exec "$gateway" sysctl -qw net.ipv4.ip_forward=1
ip netns exec "$station" sysctl -qw 'net.ipv4.ping_group_range=0 2147483647'

install -d -m 0755 "$state"
created_state=1
useradd -m -U -d "$lab_home" -s /bin/bash "$lab_user"
created_account=1
install -d -m 0755 -o "$lab_user" -g "$lab_user" "$workdir"
cat > "$workdir/leitungsplan.txt" <<'TEXT'
NACHTSTATION - LEITUNGSPLAN

Nachtstation: Anschluss an das Dachrelais.
Relais: Zwischenstation, die Nachrichten weiterleitet.
Das Dachrelais verbindet als Router zwei Uebungsnetze.
Hafenrelais: Gegenstation, erste Pruefadresse 10.26.2.20.
Die zweite Pruefadresse des Hafenrelais und eine Kontrolladresse
stehen im abschliessenden Arbeitsauftrag.

Pruefe die Leitungswege im eigenen Uebungsnetz.
Keine Netzwerkeinstellungen aendern.
TEXT
cat > "$workdir/verbindungsprotokoll.txt" <<'TEXT'
NACHTSTATION - VERBINDUNGSPROTOKOLL

Zieladresse:
Ausgangsschnittstelle:
Naechster Hop:
IPv4-Quelladresse:
ICMP-Antwort:
Kontrolladresse:
ICMP-Kontrollantwort:
TEXT
chmod 0644 "$workdir/"*.txt
chown "$lab_user:$lab_user" "$workdir/verbindungsprotokoll.txt"
cat > "$lab_home/.labforge-bashrc" <<'BASHRC'
export HOME=/home/telegrafist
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

lab_as_user test -w "$workdir/verbindungsprotokoll.txt" || fail 'Protokoll nicht beschreibbar.'
check_ready || fail 'Netzwerk-Vorpruefung fehlgeschlagen (Namespace, Route oder ICMP).'
ready_tmp=$(mktemp "$state/.ready.XXXXXX")
printf '0202-v1.0-rc3\n' >"$ready_tmp"
chmod 0644 "$ready_tmp"
mv -f -- "$ready_tmp" "$state/ready"
trap - EXIT ERR
enter_lab 'Nachtstation bereit.'
