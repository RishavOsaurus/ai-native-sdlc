---
name: drift
description: Scan for stale CLAUDE.md content (including drift against decisions/), repeated "things Claude gets wrong" entries that should become real checks, and abandoned intent/spec/plan files, then propose small cleanup fixes. Use periodically (e.g. before a release, or weekly on an active project) — safe to run on any project including one with little or no code yet, in which case it just reports nothing to do.
---

# Drift

This is Stage 6 of the SDLC loop: Maintain, the non-reactive half. Traditional maintenance waits for someone to notice rot; this closes the loop by checking for it on a cadence instead. Nothing here blocks anyone — it reports, and a human decides what to act on.

## Prerequisite: jq

The guardrail hooks in `.claude/hooks/` (protected paths, test protection, production gate) read their input with `jq`; in OpenCode, `.opencode/plugins/sdlc-guardrails.js` runs the same scripts. Before anything else, run `command -v jq`. If it isn't found, stop and tell the user plainly: **"jq isn't installed, so the guardrail hooks can't check anything. Edits will be blocked until it's installed."** Offer to install it (Windows: `winget install jqlang.jq`; macOS: `brew install jq`; Debian/Ubuntu: `sudo apt install jq`), and remind them to restart Claude Code (or OpenCode) afterwards so the hooks pick up the new PATH. Don't continue this skill's work until jq is available, unless the user explicitly says to go ahead without it.

## Checks

1. **CLAUDE.md accuracy**: do the Commands actually still work (do the referenced scripts/files still exist)? Does the Architecture section still match the real directory layout (compare what it claims against what's actually there)? If the root `CLAUDE.md` has grown past ~1 page, flag that area-specific detail should move into a nested `CLAUDE.md` (e.g. `api/CLAUDE.md`) instead. Flag mismatches — don't silently rewrite.
2. **"Things Claude gets wrong" promotion**: any entry that's been hit more than once should be flagged as a candidate to become an actual lint rule or hook instead of a prose reminder (per the mechanical-enforcement principle — a rule enforced in text only is a rule that gets missed).
3. **Abandoned artifacts**: any `intent/*.md` or `specs/<slug>/intent.md` with no corresponding `specs/<slug>/spec.md`, or any `plan.md` whose tasks were never implemented. Flag as "still intended?" rather than deleting — the user decides whether to resume or close it.
4. **REVIEW.md drift**: if review findings keep citing something REVIEW.md doesn't cover, flag it as a candidate pass to add.
5. **File size (only if CLAUDE.md's Conventions declares a guideline)**: list files over that line count. Advisory only — never block an edit over this, just surface it for a human to judge (a generated file or fixture may be a legitimate exception).
6. **Architecture vs. decisions drift**: does `CLAUDE.md`'s Architecture section contradict the latest `Accepted` record in `decisions/`? This happens when a decision was implemented but `/decide`'s final step (updating CLAUDE.md) got skipped. Flag it — don't silently patch CLAUDE.md yourself, since the right wording is the decision record's call, not a guess.
7. **Runbook accuracy**: if `RUNBOOK.md` exists, compare it against the code: ports in its "What runs where" table vs. the configs (e.g. `vite.config.ts`, server `PORT`), setting names vs. what `server/src/index.ts` reads from `process.env` (names only, never read `.env`), start commands vs. `package.json` scripts. Flag anything missing or stale, and a "Last verified" date older than the last shipped feature. If it doesn't exist, flag that one should be created.
8. **Launch script**: if the project has anything runnable, `launch.sh` should exist at the root. Compare it against `RUNBOOK.md`'s Start section and the configs: every service, port, start command and prerequisite in one should be in the other. Flag anything missing or stale, and flag a missing `launch.sh` as something to create (`/bootstrap` Step 6 says what it must do).

## On an empty or near-empty project

Report plainly that there's nothing to check yet (no CLAUDE.md content to go stale, no artifacts to abandon) and stop — don't invent findings to justify the run.

## Output

A short report grouped by check, each item with a suggested fix. Don't auto-apply anything — open the fix as a proposed diff for the user to accept, the same way any other change goes through `/review`.
