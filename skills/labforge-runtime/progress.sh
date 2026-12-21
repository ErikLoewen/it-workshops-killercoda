#!/usr/bin/env bash
# LabForge progress indicator generator (Fortschrittsstandard v1).
#
#   skills/labforge-runtime/progress.sh ANZAHL POSITION
#
# ANZAHL   number of entries in details.steps of index.json (including the
#          challenge step); intro and finish are not counted.
# POSITION 1-based index of the step, or "intro" or "finish".
#
# Prints two lines above the heading, followed by a blank line.
# Two trailing spaces on the first line provide a Markdown hard line break.
# The bar has 20 characters. Intro is 0/total; finish is total/total.
#
#   skills/labforge-runtime/progress.sh 6 3
#   Schritt 3/6
#   ██████████░░░░░░░░░░
#
#   skills/labforge-runtime/progress.sh --write SCENARIO_DIR
#   inserts or replaces the indicator in intro, every step and finish of
#   the scenario according to index.json.
#
#   skills/labforge-runtime/progress.sh --check [SCENARIO_DIR ...]
#   verifies the indicator of every step file; without arguments: all scenarios.
#
# The indicator shows navigation position only. It never claims that a task
# was solved: that is what the CHECK of the challenge step does.
set -Eeuo pipefail
export LC_ALL=C

bar() {
  local total="$1" position="$2" filled out="" i
  filled=$(( (20 * position + total / 2) / total ))
  for ((i = 0; i < 20; i++)); do
    if ((i < filled)); then out+="█"; else out+="░"; fi
  done
  printf '%s' "${out}"
}

render() {
  local total="$1" position="$2"
  case "${position}" in
    intro) position=0 ;;
    finish) position="${total}" ;;
  esac
  [[ "${total}" =~ ^[1-9][0-9]*$ && "${position}" =~ ^[0-9]+$ ]] &&
    ((position <= total)) || { printf 'Ungueltige Schrittposition.\n' >&2; return 1; }
  printf 'Schritt %s/%s  \n%s\n' "${position}" "${total}" "$(bar "${total}" "${position}")"
}

scenario_files() {
  local scenario="$1"
  jq -r '.details.intro.text // empty' "${scenario}/index.json" || true
  jq -r '.details.steps[].text' "${scenario}/index.json"
  jq -r '.details.finish.text // empty' "${scenario}/index.json" || true
}

update_scenario() {
  local write="$1" scenario="$2" total files=() i file expected=() actual
  total="$(jq '.details.steps | length' "${scenario}/index.json")"
  ((total > 0)) || { printf 'index.json ohne Schritte: %s\n' "${scenario}"; return 1; }
  mapfile -t files < <(scenario_files "${scenario}")
  expected=("$(render "${total}" intro)")
  for ((i = 1; i <= total; i++)); do expected+=("$(render "${total}" "${i}")"); done
  expected+=("$(render "${total}" finish)")
  (( ${#files[@]} == ${#expected[@]} )) || { printf 'Schrittdateien unvollstaendig: %s\n' "${scenario}"; return 1; }
  local status=0
  for i in "${!files[@]}"; do
    file="${scenario}/${files[$i]}"
    [[ -f "${file}" ]] || { printf 'Datei fehlt: %s\n' "${file}"; status=1; continue; }
    if [[ "${write}" == write ]]; then
      if [[ "$(sed -n 1p "${file}")" == Schritt\ * ]]; then
        [[ "$(sed -n 3p "${file}")" == '' && "$(sed -n 4p "${file}")" == '# '* ]] ||
          { printf 'Ungueltiger Fortschrittskopf: %s\n' "${file}"; status=1; continue; }
        {
          printf '%s\n\n' "${expected[$i]}"
          sed -n '4,$p' "${file}"
        } >"${file}.progress.tmp"
      elif [[ "$(sed -n 1p "${file}")" == '# '* && "$(sed -n 3p "${file}")" == '> **Fortschritt:**'* ||
              "$(sed -n 1p "${file}")" == '# '* &&
            "$(sed -n 3p "${file}")" == '> **Navigation:**'* ]]; then
        # replace existing indicator block (one or two blockquote lines)
        local block_end=3
        [[ "$(sed -n 4p "${file}")" == '>'* ]] && block_end=4
        local block_end2="${block_end}"
        [[ "$(sed -n "$((block_end2 + 1))p" "${file}")" == '' ]] && block_end2=$((block_end2 + 1))
        {
          printf '%s\n\n' "${expected[$i]}"
          sed -n '1,2p' "${file}"
          sed -n "$((block_end2 + 1)),\$p" "${file}"
        } >"${file}.progress.tmp"
      else
        [[ "$(sed -n 1p "${file}")" == '# '* && "$(sed -n 2p "${file}")" == '' ]] ||
          { printf 'Ungueltiger Abschnittskopf: %s\n' "${file}"; status=1; continue; }
        {
          printf '%s\n\n' "${expected[$i]}"
          cat "${file}"
        } >"${file}.progress.tmp"
      fi
      mv -f -- "${file}.progress.tmp" "${file}"
    fi
    # verify
    local lines=() n=1
    while IFS= read -r line; do lines+=("$line"); done < <(printf '%s\n' "${expected[$i]}")
    actual="$(sed -n '1,2p' "${file}")"
    if [[ "${actual}" != "${expected[$i]}" ||
          "$(sed -n 3p "${file}")" != '' ||
          "$(sed -n 4p "${file}")" != '# '* ]] ||
       grep -qE '^> \*\*(Fortschritt|Navigation):\*\*|^> Die Anzeige zeigt deine Position' "${file}"; then
      printf 'FORTSCHRITT-ABWEICHUNG: %s\n' "${file}"
      status=1
    fi
  done
  return "${status}"
}

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "${here}/../.." && pwd)"

case "${1:-}" in
  --write)
    shift
    for scenario in "$@"; do update_scenario write "${scenario%/}"; done
    ;;
  --check)
    shift
    if (($# == 0)); then
      mapfile -t all < <(find "${repo}"/kapitel-* -mindepth 2 -maxdepth 2 -name index.json -printf '%h\n' | sort)
      set -- "${all[@]}"
    fi
    status=0
    for scenario in "$@"; do update_scenario check "${scenario%/}" || status=1; done
    exit "${status}"
    ;;
  --help | -h | '')
    sed -n '2,29p' "${BASH_SOURCE[0]}" >&2
    exit 2
    ;;
  *)
    (( $# == 2 )) || { sed -n '2,29p' "${BASH_SOURCE[0]}" >&2; exit 2; }
    render "$@"
    ;;
esac
