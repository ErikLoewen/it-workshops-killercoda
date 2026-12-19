#!/usr/bin/env bash
set -Eeuo pipefail
export LC_ALL=C PATH=/usr/sbin:/usr/bin:/sbin:/bin
state=/var/lib/labforge-0207
station=lf0207-nacht
fail() { printf 'Technischer Prueffehler: %s\n' "$*" >&2; exit 1; }
[[ -f "$state/ready" && $(<"$state/ready") == 0207-v1.0-rc1 ]] || fail 'Uebungsnetz nicht vorbereitet.'
[[ -e "/run/netns/$station" && -e /run/netns/lf0207-hafen && -e /run/netns/lf0207-dach ]] || fail 'Uebungsnetz fehlt.'
if [[ $EUID -eq 0 ]]; then
  # Killercoda may launch CHECK in the host root context: enter the exact
  # participant network/mount context and drop privileges before reading it.
  exec /usr/bin/timeout --kill-after=1s 30s /usr/sbin/ip netns exec "$station" /usr/sbin/runuser -u telegrafist -- \
    /usr/bin/env -i HOME=/home/telegrafist PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C /bin/bash -c \
    '/usr/bin/python3 -I /var/lib/labforge-0207/programs/context.py && exec /usr/bin/python3 -I /var/lib/labforge-0207/programs/check.py'
fi
[[ $(id -un) == telegrafist ]] || fail 'Falscher Pruefbenutzer.'
/usr/bin/python3 -I "$state/programs/context.py" || exit 1
exec /usr/bin/timeout --kill-after=1s 30s /usr/bin/env -i HOME=/home/telegrafist PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C /usr/bin/python3 -I "$state/programs/check.py"
