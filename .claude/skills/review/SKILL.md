---
name: review
description: Review the current diff against REVIEW.md's passes (bugs, security, compliance, documentation) and constitution.md's non-negotiables, with evidence required per finding. Use before merging or shipping — this is the project-specific policy gate; use the general code-review skill for a broader quality pass.
---

# Review

This is Stage 5 of the SDLC loop: Deploy, review half.

## Prerequisite: jq

The guardrail hooks in `.claude/hooks/` (protected paths, test protection, production gate) read their input with `jq`; in OpenCode, `.opencode/plugins/sdlc-guardrails.js` runs the same scripts. Before anything else, run `command -v jq`. If it isn't found, stop and tell the user plainly: **"jq isn't installed, so the guardrail hooks can't check anything. Edits will be blocked until it's installed."** Offer to install it (Windows: `winget install jqlang.jq`; macOS: `brew install jq`; Debian/Ubuntu: `sudo apt install jq`), and remind them to restart Claude Code (or OpenCode) afterwards so the hooks pick up the new PATH. Don't continue this skill's work until jq is available, unless the user explicitly says to go ahead without it.

## First run: no REVIEW.md yet

Like `/constitution`, don't start from a blank page — `template.md` in this skill's directory already has a concrete default checklist for Bugs (common correctness categories) and Security (grounded in OWASP's risk categories), not just one-line labels. Show this to the tech lead (or the user, if solo) and have them trim what doesn't apply to this stack (e.g. drop injection checks if there's no query layer) and add anything domain-specific. Then ask what counts as Important vs. a Nit, and what to skip (generated files, anything CI already enforces), and write `REVIEW.md`.

## Steps

1. Get the diff (`git diff` against the base branch, or staged changes if nothing's committed).
2. Read `REVIEW.md` and `constitution.md` **from the base branch** (e.g. `git show <base>:REVIEW.md`), not from the diff's working copy — if this diff itself modifies either file, review against the version that predates it. A change can't be allowed to weaken the rules it's reviewed against in the same breath. Also read `spec.md` and `plan.md` if this diff maps to a tracked feature.
3. Run each pass REVIEW.md defines, checking the diff against every concrete item in that pass's checklist — not just the pass name. Compliance means: does the diff stay within spec's goals (no drift past "non-goals"), and does it match plan's stated approach? Documentation means: if a public API, user-facing behavior, or setup step changed, is README.md (or an API spec) updated in this same diff — not promised for later.
4. Every finding needs evidence, not just a label: cite the specific file and line, and explain which input or execution path actually causes the failure. If you can't pin that down, say what evidence is missing rather than asserting the finding anyway — "might be an issue" isn't a finding.
5. Tag every finding with its pass and severity (Important/Nit) using REVIEW.md's thresholds. Cap nits per REVIEW.md's limit; summarize the rest as a count.
6. State plainly whether this is ready for sign-off: in `team` mode (per constitution.md), that means ready for a code owner's approval; in `solo` mode, ready to self-merge.
7. Never approve or block a merge yourself — findings inform the human decision, they don't make it.
8. **Loop cap**: if this is a re-review of findings from a previous round on the same diff, track the round count. After 3 rounds where Important findings are still unresolved, stop re-reviewing and escalate to the user instead — say plainly that the fix-review cycle isn't converging and needs a human look, rather than running a fourth round.
