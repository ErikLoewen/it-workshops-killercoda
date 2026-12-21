#!/usr/bin/env bash
# LabForge runtime synchronisation (Terminalstandard v1).
#
# Killercoda uploads only files inside a scenario folder. A shared runtime
# therefore cannot be referenced across scenarios; every scenario carries
# its own byte-identical copy of the canonical files in skills/labforge-runtime.
#
#   skills/labforge-runtime/sync.sh          copy canonical files into every scenario
#   skills/labforge-runtime/sync.sh --check  fail if any scenario copy differs
#   skills/labforge-runtime/sync.sh --list   print the mapping
#
# Run after every change to a canonical file. CI and pre-release checks use --check.
set -Eeuo pipefail

readonly here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly repo="$(cd "${here}/../.." && pwd)"
readonly mode="${1:-sync}"

# file name -> relative destination inside the scenario folder
declare -rA destinations=(
  [foreground.sh]="foreground.sh"
  [labforge-session]="assets/labforge/labforge-session"
  [labforge-guard]="assets/labforge/labforge-guard"
  [labforge-install]="assets/labforge/labforge-install"
  [flag-submit.lib]="assets/labforge/flag-submit.lib"
)

mapfile -d '' -t scenarios < <(find "${repo}"/kapitel-* -mindepth 2 -maxdepth 2 -name index.json -print0 | sort -z)
((${#scenarios[@]} > 0)) || { printf 'Keine Szenarien gefunden.\n' >&2; exit 1; }

status=0
for index in "${scenarios[@]}"; do
  scenario="$(dirname -- "${index}")"
  for name in "${!destinations[@]}"; do
    for dest in ${destinations[$name]}; do
      target="${scenario}/${dest}"
      case "${mode}" in
        --list)
          printf '%s -> %s\n' "${name}" "${target#"${repo}"/}"
          continue
          ;;
        --check)
          if ! cmp -s "${here}/${name}" "${target}"; then
            printf 'ABWEICHUNG: %s stimmt nicht mit skills/labforge-runtime/%s ueberein.\n' "${target#"${repo}"/}" "${name}"
            status=1
          fi
          continue
          ;;
        sync)
          if [[ -e "${target}" && ! -f "${target}" ]]; then
            printf 'Ziel ist keine regulaere Datei: %s\n' "${target}" >&2
            exit 1
          fi
          fmode=0644
          [[ "${dest}" == foreground.sh ]] && fmode=0755
          if [[ ! -f "${target}" ]] || ! cmp -s "${here}/${name}" "${target}"; then
            install -D -m "${fmode}" "${here}/${name}" "${target}"
            printf 'aktualisiert: %s\n' "${target#"${repo}"/}"
          elif [[ "$(stat -c '%a' "${target}")" != "${fmode}" ]]; then
            chmod "${fmode}" "${target}"
            printf 'Rechte korrigiert: %s\n' "${target#"${repo}"/}"
          fi
          ;;
        *)
          printf 'Unbekannter Modus: %s (erwartet sync, --check oder --list)\n' "${mode}" >&2
          exit 2
          ;;
      esac
    done
  done
  # Reveal scripts are scenario-specific sources, delivered through the same
  # explicit asset upload as the shared runtime.
  for source in "${scenario}"/reveal-*.sh; do
    [[ -f "${source}" ]] || continue
    target="${scenario}/assets/labforge/$(basename -- "${source}")"
    case "${mode}" in
      --list) printf '%s -> %s\n' "${source#"${repo}"/}" "${target#"${repo}"/}" ;;
      --check)
        if ! cmp -s "${source}" "${target}"; then
          printf 'ABWEICHUNG: %s\n' "${target#"${repo}"/}"
          status=1
        fi
        ;;
      sync) install -D -m 0644 "${source}" "${target}" ;;
    esac
  done
done

if ((status != 0)); then
  printf 'Fuehre skills/labforge-runtime/sync.sh aus, um die Kopien anzugleichen.\n' >&2
fi
exit "${status}"
