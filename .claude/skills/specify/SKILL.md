---
name: specify
description: Turn an accepted intent.md (or a direct feature request, for quick solo work) into specs/<slug>/spec.md — requirements and design combined, with user stories and acceptance criteria, no implementation detail. Use after /intent, before any planning or coding.
---

# Specify

This is Stage 2 of the SDLC loop: Design. A spec answers "what should exist and why," never "how to build it" — that's `/plan`'s job (via Claude Code's native plan mode). Keep it scoped to one feature so later stages only ever load this one small file.

## Prerequisite: jq

The guardrail hooks in `.claude/hooks/` (protected paths, test protection, production gate) read their input with `jq`; in OpenCode, `.opencode/plugins/sdlc-guardrails.js` runs the same scripts. Before anything else, run `command -v jq`. If it isn't found, stop and tell the user plainly: **"jq isn't installed, so the guardrail hooks can't check anything. Edits will be blocked until it's installed."** Offer to install it (Windows: `winget install jqlang.jq`; macOS: `brew install jq`; Debian/Ubuntu: `sudo apt install jq`), and remind them to restart Claude Code (or OpenCode) afterwards so the hooks pick up the new PATH. Don't continue this skill's work until jq is available, unless the user explicitly says to go ahead without it.

## Gate

Check `constitution.md` exists at the project root. If missing, tell the user to run `/constitution` first.

If an `intent/<slug>.md` (or `specs/<slug>/intent.md`) exists for this work, use it as the source. If there's no intent file and the user just wants to move fast (solo, small change), work directly from their request — don't force the intent step when it would just be bureaucracy for a one-line fix.

## Steps

1. Reuse the slug from the intent file if one exists; otherwise derive a short kebab-case one.
2. Create `specs/<slug>/spec.md` with sections:
   - **Problem** (carried from intent.md if present)
   - **Goals**
   - **Non-goals** — explicitly out of scope, to stop scope creep later
   - **User stories**
   - **Acceptance criteria** — concrete, checkable conditions for "done"
3. Check the draft against `constitution.md`. If a goal would need violating a principle, flag it to the user instead of quietly working around it.
4. Only ask clarifying questions when something is genuinely blocking — not over every detail.
5. Keep it under ~1 page. If it's getting long, the feature is probably two — say so.
