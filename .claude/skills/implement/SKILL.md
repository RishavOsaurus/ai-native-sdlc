---
name: implement
description: Execute a feature's specs/<slug>/plan.md "Order of work," honoring its Execution mode (chunked check-ins or a single batch pass), using the commands declared in CLAUDE.md, checking off steps as they're completed and running tests after each. Use after a plan has been accepted via /plan, to actually write the code.
---

# Implement

This is Stage 3 of the SDLC loop: Build, implementation half.

## Prerequisite: jq

The guardrail hooks in `.claude/hooks/` (protected paths, test protection, production gate) read their input with `jq`; in OpenCode, `.opencode/plugins/sdlc-guardrails.js` runs the same scripts. Before anything else, run `command -v jq`. If it isn't found, stop and tell the user plainly: **"jq isn't installed, so the guardrail hooks can't check anything. Edits will be blocked until it's installed."** Offer to install it (Windows: `winget install jqlang.jq`; macOS: `brew install jq`; Debian/Ubuntu: `sudo apt install jq`), and remind them to restart Claude Code (or OpenCode) afterwards so the hooks pick up the new PATH. Don't continue this skill's work until jq is available, unless the user explicitly says to go ahead without it.

## Gate

Require `specs/<slug>/plan.md` to exist. If missing, tell the user to run `/plan` first.

## Steps

1. Don't re-derive commands — use exactly what CLAUDE.md's Commands section states (build/test/lint). If CLAUDE.md has no Commands section, ask rather than guessing.
2. Read `plan.md`'s **Execution mode** before starting (if the field is missing — an older plan.md — treat it as `batch`):
   - **Chunked**: after each step (or small batch) in "Order of work," stop, report what that step did and its test/lint result, and wait for the user to confirm before moving to the next step. Don't batch several steps together just to save a round-trip — that defeats the point of having chosen chunked.
   - **Batch**: work through the whole "Order of work" without stopping between steps — only surface mid-flight if the blocked/stuck-twice condition in step 6 hits. Otherwise the user sees the full structured report at the end, not a stream of per-step updates.
3. Work through `plan.md`'s "Order of work" top to bottom, one step (or a tightly related small batch) at a time. One concern per step — if you notice an unrelated improvement (a messy neighboring function, an inconsistent name, dead code nearby), mention it in your report instead of fixing it inline. Don't rename, reorganize, or reformat files `plan.md` didn't call for.
4. After each meaningful chunk, run the test and lint commands from CLAUDE.md. Fix failures before moving on — don't pile up broken state.
4a. If a step requires adding a new dependency, check its actual latest stable version live (registry/release page) before installing — don't name a version from memory, it may no longer be current. Install latest stable unless the plan already stated a reason to pin older (a compatibility constraint, a known regression); if a reason emerges only now, say so in the report rather than silently picking an old version.
5. For a bug fix: write the failing test first, confirm it fails for the expected reason, commit it, then make it pass without editing that test. A test that predates the fix and wasn't touched by it is the proof the bug is gone.
6. If a step is blocked, ambiguous, or reveals the plan was wrong, stop and report it — that's a signal to revisit `/plan`, not something to guess past. If the same approach fails twice in a row, stop there too: explain what was tried and why it didn't work, and ask, rather than widening the blast radius with a third attempt. This overrides Execution mode — even in `batch`, a genuine blocker surfaces immediately.
7. Don't re-read `spec.md`/`constitution.md` on every step — they were already distilled into `plan.md`. Only go back if a step's intent is genuinely unclear.
7a. **Runbook:** if a step adds or changes anything about running the app (a service, port, setting/env var name, start/stop step, outside service, or a failure you hit and fixed), update `RUNBOOK.md` in the same commit as the code: what runs where, settings, start, health checks, troubleshooting. A new failure mode you diagnosed goes into its Troubleshooting table with symptom, cause and fix. Never put a secret's value in it, only its name.
7b. **Launch script:** `launch.sh` at the repo root starts everything needed to use the app with one command (see `/bootstrap` Step 6 for what it must do). If this step makes the project runnable for the first time and there's no `launch.sh`, create it. If the step changes how the app starts (a service, port, start command, prerequisite or setting it checks for), update `launch.sh` in the same commit as the code and the runbook, then run it once and show that every service came up and its health check passed. A start step that's in `RUNBOOK.md` but not in `launch.sh` (or the other way round) is a bug.
8. Before reporting the work done, re-read your own diff against `plan.md` once — does it actually match what was planned, any leftover debug code, anything you'd flag if someone else had written it? Corrections here are cheap; catching them after `/review` or `/release` is not.
9. Then run the full verification block from CLAUDE.md and show its output — "done" means verified, not just written.
10. If a mistake you're fixing is already noted in CLAUDE.md's "Things Claude gets wrong" and this is the second time it's happened, flag to the user that it's a candidate to become an actual lint rule or hook rather than staying a prose reminder — `/drift` also catches this later, but no need to wait for it.
11. Close out with a structured report, not a loose summary: **files modified** (plain list) · **what changed** (the actual diff, in a sentence or two) · **how it was verified** (the commands run and their real output, never "should work") · **open questions / risks** (anything you're unsure about or couldn't verify — say so plainly rather than letting it pass silently) · **follow-ups** (improvements noticed but intentionally not made, per step 3 — distinct from risks, these are optional nice-to-haves for later). In `chunked` mode this closing report still happens once at the very end, summarizing across all steps — the per-step check-ins along the way are separate from it.
