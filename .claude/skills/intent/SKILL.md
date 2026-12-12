---
name: intent
description: Capture a raw idea, ticket, or complaint as intent.md — the problem, proposed outcome, affected users/systems, constraints, and open questions, in the originator's own words, with no implementation detail. Use at the very start of new work, before any spec or plan exists.
---

# Intent

This is Stage 1 of the SDLC loop: Plan. The goal is to get an idea into a version-controlled, machine-actionable file fast — minutes, not a refinement meeting — without losing what the person actually meant.

## Prerequisite: jq

The guardrail hooks in `.claude/hooks/` (protected paths, test protection, production gate) read their input with `jq`; in OpenCode, `.opencode/plugins/sdlc-guardrails.js` runs the same scripts. Before anything else, run `command -v jq`. If it isn't found, stop and tell the user plainly: **"jq isn't installed, so the guardrail hooks can't check anything. Edits will be blocked until it's installed."** Offer to install it (Windows: `winget install jqlang.jq`; macOS: `brew install jq`; Debian/Ubuntu: `sudo apt install jq`), and remind them to restart Claude Code (or OpenCode) afterwards so the hooks pick up the new PATH. Don't continue this skill's work until jq is available, unless the user explicitly says to go ahead without it.

## Steps

1. Ask the person describing the idea: what's broken or missing today, who's affected, what "better" looks like, and anything explicitly out of scope. No formal language required — take it in their own words and shape it.
2. Ask only the clarifying questions an analyst would ask (scope, users, constraints, success criteria) — don't interrogate past what's needed to make the idea concrete.
3. Derive a short kebab-case slug, create `intent/<slug>.md` (or `specs/<slug>/intent.md` if the project already has a `specs/` layout), with sections:
   - **Problem**
   - **Proposed outcome**
   - **Affected users and systems**
   - **Constraints**
   - **Open questions**
4. Show the result to the originator and let them correct anything misunderstood before treating it as final.

## Next

Once accepted, `/specify` turns this into a spec.md. Don't skip straight to coding from an intent.md — that's what the design stage is for, even when the gap feels obvious.
