#!/usr/bin/env bash
# The fast checks that define "done" for this repo; the Claude Stop hook and CI both run it.
# Usage: scripts/check.sh [yaml|shell|actions]...   (no argument runs every part)
# Tools: pip install --require-hashes -r requirements-dev.txt  (pyyaml, shellcheck, actionlint, zizmor)
# Quiet on success; prints each failing check's output, then the failure list, and exits 1.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

failed=()
run() {
  local name=$1 out
  shift
  if ! out=$("$@" 2>&1); then
    printf '== FAIL: %s\n%s\n' "$name" "$out"
    failed+=("$name")
    return 1
  fi
}

# Every YAML and JSON file GitHub or Claude reads from this repo must parse.
part_yaml() {
  local files
  files=$(git ls-files '*.yml' '*.yaml') || { failed+=("yaml: git ls-files"); return; }
  [[ -n "$files" ]] || { failed+=("yaml: no YAML files found"); return; }
  # shellcheck disable=SC2086  # word-split the file list on purpose
  run "YAML parses" python3 -c 'import sys, yaml
for f in sys.argv[1:]:
    with open(f, encoding="utf-8") as fh:
        yaml.safe_load(fh)' $files
  run "settings.json parses" python3 -m json.tool .claude/settings.json
}

part_shell() {
  local files
  files=$(git ls-files '*.sh') || { failed+=("shell: git ls-files"); return; }
  [[ -n "$files" ]] || { failed+=("shell: no shell scripts found"); return; }
  # shellcheck disable=SC2086
  run "shellcheck" shellcheck $files
}

part_actions() {
  run "actionlint" actionlint
  run "zizmor --offline" zizmor --offline --no-progress .github/workflows
}

parts=("$@")
(( ${#parts[@]} )) || parts=(yaml shell actions)
for p in "${parts[@]}"; do
  case $p in
    yaml|shell|actions) "part_$p" ;;
    *) echo "unknown part: $p (expected yaml, shell or actions)"; exit 2 ;;
  esac
done

if (( ${#failed[@]} )); then
  printf 'Failed: %s\n' "${failed[@]}"
  exit 1
fi
