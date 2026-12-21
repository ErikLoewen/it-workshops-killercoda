#!/usr/bin/env bash
set -Eeuo pipefail
readonly lab_user="waerter"
readonly lab_home="/home/${lab_user}"
readonly panel="${lab_home}/leuchtturm/flur/schalttafel"
readonly asset="/tmp/workshop-0105-assets/flag-einreichen"
fail() { printf 'Setup-Fehler: %s\n' "$1" >&2; exit 1; }
readonly labforge_rcfile="${lab_home}/.labforge-bashrc"

# Terminalstandard v1: Die Laufzeitdateien liegen im hochgeladenen Asset-Ordner.
labforge_dir=""
for _ in {1..60}; do
  if [[ -f "/tmp/workshop-0105-assets/labforge/labforge-install" ]]; then
    labforge_dir="/tmp/workshop-0105-assets/labforge"
    break
  fi
  sleep 0.5
done
[[ -n "${labforge_dir}" ]] ||
  fail "Die Terminal-Laufzeitdateien wurden nicht als Asset gefunden."
for account in waerter nachtwache mrs_ah; do
  getent group "${account}" >/dev/null 2>&1 || groupadd "${account}"
  if ! id "${account}" >/dev/null 2>&1; then
    useradd --create-home --shell /bin/bash --gid "${account}" "${account}"
  fi
  usermod --shell /bin/bash --gid "${account}" "${account}"
done
printf '%s\n' 'nachtwache:sturmlicht' 'mrs_ah:tabitha' | chpasswd
printf '%s\n' 'leuchtturm' >/etc/hostname
hostname leuchtturm 2>/dev/null || true
rm -rf -- "${lab_home}/leuchtturm"
install -d -m 0755 -o waerter -g waerter "${panel}"
cat >"${panel}/signaltest" <<'SCRIPT'
#!/usr/bin/env bash
set -Eeuo pipefail
printf '%s\n' 'Signalprüfung erfolgreich: Die Schalttafel reagiert.'
SCRIPT
cat >"${panel}/uebergabe-chat.log" <<'LOG'
Nachtwache: Das Übergabekennwort lautet: sturmlicht
Ich ändere es nach der Schicht.
LOG
cat >"/home/nachtwache/dienst-chat.log" <<'LOG'
Nachtwache: Tabitha, die Schalttafel hat deine letzte Nachricht übernommen.
Mrs. A. H.: Gut. Ich prüfe sie später selbst.
LOG
cat >"/home/nachtwache/sicherheitsnotiz.log" <<'LOG'
Waerter: An euch beide: Vornamen eignen sich nicht als Passworte.
Verwendet sichere Kennworte und schreibt Zugangsdaten nicht in Nachrichten.
LOG
cat >"/home/mrs_ah/letzte-nachricht" <<'SCRIPT'
#!/usr/bin/env bash
set -Eeuo pipefail
printf '%s\n' 'Die Schalttafel entriegelt die nächste Spur:'
printf '%s\n' 'FLAG{mrs_a_h_war_nie_ihr_name}'
SCRIPT
chown waerter:waerter "${panel}/signaltest"
chown nachtwache:nachtwache "${panel}/uebergabe-chat.log"
chown mrs_ah:mrs_ah "/home/nachtwache/dienst-chat.log"
chown waerter:waerter "/home/nachtwache/sicherheitsnotiz.log"
chown mrs_ah:mrs_ah "/home/mrs_ah/letzte-nachricht"
chmod 0644 "${panel}/signaltest" "${panel}/uebergabe-chat.log" \
  "/home/nachtwache/dienst-chat.log" "/home/nachtwache/sicherheitsnotiz.log" \
  "/home/mrs_ah/letzte-nachricht"
chmod 0755 "${lab_home}/leuchtturm" "${lab_home}/leuchtturm/flur" "${panel}"
chmod 0755 "${lab_home}"
chmod 0750 "/home/nachtwache" "/home/mrs_ah"
rm -f -- "/home/mrs_ah/.flag-submitted"
[[ -f "${asset}" && ! -L "${asset}" ]] || fail "flag-einreichen fehlt."
install -m 0755 -o root -g root "${asset}" /usr/local/bin/flag-einreichen
cat >"${lab_home}/.labforge-bashrc" <<PROFILE
if [[ -f "\${HOME}/.bashrc" ]]; then source "\${HOME}/.bashrc"; fi
cd "${panel}"
clear 2>/dev/null || printf '\\033[2J\\033[H'
if [[ -n "\${LABFORGE_NOTICE:-}" ]]; then printf '%s\n' "\${LABFORGE_NOTICE}"; fi
true
PROFILE
cat >"${lab_home}/.bashrc" <<'BASHRC'
PS1='\u@\h:\w\$ '
eval "$(dircolors -b)"
alias ls='ls --color=auto'
BASHRC
for account in nachtwache mrs_ah; do
  cat >"/home/${account}/.bash_profile" <<'PROFILE'
if [[ -f "${HOME}/.bashrc" ]]; then source "${HOME}/.bashrc"; fi
cd "${HOME}"
PROFILE
  cat >"/home/${account}/.bashrc" <<'BASHRC'
PS1='\u@\h:\w\$ '
eval "$(dircolors -b)"
alias ls='ls --color=auto'
BASHRC
done
chown waerter:waerter "${labforge_rcfile}" "${lab_home}/.bashrc"
chmod 0644 "${labforge_rcfile}" "${lab_home}/.bashrc"
chown nachtwache:nachtwache /home/nachtwache/.bash_profile /home/nachtwache/.bashrc
chown mrs_ah:mrs_ah /home/mrs_ah/.bash_profile /home/mrs_ah/.bashrc
[[ "$(stat -c '%U:%G:%a' "${panel}/signaltest")" == "waerter:waerter:644" ]] ||
  fail "signaltest besitzt einen falschen Ausgangszustand."
[[ "$(stat -c '%U:%G:%a' "/home/nachtwache/dienst-chat.log")" == "mrs_ah:mrs_ah:644" ]] ||
  fail "dienst-chat.log besitzt einen falschen Ausgangszustand."
[[ "$(stat -c '%U:%G:%a' "/home/nachtwache/sicherheitsnotiz.log")" == "waerter:waerter:644" ]] ||
  fail "sicherheitsnotiz.log besitzt einen falschen Ausgangszustand."
[[ "$(stat -c '%U:%G:%a' "/home/mrs_ah/letzte-nachricht")" == "mrs_ah:mrs_ah:644" ]] ||
  fail "letzte-nachricht besitzt einen falschen Ausgangszustand."
bash "${labforge_dir}/labforge-install" \
  --user "${lab_user}" --home "${lab_home}" --rcfile "${labforge_rcfile}"
