# Review guide

Read by Claude Code Review and `/code-review` for this repository only. REVIEW.md is
not a community health file, so other DustyStudy repositories do not inherit it.

This repo holds the default community health files (SECURITY.md, CONTRIBUTING.md,
CODE_OF_CONDUCT.md, SUPPORT.md, issue templates and the pull request template) that
every public DustyStudy repository without its own copy uses. A bad change here
changes all of those repositories at once. It holds no reusable workflows today;
its only workflow is `check.yml`, which checks this repo.

## Important

Mark these Important, each with file and line evidence:

- Any change to SECURITY.md or `.github/ISSUE_TEMPLATE/config.yml` that sends
  vulnerability reports anywhere public (a public issue, discussion or email list),
  drops the private "Report a vulnerability" route, or re-enables blank issues so a
  reporter can skip the security contact link.
- An issue or PR template that asks for, or invites pasting, secrets, credentials,
  account IDs, real findings or logs with customer data.
- A PR template change that removes a checklist line (CI passes, tests, no secrets,
  docs match, CHANGELOG) without saying why.
- A broken or moved default file: a YAML template that no longer parses, a renamed
  file, or a link that now points nowhere. Every repo falls back to it silently.
- Any workflow change that widens `permissions`, removes or weakens harden-runner,
  drops `persist-credentials: false`, uses an action not pinned to a full commit SHA,
  adds `pull_request_target` or a `${{ }}` expression inside `run:`, or adds an `if:`
  that can skip the `Check` job.
- If a reusable workflow (`on: workflow_call`) is ever added here: a change that
  weakens a scan, makes it pass when it should fail, widens permissions, or changes
  its inputs, outputs, secrets or job names in a way that breaks callers.
- Changes to the checks themselves (`scripts/check.sh`, `.claude/hooks/`,
  `.claude/settings.json`, `requirements-dev.*`, `check.yml`) that check less, skip a
  part, or swallow a failure. Review these even though `check.sh` passes.
- Any exploitable trust-boundary or authorization flaw.

## What changed before

- #3 turned off Claude Code attribution in `.claude/settings.json`; a change that
  turns it back on (non-empty `attribution`) is a regression.
- #1/#2 set up the shared files and README links; keep the README list in step
  with the files that exist.

## Skip

- The repetitive hash lines in `requirements-dev.txt`. Still review every package or
  version that is added or changed there, and the pinned version and sha256 in
  `scripts/install-actionlint.sh`: `--require-hashes` passes for whatever is pinned.
- Findings actionlint, zizmor, shellcheck or the YAML parse already report. A passing
  tool never ends the review of what a change does.
- Wording and tone of the community files unless the meaning changes.

## Nits

Report at most 5 nits per review. If there are more, say how many were left out.
