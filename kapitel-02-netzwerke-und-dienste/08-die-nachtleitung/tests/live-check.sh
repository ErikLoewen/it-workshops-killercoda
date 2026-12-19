#!/usr/bin/env bash
# Explicitly only for a fresh disposable Ubuntu lab VM. Never normal workstations.
set -Eeuo pipefail
[[ ${1:-} == --fresh-disposable-vm && $EUID -eq 0 ]] || {
    echo 'Only root in a fresh disposable VM with --fresh-disposable-vm.' >&2; exit 1;
}
cd "$(dirname "$0")/.."
state=/var/lib/labforge-0208
[[ ! -e "$state" && ! -e /run/netns/lf0208-nacht ]] || { echo 'Fresh VM required.' >&2; exit 1; }
snapshot() {
    for f in /etc/hosts /etc/nsswitch.conf /etc/resolv.conf; do
        stat -Lc '%d:%i:%u:%g:%a' "$f"
        sha256sum "$f"
    done
    ip -j route show table all
}
before=$(snapshot)
./setup.sh
u() {
    /usr/bin/timeout --kill-after=1s 12s /usr/sbin/ip netns exec lf0208-nacht /usr/sbin/runuser -u telegrafist -- \
        /usr/bin/env -i HOME=/home/telegrafist PATH=/var/lib/labforge-0208/bin:/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C "$@"
}
work=/home/telegrafist/nachtstation
http_code() { u /usr/bin/curl -q --noproxy '*' -sS --max-time 3 -o /dev/null -w '%{http_code}' "$1"; }
expect_fail() {
    if "$@"; then echo "Unexpected success: $*" >&2; exit 1; fi
}
expect_no_listener() {
    local rc=0
    http_code "$1" >/dev/null 2>&1 || rc=$?
    [[ $rc == 7 ]]
}
# Initial faults. Only hosts is writable; context and protected resolvers intact.
u /usr/bin/python3 -I "$state/programs/context.py"
u test -w /etc/hosts
expect_fail u test -w /etc/nsswitch.conf
expect_fail u test -w /etc/resolv.conf
expect_fail u test -w /etc/netns/lf0208-nacht
u /usr/bin/dig -r @10.26.2.20 xebico.example A +short | grep -Fx 10.26.2.26
u /usr/bin/dig -r @10.26.2.20 xebico.example A +tcp +short | grep -Fx 10.26.2.26
u /usr/bin/getent hosts status.xebico.example | grep -F 10.26.2.26
u /usr/bin/getent hosts xebico.example | grep -F 10.26.2.20
u /usr/bin/ping -n -c 3 -W 1 10.26.2.26
[[ $(http_code http://status.xebico.example:4282/status) == 200 ]]
expect_no_listener http://xebico.example:4282/status
u dienstctl pruefdienst status | grep -F 'kontrolliert gestoppt'
u dienstctl nachtzentrale status | grep -F 'Prozess: aktiv'
expect_no_listener http://127.0.0.1:4280/status
[[ $(http_code http://127.0.0.1:4281/status) == 502 ]]
expect_fail ./verify.sh
# Alternate repair order: probe first, still 502 until name fixed.
u dienstctl pruefdienst check-config
u dienstctl pruefdienst start
[[ $(http_code http://127.0.0.1:4280/status) == 502 ]]
expect_fail ./verify.sh
# In-place write to the mounted Lab file, not sed -i or global hosts.
u cp /etc/hosts /home/telegrafist/hosts-ausgang.txt
u bash -c 'sed "s/^10.26.2.20 xebico.example$/10.26.2.26 xebico.example/" /etc/hosts > "$HOME/hosts-entwurf.txt"; cat "$HOME/hosts-entwurf.txt" > /etc/hosts'
u /usr/bin/python3 -I "$state/programs/context.py"
u /usr/bin/getent hosts xebico.example | grep -F 10.26.2.26
[[ $(http_code http://127.0.0.1:4280/status) == 200 ]]
[[ $(http_code http://127.0.0.1:4281/status) == 502 ]]
expect_fail ./verify.sh
# A corrected file without restart is still nonfunctional.
u cp "$work/dienste/nachtzentrale.conf" "$work/dienste/nachtzentrale.conf.bak"
u sed -i 's/^UPSTREAM_PORT=4283$/UPSTREAM_PORT=4282/' "$work/dienste/nachtzentrale.conf"
u dienstctl nachtzentrale check-config
[[ $(http_code http://127.0.0.1:4281/status) == 502 ]]
expect_fail ./verify.sh
u dienstctl nachtzentrale restart
[[ $(http_code http://127.0.0.1:4281/status) == 200 ]]
u /usr/bin/curl -q --noproxy '*' -fsS --max-time 3 http://127.0.0.1:4281/nachricht | grep -Fx 'KONTAKTADRESSE: 10.26.1.10'
u /usr/bin/curl -q --noproxy '*' -fsS --max-time 3 http://127.0.0.1:4281/nachricht | grep -Fx 'OBJEKT: SOL-III'
./verify.sh
./verify.sh
# Both service states are required.
u dienstctl pruefdienst stop
expect_fail ./verify.sh
u dienstctl pruefdienst start
./verify.sh
# Alternative valid removal of bad override, with DNS fallback and same inode.
u bash -c 'grep -v "^10.26.2.26 xebico.example$" /etc/hosts > "$HOME/hosts-entwurf.txt"; cat "$HOME/hosts-entwurf.txt" > /etc/hosts'
u /usr/bin/getent hosts xebico.example | grep -F 10.26.2.26
./verify.sh
# Wrong destination and invalid restart must not kill a good process.
u sed -i 's/^UPSTREAM_PORT=4282$/UPSTREAM_PORT=abc/' "$work/dienste/nachtzentrale.conf"
expect_fail u dienstctl nachtzentrale restart
[[ $(http_code http://127.0.0.1:4281/status) == 200 ]]
expect_fail ./verify.sh
u sed -i 's/^UPSTREAM_PORT=abc$/UPSTREAM_PORT=4282/' "$work/dienste/nachtzentrale.conf"
u dienstctl nachtzentrale check-config
u dienstctl nachtzentrale stop
u dienstctl nachtzentrale start
./verify.sh
./setup.sh
./verify.sh
[[ "$(snapshot)" == "$before" ]] || { echo 'Host state changed.' >&2; exit 1; }
echo 'Full VM integration checks successful. Discard this disposable VM after testing.'
