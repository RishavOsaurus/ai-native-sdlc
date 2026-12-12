---
name: decide
description: Record a cross-cutting architecture decision — switching a library/framework/pattern, splitting a service, changing a core dependency — as a numbered ADR in decisions/, check it against constitution.md, and update CLAUDE.md's Architecture section once it's implemented. Use for structural changes that outlive a single feature, not routine feature work (that's /plan).
---

# Decide

Routine features get a `spec.md`/`plan.md` each and move on. An architecture decision is different: it affects multiple features, outlives any one of them, and needs a rationale trail — otherwise six months from now nobody remembers *why* the team switched, and `CLAUDE.md`'s Architecture section just looks like it changed by itself.

## Prerequisite: jq

The guardrail hooks in `.claude/hooks/` (protected paths, test protection, production gate) read their input with `jq`; in OpenCode, `.opencode/plugins/sdlc-guardrails.js` runs the same scripts. Before anything else, run `command -v jq`. If it isn't found, stop and tell the user plainly: **"jq isn't installed, so the guardrail hooks can't check anything. Edits will be blocked until it's installed."** Offer to install it (Windows: `winget install jqlang.jq`; macOS: `brew install jq`; Debian/Ubuntu: `sudo apt install jq`), and remind them to restart Claude Code (or OpenCode) afterwards so the hooks pick up the new PATH. Don't continue this skill's work until jq is available, unless the user explicitly says to go ahead without it.

## When to use this vs. `/plan`

If the question is "how do I build this feature," that's `/plan`. If the question is "should we change what the codebase is built on/structured around" — a new framework, a new database, a new cross-cutting pattern, splitting a monolith — that's `/decide`. When in doubt: would this decision matter to someone building an unrelated feature next month? If yes, it's a `/decide`.

## Steps

1. Capture, in a short conversation with the user, the standard ADR shape (don't skip any section even if brief):
   - **Context** — what's driving this, what's the actual problem with the status quo
   - **Decision** — what was chosen
   - **Alternatives considered** — what else was on the table and why it lost
   - **Consequences** — what gets easier, what gets harder, what has to migrate
   - **Status** — proposed, accepted, or (for a later record) supersedes decisions/000X
2. Check the decision against `constitution.md`. If it strains or contradicts a principle, say so explicitly and tell the user that also needs a `/constitution` amendment — don't quietly let the two drift apart.
3. Find the next number in `decisions/` (zero-padded, 4 digits) and write `decisions/NNNN-<slug>.md` with the sections above. Numbers are append-only — never reuse or renumber.
4. If the decision is approved and ready to build: hand off to `/plan` + `/implement` for the actual migration work, same as any other change, with the plan referencing this decision record.
5. Once implemented and verified, update `CLAUDE.md`'s Architecture section to reflect the new reality, with a one-line pointer back to `decisions/NNNN-<slug>.md` for "why." Don't leave the old description standing alongside the new one.
6. If a past decision is later reversed or replaced, don't edit or delete the old record — write a new one with Status noting it supersedes the earlier number, and update CLAUDE.md to point at the new one.

## Never

- Don't write an ADR for a routine feature — that's noise; `plan.md` already covers it.
- Don't let `CLAUDE.md` and `decisions/` disagree. If you ever notice they do, fix `CLAUDE.md` to match the latest accepted decision, not the other way around.
