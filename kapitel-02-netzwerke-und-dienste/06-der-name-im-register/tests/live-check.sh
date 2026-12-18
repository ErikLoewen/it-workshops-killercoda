#!/usr/bin/env bash
# DESTRUCTIVE TO LAB STATE ONLY: explicit opt-in, fresh disposable Ubuntu VM.
# Does not reset or restore the host. Do not execute on a workstation.
set -Eeuo pipefail
export LC_ALL=C PATH=/usr/sbin:/usr/bin:/sbin:/bin
cd "$(dirname "$0")/.."
[[ "${1:-}" == --fresh-disposable-vm && $EUID -eq 0 ]] || {
  echo "Nur frische Wegwerf-VM als root: $0 --fresh-disposable-vm" >&2; exit 64;
}
[[ ! -e /var/lib/labforge-0206 && ! -e /etc/netns/lf0206-nacht && ! -e /run/netns/lf0206-nacht ]] || {
  echo 'Keine frische Umgebung; Test abgebrochen.' >&2; exit 1;
}
snapshot() {
  for f in /etc/hosts /etc/nsswitch.conf /etc/resolv.conf; do
    readlink -f "$f"
    stat -Lc '%d:%i:%u:%g:%a' "$f"
    sha256sum "$f"
  done
}
before=$(snapshot)
./setup.sh
state=/var/lib/labforge-0206
as_lab() {
  /usr/bin/timeout --kill-after=1s 30s /usr/sbin/ip netns exec lf0206-nacht /usr/sbin/runuser -u telegrafist -- \
    /usr/bin/env -i HOME=/home/telegrafist LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin "$@"
}
guard() { as_lab /usr/bin/python3 -I "$state/programs/context.py"; }
# Never write if the inode/namespace/UID guard does not pass in the same process.
write_hosts() {
  as_lab /bin/bash -c '/usr/bin/python3 -I /var/lib/labforge-0206/programs/context.py && cat > /etc/hosts'
}
expect_fail() {
  if "$@"; then echo 'Unerwarteter Erfolg.' >&2; exit 1; fi
}
guard
[[ "$(snapshot)" == "$before" ]]
expect_fail ./verify.sh
expect_fail as_lab /usr/bin/test -w /etc/resolv.conf
expect_fail as_lab /usr/bin/test -w /etc/nsswitch.conf
expect_fail as_lab /usr/bin/test -w "$state/programs/check.py"
[[ $(as_lab /usr/bin/dig -r @10.26.2.20 xebico.example A +short +time=1 +tries=1) == 10.26.2.26 ]]
[[ $(as_lab /usr/bin/dig -r @10.26.2.20 xebico.example A +short +tcp +time=1 +tries=1) == 10.26.2.26 ]]
[[ $(as_lab /usr/bin/getent hosts xebico.example | awk '{print $1}') == 10.26.2.20 ]]
[[ $(as_lab /usr/bin/curl -q --noproxy '*' --max-time 3 -sS http://10.26.2.26:4282/status) == 'XEBICO // LEITUNG BEREIT' ]]
expect_fail as_lab /usr/bin/curl -q --noproxy '*' --max-time 3 -sS http://xebico.example:4282/status
write_hosts <<'HOSTS'
127.0.0.1 localhost
10.26.1.10 nachtstation
10.26.2.26 status.xebico.example
10.26.2.20 xebico.example
HOSTS
expect_fail ./verify.sh
write_hosts <<'HOSTS'
127.0.0.1 localhost
10.26.1.10 nachtstation
10.26.2.26 status.xebico.example xebico.example
HOSTS
./verify.sh
as_lab /bin/bash -c '/usr/bin/python3 -I /var/lib/labforge-0206/programs/context.py && /usr/bin/python3 -I /var/lib/labforge-0206/programs/check.py'
checksum=$(sha256sum /etc/netns/lf0206-nacht/hosts)
./verify.sh
[[ "$(sha256sum /etc/netns/lf0206-nacht/hosts)" == "$checksum" ]]
./setup.sh
[[ "$(sha256sum /etc/netns/lf0206-nacht/hosts)" == "$checksum" ]]
./verify.sh
write_hosts <<'HOSTS'
127.0.0.1 localhost
10.26.1.10 nachtstation
HOSTS
./verify.sh
[[ "$(snapshot)" == "$before" ]]
printf 'Live-Test erfolgreich; Lab im DNS-Fallback-Endzustand. Frische Sitzung fuer Teilnehmer starten.\n'
