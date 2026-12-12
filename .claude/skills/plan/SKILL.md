---
name: plan
description: Start (or resume) a Claude Code plan-mode session seeded with a feature's spec.md, constitution.md, and CLAUDE.md, and commit the accepted plan as specs/<slug>/plan.md. Use after /specify, once a feature's spec is settled, before any code is written.
---

# Plan

This is Stage 3 of the SDLC loop: Build, planning half. Don't hand-write a plan.md from scratch — use Claude Code's native plan mode so files genuinely can't be edited until the engineer accepts the plan. This skill's job is just making sure plan mode starts with the right inputs and ends with the right committed artifact.

## Prerequisite: jq

The guardrail hooks in `.claude/hooks/` (protected paths, test protection, production gate) read their input with `jq`; in OpenCode, `.opencode/plugins/sdlc-guardrails.js` runs the same scripts. Before anything else, run `command -v jq`. If it isn't found, stop and tell the user plainly: **"jq isn't installed, so the guardrail hooks can't check anything. Edits will be blocked until it's installed."** Offer to install it (Windows: `winget install jqlang.jq`; macOS: `brew install jq`; Debian/Ubuntu: `sudo apt install jq`), and remind them to restart Claude Code (or OpenCode) afterwards so the hooks pick up the new PATH. Don't continue this skill's work until jq is available, unless the user explicitly says to go ahead without it.

## Gate

Require `specs/<slug>/spec.md` to exist. If missing, tell the user to run `/specify` first.

## Steps

1. Read `spec.md` for the feature, `constitution.md`, and `CLAUDE.md` (commands/conventions/architecture).
2. If not already in plan mode, enter it (EnterPlanMode) before proposing anything — no edits happen until the plan is accepted. In OpenCode, there's no EnterPlanMode: ask the user to switch to the **plan** agent (Tab), which can't edit files, and wait until they have.
3. Draft the plan interviewing the engineer as needed: what could break, which step is riskiest, what alternatives were rejected and why.
4. Iterate until someone who hasn't seen the conversation could implement the change from the plan alone.
5. **If the plan touches more than ~3 files or has multiple risky steps**, ask the user directly how they want it implemented — don't default to either without asking:
   - **Chunked** — stop and check in after each step (or small batch) in "Order of work," so the user reviews as it goes. Better when the work is sensitive, unfamiliar, or touches something the user wants to watch closely.
   - **Batch** — work through the whole "Order of work" autonomously (still running tests/lint per step internally, still stopping if blocked or if the same approach fails twice), reporting only at the end. Better for routine, well-understood work where checking in after every step is just friction.
   For a small/trivial plan (1-2 files, low risk), skip the question and default to **Batch** — asking would be the bureaucracy this system is trying to avoid.
6. On acceptance (ExitPlanMode; in OpenCode, the user switches back to the **build** agent), commit `specs/<slug>/plan.md` with sections matching the playbook format:
   - **Files that change**
   - **Order of work** — this doubles as the task list `/implement` works through; don't also write a separate tasks.md
   - **Execution mode**: `chunked` or `batch`, plus the one-line reason if the user gave one — this is a real decision, record it, don't leave it implicit
   - **Risks**
   - **Constitution check** — any principle this plan strains, and how it's addressed; "no conflicts" if none
7. If the plan would violate a non-negotiable with no mitigation, stop and flag it rather than planning around it.
8. If implementation later departs from this plan, update `plan.md` in the same commit as the code change — don't let it go stale.
