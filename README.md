# DustyStudy default community files

GitHub uses the files here for any public DustyStudy repository that does
not have its own copy.

- [Security policy](SECURITY.md)
- [Contributing guide](CONTRIBUTING.md)
- [Code of conduct](CODE_OF_CONDUCT.md)
- [Support](SUPPORT.md)
- [Issue templates](.github/ISSUE_TEMPLATE/) and [pull request template](.github/pull_request_template.md)

A repository overrides a file by adding one of the same name. Issue templates
are all-or-nothing: a repository with its own `.github/ISSUE_TEMPLATE` folder
uses none of the templates here.

## Checks and Claude agent setup

These files apply to this repository only; GitHub does not pass them on to
other repositories.

- `scripts/check.sh` runs the fast checks: every YAML file and
  `.claude/settings.json` parse, shellcheck, actionlint and `zizmor --offline`.
  Run one part with `scripts/check.sh yaml|shell|actions`. Install the tools
  with `pip install --require-hashes -r requirements-dev.txt` (the lock is
  built for Linux) and `scripts/install-actionlint.sh <bin dir>`, which
  installs the actionlint release binary checked against a pinned sha256.
- The `Check` workflow runs `scripts/check.sh` on every pull request and push
  to main.
- A Claude Code Stop hook (`.claude/hooks/on-stop.sh`) runs `scripts/check.sh`
  before a cloud session ends a turn and sends failures back to Claude.
- `REVIEW.md` guides Claude Code Review; `.github/CODEOWNERS` marks the paths
  that need a careful read.
- `.claude/settings.json` denies Claude's Edit tool on the hook, the settings
  files and `scripts/check.sh`. That is a guardrail only: shell commands can
  still write those files, so the `Check` workflow is the real gate.
