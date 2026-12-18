#!/usr/bin/env bash
# The fast checks that define "done" for this repo; the Claude Stop hook and CI both run it.
# Usage: scripts/check.sh [yaml|shell|actions]...   (no argument runs every part)
# Tools: pip install --require-hashes -r requirements-dev.txt  (pyyaml, shellcheck, zizmor) and scripts/install-actionlint.sh <bin dir>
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

# Tracked plus untracked, non-ignored files, so a new broken file fails before it's committed.
# Fills the global array `files`; returns 1 if git fails or nothing matches.
list_files() {
  files=()
  local list
  list=$(git ls-files --cached --others --exclude-standard -- "$@") || return 1
  mapfile -t files <<<"$list"
  [[ -n "${files[0]:-}" ]]
}

# Every YAML and JSON file GitHub or Claude reads from this repo must parse.
part_yaml() {
  list_files '*.yml' '*.yaml' || { failed+=("yaml: no YAML files found"); return; }
  run "YAML parses" python3 -c 'import sys, yaml
for f in sys.argv[1:]:
    with open(f, encoding="utf-8") as fh:
        yaml.safe_load(fh)' "${files[@]}"
  run "settings.json parses" python3 -m json.tool .claude/settings.json
}

part_shell() {
  list_files '*.sh' || { failed+=("shell: no shell scripts found"); return; }
  run "shellcheck" shellcheck "${files[@]}"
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
