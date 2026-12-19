#!/usr/bin/env bash
# Explicitly only for a fresh disposable Ubuntu lab VM. Never normal workstations.
set -Eeuo pipefail
[[ ${1:-} == --fresh-disposable-vm && $EUID -eq 0 ]] || {
    echo 'Only root in a fresh disposable VM with --fresh-disposable-vm.' >&2; exit 1;
}
cd "$(dirname "$0")/.."
state=/var/lib/labforge-0207
[[ ! -e "$state" && ! -e /run/netns/lf0207-nacht ]] || { echo 'Fresh VM required.' >&2; exit 1; }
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
    /usr/bin/timeout --kill-after=1s 12s /usr/sbin/ip netns exec lf0207-nacht /usr/sbin/runuser -u telegrafist -- \
        /usr/bin/env -i HOME=/home/telegrafist PATH=/var/lib/labforge-0207/bin:/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C "$@"
}
work=/home/telegrafist/nachtstation
http_code() { u /usr/bin/curl -q --noproxy '*' -sS --max-time 3 -o /dev/null -w '%{http_code}' "$1"; }
expect_fail() {
    if "$@"; then echo "Unexpected success: $*" >&2; exit 1; fi
}
u /usr/bin/python3 -I "$state/programs/context.py"
u /usr/bin/dig -r @10.26.2.20 xebico.example A +short | grep -Fx 10.26.2.26
u /usr/bin/dig -r @10.26.2.20 xebico.example A +tcp +short | grep -Fx 10.26.2.26
u /usr/bin/getent hosts status.xebico.example | grep -F 10.26.2.26
u /usr/bin/ping -n -c 3 -W 1 10.26.2.26
[[ $(http_code http://status.xebico.example:4282/status) == 200 ]]
u dienstctl pruefdienst status | grep -F 'Prozess: nicht aktiv'
u dienstctl nachtzentrale status | grep -F 'Prozess: aktiv'
[[ $(http_code http://127.0.0.1:4281/status) == 502 ]]
expect_fail ./verify.sh
u cp "$work/dienste/pruefdienst.conf" "$work/dienste/pruefdienst.conf.bak"
u sed -i 's/^UPSTREAM_PORT=abc$/UPSTREAM_PORT=4282/' "$work/dienste/pruefdienst.conf"
u dienstctl pruefdienst check-config
u dienstctl pruefdienst start
[[ $(http_code http://127.0.0.1:4280/status) == 200 ]]
expect_fail ./verify.sh
u cp "$work/dienste/nachtzentrale.conf" "$work/dienste/nachtzentrale.conf.bak"
u sed -i 's/^UPSTREAM_PORT=4283$/UPSTREAM_PORT=4282/' "$work/dienste/nachtzentrale.conf"
u dienstctl nachtzentrale check-config
[[ $(http_code http://127.0.0.1:4281/status) == 502 ]]
expect_fail ./verify.sh
u dienstctl nachtzentrale restart
u /usr/bin/curl -q --noproxy '*' -fsS --max-time 3 http://127.0.0.1:4281/nachricht | grep -F 'DER BERICHT IST RICHTIG.'
./verify.sh
./verify.sh
u sed -i 's/^UPSTREAM_PORT=4282$/UPSTREAM_PORT=abc/' "$work/dienste/nachtzentrale.conf"
expect_fail u dienstctl nachtzentrale restart
[[ $(http_code http://127.0.0.1:4281/status) == 200 ]]
u sed -i 's/^UPSTREAM_PORT=abc$/UPSTREAM_PORT=4282/' "$work/dienste/nachtzentrale.conf"
u dienstctl nachtzentrale check-config
u dienstctl nachtzentrale stop
u dienstctl nachtzentrale start
./verify.sh
./setup.sh
./verify.sh
[[ "$(snapshot)" == "$before" ]] || { echo 'Host state changed.' >&2; exit 1; }
echo 'Full VM integration checks successful. Discard this disposable VM after testing.'
