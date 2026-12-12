---
name: release
description: Final release/deploy gate for a feature or the project — verifies tests pass and the constitution/review are satisfied, runs the deploy command from CLAUDE.md, and logs the shipped feature to CHANGELOG.md. Backed by a deterministic hook, not just a prompt. Use when something has passed /review and is ready to go out.
---

# Release

This is Stage 5 of the SDLC loop: Deploy, release half. Deploys are hard to reverse, so this gate is enforced two ways: this skill asks, and — once set up — a hook blocks the action outright if approval wasn't given. Advisory and deterministic, same as the playbook's build-time guardrails.

## Prerequisite: jq

The guardrail hooks in `.claude/hooks/` (protected paths, test protection, production gate) read their input with `jq`; in OpenCode, `.opencode/plugins/sdlc-guardrails.js` runs the same scripts. Before anything else, run `command -v jq`. If it isn't found, stop and tell the user plainly: **"jq isn't installed, so the guardrail hooks can't check anything. Edits will be blocked until it's installed."** Offer to install it (Windows: `winget install jqlang.jq`; macOS: `brew install jq`; Debian/Ubuntu: `sudo apt install jq`), and remind them to restart Claude Code (or OpenCode) afterwards so the hooks pick up the new PATH. Don't continue this skill's work until jq is available, unless the user explicitly says to go ahead without it.

## First run: no deploy hook yet

If the project has no `.claude/hooks/production-gate.sh`, offer to set one up from `hook-template.sh` and `settings-snippet.json` in this skill's directory, wired to whatever the project calls its production deploy command. Skip this for projects with no real deploy step yet (e.g. a solo prototype) — don't force infrastructure nothing needs.

## Steps

1. Read CLAUDE.md for the deploy command and constitution.md for `mode`.
2. Run the test command; stop and report if anything fails — never deploy on red.
3. Confirm `/review` has run for this diff (or run its checks now if not).
3a. Check `RUNBOOK.md` matches what's shipping: every service, port and setting the change adds or alters is in it, and its health checks pass now. Run them; if one fails or something is missing, stop and fix the runbook (or the app) before deploying, and bump its "Last verified" date once they pass.
3b. If the project has anything runnable, run `./launch.sh` from a clean state (nothing already running) and confirm it starts every service, passes its health checks and prints the address; then stop it with Ctrl+C and confirm it stopped what it started. If `launch.sh` is missing or fails, stop and fix it before deploying: a release nobody can start easily isn't done.
4. If `mode: team`, require the user to confirm sign-off has actually happened — don't assume it.
5. State clearly what the deploy command will do, and ask the user to explicitly confirm before running it, even in solo mode and even if a hook also guards it — the hook is the backstop, not a replacement for asking.
6. Only after confirmation, run the deploy command (setting any approval env var the hook checks for). Report the result plainly; don't retry a failed deploy automatically.
7. On a successful ship, append one line to `CHANGELOG.md` at the project root (create it with a `# Changelog` header if it doesn't exist yet): date, the feature's slug, and a one-sentence summary pulled from `spec.md`'s Problem/Goals — not a dump of the whole diff. This is the one place the scattered `specs/<slug>/` history becomes a readable timeline, so don't skip it even for a small fix.
