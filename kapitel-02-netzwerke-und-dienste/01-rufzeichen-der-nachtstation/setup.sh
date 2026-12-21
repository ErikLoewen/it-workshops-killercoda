#!/usr/bin/env bash
# Killercoda foreground: prepare a disposable Ubuntu session and enter the lab account.
set -Eeuo pipefail
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin${PATH:+:$PATH}"
readonly lab_user=telegrafist
readonly lab_host=nachtstation
readonly lab_home=/home/telegrafist
readonly workdir="$lab_home/nachtstation"
readonly state=/var/lib/labforge/workshop-0201

fail() { printf 'Vorbereitung fehlgeschlagen: %s\nStarte eine frische Sitzung; bei erneutem Fehler melde dich bei der Kursleitung.\n' "$1" >&2; exit 1; }
trap 'fail "Technischer Fehler in der Vorbereitung (Zeile $LINENO)."' ERR

(( EUID == 0 )) || fail 'Die Plattform muss das Setup als root starten.'

# Install only missing lab tools, with a hard time bound. No learner task depends
# on installing packages or accessing external services.
missing=()
for pair in ip:iproute2 hostname:hostname python3:python3 nano:nano clear:ncurses-bin; do
  command -v "${pair%%:*}" >/dev/null 2>&1 || missing+=("${pair#*:}")
done
if ((${#missing[@]})); then
  command -v apt-get >/dev/null && command -v timeout >/dev/null || fail 'Benoetigte Werkzeuge fehlen; Paketverwaltung nicht verfuegbar.'
  printf 'Fehlende Werkzeuge werden vorbereitet.\n'
  log=$(mktemp /tmp/labforge-0201-apt.XXXXXX)
  if ! timeout --kill-after=5s 90s env DEBIAN_FRONTEND=noninteractive bash -c '
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 update &&
    apt-get -o Acquire::Retries=0 -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 -y --no-install-recommends install "$@"
  ' bash "${missing[@]}" >"$log" 2>&1; then
    printf 'Paketprotokoll: %s\n' "$log" >&2
    fail 'Die fehlenden Werkzeuge konnten nicht innerhalb des Zeitlimits bereitgestellt werden.'
  fi
  rm -f -- "$log"
fi
for tool in ip hostname nano clear runuser useradd getent install; do
  command -v "$tool" >/dev/null || fail "Werkzeug fehlt: $tool"
done
[[ -x /usr/bin/python3 ]] || fail 'System-Python fehlt.'


# Terminalstandard v1: Die Laufzeitdateien liegen im hochgeladenen Asset-Ordner.
labforge_dir=""
for _ in {1..60}; do
  if [[ -f "/tmp/labforge-0201-assets/labforge/labforge-install" ]]; then
    labforge_dir="/tmp/labforge-0201-assets/labforge"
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
    --notice "$1"
  exit 0
}

# Existing user names are never silently taken over. Re-entry in the same
# prepared session preserves learner work; a fresh session starts clean.
if [[ -f "$state/ready" ]]; then
  entry=$(getent passwd "$lab_user") || fail 'Teilnehmerkonto fehlt.'
  IFS=: read -r name _ uid _ _ home shell <<< "$entry"
  [[ "$name" == "$lab_user" && "$uid" != 0 && "$home" == "$lab_home" && "$shell" == /bin/bash && -d "$workdir" && -f "$lab_home/.labforge-bashrc" ]] || fail 'Vorbereitete Umgebung ist unvollstaendig.'
  enter_lab 'Nachtstation bereit - bestehende Arbeitsunterlagen bleiben erhalten.'
fi
if getent passwd "$lab_user" >/dev/null || getent group "$lab_user" >/dev/null || [[ -e "$lab_home" || -L "$lab_home" ]]; then
  fail 'Das vorgesehene Konto oder Home-Verzeichnis ist bereits anderweitig vorhanden.'
fi

# Only the disposable lab's runtime hostname is changed; never touch its
# interfaces, routes, /etc/hosts or persistent hostname configuration.
if [[ $(hostname) != "$lab_host" ]]; then
  if ! hostname "$lab_host" 2>/dev/null; then
    : # Report the fallback after the terminal has been cleared.
  fi
fi
actual_host=$(hostname)
[[ -n "$actual_host" && "$actual_host" != "$lab_user" ]] || fail 'Benutzername und Rechnername sind nicht unterscheidbar.'

# Check that a meaningful, solvable exercise exists. Use real kernel state,
# not a route-selected interface or an assumed eth0. No network changes.
loop_if=$(/usr/bin/python3 -I - <<'PY'
import ipaddress, json, shutil, subprocess, sys
try:
    ip = shutil.which('ip', path='/usr/sbin:/usr/bin:/sbin:/bin:/usr/local/sbin:/usr/local/bin')
    if not ip:
        raise ValueError('ip fehlt')
    links = json.loads(subprocess.check_output([ip, '-j', '-4', 'address', 'show'], text=True, timeout=5))
    loop = []
    other = False
    for link in links:
        name = link['ifname']
        is_loop = 'LOOPBACK' in link.get('flags', [])
        for info in link.get('addr_info', []):
            if info.get('family') != 'inet':
                continue
            addr = ipaddress.IPv4Address(info['local'])
            if is_loop and str(addr) == '127.0.0.1':
                loop.append(name)
            elif not is_loop and not addr.is_loopback:
                other = True
    if not loop or not other:
        raise ValueError('Loopback oder weitere IPv4-Schnittstelle fehlt')
    print(sorted(set(loop))[0])
except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError) as exc:
    print(f'Netzwerk-Vorpruefung: {exc}', file=sys.stderr)
    sys.exit(1)
PY
) || fail 'Der Netzwerkzustand erlaubt die Aufgabe nicht.'

install -d -m 0755 "$state"
useradd -m -U -d "$lab_home" -s /bin/bash "$lab_user"
install -d -m 0755 -o "$lab_user" -g "$lab_user" "$workdir"
# These files are newly created in this session, before the learner shell starts.
cat > "$workdir/dienstanweisung.txt" <<'TEXT'
DIENSTANWEISUNG - SCHICHTWECHSEL

Vor Uebernahme des Nachrichtendienstes sind die technischen Angaben zur eigenen
Station zu ueberpruefen.

Benutzerkonto, Rechnername und Netzwerkadressen muessen mit dem tatsaechlichen
Systemzustand uebereinstimmen. Fehlerhafte Eintraege sind zu korrigieren.
Die Netzwerkeinstellungen selbst bleiben unveraendert.
TEXT
cat > "$workdir/uebergabeprotokoll.txt" <<'TEXT'
NACHTSTATION - SCHICHTUEBERGABE

Rechnername: telegrafist

Adresse der Gegenstation: 127.0.0.1
TEXT
cat > "$workdir/stationsregister.txt" <<TEXT
NACHTSTATION - STATIONSREGISTER

Benutzername: $lab_user
Hostname: $lab_user

Loopback-Schnittstelle: $loop_if
Loopback-Adresse: 127.0.0.1

Weitere Netzwerkschnittstelle: $loop_if
IPv4-Adresse dieser Schnittstelle: 127.0.0.1
TEXT
# Keep the instructions readable, but not writable by the participant.
chmod 0644 "$workdir/dienstanweisung.txt"
chown "$lab_user:$lab_user" "$workdir/uebergabeprotokoll.txt" "$workdir/stationsregister.txt"
chmod 0644 "$workdir/uebergabeprotokoll.txt" "$workdir/stationsregister.txt"
# A real non-root interactive Bash, without depending on global login profiles.
cat > "$lab_home/.labforge-bashrc" <<'BASHRC'
export HOME=/home/telegrafist
cd /home/telegrafist/nachtstation || return 1
PS1='\u@\h:\w\$ '
if [[ -t 1 ]]; then
  # Normal clear also requests scrollback removal where supported.
  clear 2>/dev/null || printf '\033[H\033[2J\033[3J'
fi
printf '%s\n' "${LABFORGE_NOTICE:-Nachtstation bereit - Moin, telegrafist.}"
unset LABFORGE_NOTICE
if [[ $(hostname) != nachtstation ]]; then
  printf 'Hinweis: Der Plattform-Hostname bleibt erhalten. Verwende die tatsaechlich angezeigten Werte.\n'
fi
BASHRC
chown "$lab_user:$lab_user" "$lab_home/.labforge-bashrc"
chmod 0644 "$lab_home/.labforge-bashrc"
# Verify access from the learner's account before exposing the prompt.
runuser -u "$lab_user" -- test -r "$workdir/dienstanweisung.txt"
runuser -u "$lab_user" -- test -w "$workdir/uebergabeprotokoll.txt"
runuser -u "$lab_user" -- test -w "$workdir/stationsregister.txt"
runuser -u "$lab_user" -- /usr/bin/python3 -I -c 'import os; assert os.getuid() != 0'
# Atomic readiness marker; only root owns the state directory.
ready_tmp=$(mktemp "$state/.ready.XXXXXX")
printf '0201-v1.0-rc2\n' > "$ready_tmp"
mv -f -- "$ready_tmp" "$state/ready"
enter_lab 'Nachtstation bereit - Moin, telegrafist.'
