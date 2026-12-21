#!/usr/bin/env bash
set -Eeuo pipefail

readonly lab_user="waerter"
readonly lab_home="/home/${lab_user}"
readonly work_dir="${lab_home}/leuchtturm/aussenstation"
fail() { printf 'Setup-Fehler: %s\n' "$1" >&2; exit 1; }

# Terminalstandard v1: Die Laufzeitdateien liegen im hochgeladenen Asset-Ordner.
labforge_dir=""
for _ in {1..60}; do
  if [[ -f "/tmp/workshop-0106-assets/labforge/labforge-install" ]]; then
    labforge_dir="/tmp/workshop-0106-assets/labforge"
    break
  fi
  sleep 0.5
done
[[ -n "${labforge_dir}" ]] ||
  fail "Die Terminal-Laufzeitdateien wurden nicht als Asset gefunden."
readonly state_dir="/var/lib/labforge/serverressourcen-untersuchen"

getent group "$lab_user" >/dev/null 2>&1 || groupadd "$lab_user"
if ! id "$lab_user" >/dev/null 2>&1; then
  useradd --create-home --home-dir "$lab_home" --shell /bin/bash \
    --gid "$lab_user" "$lab_user"
fi
usermod --home "$lab_home" --shell /bin/bash --gid "$lab_user" \
  "$lab_user" >/dev/null

stop_saved_process() {
  local pid="$1" expected_comm="$2" expected_exe="$3" actual_exe
  [[ "$pid" =~ ^[1-9][0-9]*$ ]] || return 0
  [[ -r "/proc/${pid}/comm" && -r "/proc/${pid}/cmdline" ]] || return 0
  [[ "$(<"/proc/${pid}/comm")" == "$expected_comm" ]] || return 0
  [[ "$(stat -c '%U' "/proc/${pid}")" == "$lab_user" ]] || return 0
  IFS= read -r -d '' actual_exe <"/proc/${pid}/cmdline" || return 0
  [[ "$actual_exe" == "$expected_exe" ]] || return 0
  kill "$pid" 2>/dev/null || true
}

if [[ -f "$state_dir/beschwoerung-started.marker" ]]; then
  worker_pid="$(awk -F= '$1 == "pid" { print $2 }' \
    "$state_dir/beschwoerung-started.marker")"
  regulator_pid="$(awk -F= '$1 == "regulator_pid" { print $2 }' \
    "$state_dir/beschwoerung-started.marker")"
  stop_saved_process "$regulator_pid" lastregler \
    /usr/local/lib/leuchtturm/lastregler
  stop_saved_process "$worker_pid" beschwoerung \
    /usr/local/lib/leuchtturm/beschwoerung
fi
if [[ -f "$state_dir/leuchtfeuer-started.marker" ]]; then
  leuchtfeuer_pid="$(awk -F= '$1 == "pid" { print $2 }' \
    "$state_dir/leuchtfeuer-started.marker")"
  stop_saved_process "$leuchtfeuer_pid" leuchtfeuer \
    /usr/local/lib/leuchtturm/leuchtfeuer
fi

rm -rf -- "$state_dir" "$lab_home/leuchtturm"
install -d -m 0750 -o "$lab_user" -g "$lab_user" "$lab_home"
install -d -m 0755 -o "$lab_user" -g "$lab_user" \
  "$lab_home/leuchtturm" "$work_dir" "$work_dir/status"

printf '%s\n' 'leuchtturm' >/etc/hostname
hostname leuchtturm >/dev/null 2>&1 || true

cat >"$lab_home/.labforge-bashrc" <<PROFILE
if [[ -f "\${HOME}/.bashrc" ]]; then source "\${HOME}/.bashrc"; fi
cd "$work_dir"
clear 2>/dev/null || printf '\\033[2J\\033[H'
if [[ -n "\${LABFORGE_NOTICE:-}" ]]; then printf '%s\n' "\${LABFORGE_NOTICE}"; fi
true
PROFILE
cat >"$lab_home/.bashrc" <<'BASHRC'
PS1='\u@\h:\w\$ '
eval "$(dircolors -b)"
alias ls='ls --color=auto'
BASHRC
chown "$lab_user:$lab_user" "$lab_home/.labforge-bashrc" "$lab_home/.bashrc"
chmod 0644 "$lab_home/.labforge-bashrc" "$lab_home/.bashrc"

/tmp/workshop-0106-assets/prepare-workshop \
  >/tmp/workshop-0106-prepare.log 2>&1 || true

install -d -m 0755 -o root -g root /usr/local/lib/leuchtturm
if [[ ! -x /usr/local/lib/leuchtturm/beschwoerung ]]; then
  install -m 0755 -o root -g root /bin/bash \
    /usr/local/lib/leuchtturm/beschwoerung
fi
install -m 0755 -o root -g root /bin/bash \
  /usr/local/lib/leuchtturm/leuchtfeuer
install -d -m 0750 -o "$lab_user" -g "$lab_user" "$state_dir"
if [[ ! -s "$state_dir/session-id" ]]; then
  cat /proc/sys/kernel/random/uuid >"$state_dir/session-id"
  chown "$lab_user:$lab_user" "$state_dir/session-id"
  chmod 0640 "$state_dir/session-id"
fi

cat >/usr/local/bin/leuchtfeuer-start <<'LEUCHTFEUER_START'
#!/usr/bin/env bash
set -Eeuo pipefail

readonly state_dir="/var/lib/labforge/serverressourcen-untersuchen"
readonly worker="/usr/local/lib/leuchtturm/beschwoerung"
readonly light="/usr/local/lib/leuchtturm/leuchtfeuer"
readonly flag='FLAG{das_licht_brennt_wieder}'

find_process() {
  local expected_comm="$1" expected_exe="$2" proc pid actual_exe
  for proc in /proc/[0-9]*; do
    pid="${proc#/proc/}"
    [[ -r "$proc/comm" && -r "$proc/cmdline" ]] || continue
    [[ "$(<"$proc/comm")" == "$expected_comm" ]] || continue
    IFS= read -r -d '' actual_exe <"$proc/cmdline" || continue
    [[ "$actual_exe" == "$expected_exe" ]] || continue
    [[ "$(stat -c '%U' "$proc")" == "waerter" ]] || continue
    printf '%s\n' "$pid"
    return 0
  done
  return 1
}

[[ "$(id -un)" == "waerter" ]] || {
  printf '%s\n' 'Start abgebrochen: Der Befehl muss als waerter ausgeführt werden.' >&2
  exit 1
}
if find_process beschwoerung "$worker" >/dev/null; then
  printf '%s\n' 'Start verweigert: Das System steht weiterhin unter hoher Last.' >&2
  exit 1
fi
if find_process leuchtfeuer "$light" >/dev/null; then
  printf '%s\n' 'Start übersprungen: Das Leuchtfeuer läuft bereits.' >&2
  exit 1
fi

/usr/bin/setsid --fork "$light" -c \
  'trap "exit 0" TERM INT; while :; do sleep 3600; done' \
  </dev/null >/dev/null 2>&1

light_pid=""
for _ in {1..30}; do
  light_pid="$(find_process leuchtfeuer "$light" || true)"
  [[ "$light_pid" =~ ^[1-9][0-9]*$ ]] && break
  sleep 0.1
done
[[ "$light_pid" =~ ^[1-9][0-9]*$ ]] || {
  printf '%s\n' 'Start fehlgeschlagen: Der Leuchtfeuerprozess wurde nicht aktiv.' >&2
  exit 1
}

session_id="$(<"$state_dir/session-id")"
tmp="$(mktemp "$state_dir/leuchtfeuer-started.marker.tmp.XXXXXX")"
printf 'session_id=%s\npid=%s\nresult=started\n' \
  "$session_id" "$light_pid" >"$tmp"
chmod 0640 "$tmp"
chown waerter:waerter "$tmp"
mv -f -- "$tmp" "$state_dir/leuchtfeuer-started.marker"

printf '%s\n' 'Das Leuchtfeuer fährt hoch. Ein Lichtstrahl schneidet durch den Nebel.'
printf '%s\n' "$flag"
LEUCHTFEUER_START
chmod 0755 /usr/local/bin/leuchtfeuer-start
chown root:root /usr/local/bin/leuchtfeuer-start

cat >/usr/local/bin/flag-einreichen <<'FLAG_EINREICHEN'
#!/usr/bin/env bash
set -Eeuo pipefail

readonly expected_content="$(printf '%s' 'ZGFzX2xpY2h0X2JyZW5udF93aWVkZXI=' | base64 -d)"
readonly lib='/usr/local/lib/labforge/flag-submit.lib'
readonly state_dir='/var/lib/labforge/serverressourcen-untersuchen'
readonly session_file="${state_dir}/session-id"
readonly started="${state_dir}/leuchtfeuer-started.marker"
readonly submitted="${state_dir}/flag-submitted.marker"

[[ -r "$lib" && ! -L "$lib" ]] || {
  printf '%s\n' 'Die Flag-Abgabe ist nicht vorbereitet. Starte eine neue Sitzung.' >&2
  exit 1
}
# shellcheck source=/dev/null
. "$lib"

[[ -f "$started" && ! -L "$started" ]] || {
  printf '%s\n' 'Das Leuchtfeuer wurde in dieser Sitzung noch nicht erfolgreich gestartet.' >&2
  exit 1
}
[[ -f "$session_file" && ! -L "$session_file" ]] || {
  printf '%s\n' 'Die aktuelle Workshop-Sitzung ist nicht vorbereitet.' >&2
  exit 1
}
session_id="$(<"$session_file")"
grep -qxF "session_id=${session_id}" "$started" || {
  printf '%s\n' 'Der Leuchtfeuer-Nachweis gehört nicht zur aktuellen Sitzung.' >&2
  exit 1
}
labforge_submit_flag "$expected_content" "$submitted" 'workshop-0106-flag-submitted' \
  'Pruefe die Ausgabe von leuchtfeuer-start noch einmal.' 0640 "$@"
FLAG_EINREICHEN
chmod 0755 /usr/local/bin/flag-einreichen
chown root:root /usr/local/bin/flag-einreichen

bash "${labforge_dir}/labforge-install" \
  --user "$lab_user" --home "$lab_home" --rcfile "$lab_home/.labforge-bashrc"
