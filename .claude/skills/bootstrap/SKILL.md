---
name: bootstrap
description: Ensure CLAUDE.md (and a human-facing README.md) exist and are actually complete — scans the repo for stack signals like the native /init does, but if the repo is empty or thin (nothing to detect), interviews the user for the stack, commands, and conventions instead of writing a blank file. Use at the start of a new project, before /constitution, or whenever CLAUDE.md is missing or has empty/placeholder sections.
---

# Bootstrap

Native `/init` is great when there's code to inspect. It has nothing to go on in an empty or near-empty repo and will come back thin. This skill is the guaranteed version: it never leaves a section blank without asking.

## Prerequisite: jq

The guardrail hooks in `.claude/hooks/` (protected paths, test protection, production gate) read their input with `jq`; in OpenCode, `.opencode/plugins/sdlc-guardrails.js` runs the same scripts. Before anything else, run `command -v jq`. If it isn't found, stop and tell the user plainly: **"jq isn't installed, so the guardrail hooks can't check anything. Edits will be blocked until it's installed."** Offer to install it (Windows: `winget install jqlang.jq`; macOS: `brew install jq`; Debian/Ubuntu: `sudo apt install jq`), and remind them to restart Claude Code (or OpenCode) afterwards so the hooks pick up the new PATH. Don't continue this skill's work until jq is available, unless the user explicitly says to go ahead without it.

## Step 1 — Check current state

Read `CLAUDE.md` if it exists. If it already has real content in Commands and Architecture (not placeholders, not empty), tell the user it looks complete and ask if they want to refresh it rather than redoing it from scratch.

## Step 2 — Scan for signals

Look for: `package.json`, `pyproject.toml`, `requirements.txt`, `go.mod`, `Cargo.toml`, `pom.xml`, `*.csproj`, lockfiles, `Makefile`, CI config, existing source layout, README.md, `.cursorrules`/`.cursor/rules/`, `.github/copilot-instructions.md`. Pull whatever can be honestly inferred from these (don't guess past what's actually there).

## Step 3 — Ask for everything the scan didn't answer

Don't leave a section empty just because nothing was found — ask directly, one topic at a time:
- **Language & framework** (if no manifest file exists to infer it) — when a version matters, check the actual latest stable release live (registry/release page), don't suggest one from memory; it may be outdated
- **Package manager**
- **Commands**: build, test (including how to run a single test), lint, run/dev — for each one, if the tool isn't chosen yet, ask what the user wants to use rather than inventing a default
- **Conventions**: anything non-obvious the user already knows they want enforced (naming, error handling style, a banned pattern) — don't pad this with generic advice if they have nothing to add yet
- **File size guideline (optional)**: ask whether they want a max-lines-per-file convention (e.g. "~300 lines"). This is opinionated and situational (a generated file, migration, or fixture can legitimately be huge), so only record it if they actually want one — don't default to a number unasked. If they do, note it in Conventions; `/drift` will flag outliers against it later, advisory-only, never as a blocking hook
- **Architecture**: if there's no code yet, don't force an answer — write "Architecture: not yet established — revisit after the first /plan + /implement cycle" instead of inventing structure for code that doesn't exist

## Step 4 — Write CLAUDE.md

The same file serves OpenCode: it reads `CLAUDE.md` in any directory without an `AGENTS.md`. Don't create an `AGENTS.md` alongside it unless the user asks, or the two will drift apart.

Prefix exactly with:
```
# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.
```
Then: Commands, Conventions, Architecture, Things Claude gets wrong (leave this one genuinely empty — it only grows from real corrections later, never pre-filled).

## Step 5 — Write or update README.md

`CLAUDE.md` is dense and agent-optimized; `README.md` is what a human reads first, so keep them separate rather than merging. If `README.md` doesn't exist, write a short one from what's already been established in Steps 2-3: what the project is (one or two sentences — ask if it's not obvious from anything found), how to install/run it, and how to run tests — reuse the same commands from `CLAUDE.md`, don't re-derive them. If `README.md` already exists, only touch it if its setup instructions actually conflict with what `CLAUDE.md` now says (e.g. a stale command) — otherwise leave it, it may carry things (badges, links, a longer pitch) that aren't this skill's business to rewrite.

## Step 6 — Write launch.sh (once there's something to run)

As soon as the project has anything runnable (a dev server, a service, a CLI), write `launch.sh` at the repo root: one command that starts everything needed to use the app, in the right order, so a person never has to piece the start steps together by hand. It must:

- run under bash (Git Bash on Windows, so `./launch.sh` works on every OS), from any working directory (`cd "$(dirname "$0")"` first);
- check its prerequisites first and stop with a plain message naming the missing tool or file and how to get it (fail loudly, never half-start);
- install dependencies if they're missing (e.g. `npm install` when `node_modules` is absent);
- skip a service whose port is already listening instead of starting a second copy;
- start each service in the background with its output in a gitignored log folder, wait until each one's health check passes, then print the address to open;
- stop exactly the processes it started when the user presses Ctrl+C, and nothing else;
- never print or read a secret's value (check that a settings file exists, never its contents).

Use the same commands as `CLAUDE.md` and `RUNBOOK.md`'s Start section; don't invent others. Make it executable (`git update-index --chmod=+x launch.sh`), add its log folder to `.gitignore`, and mention it at the top of `README.md`'s run instructions and `RUNBOOK.md`'s Start section. If there's nothing runnable yet, skip this step and say so; `/implement` creates it with the first runnable piece.

## As the project grows

Once the root `CLAUDE.md` exceeds ~1 page, stop adding everything to it directly. Claude Code natively loads a nested `CLAUDE.md` from the directory you're working in alongside the root one — use that: push area-specific detail down into e.g. `api/CLAUDE.md`, `frontend/CLAUDE.md`, rather than inventing a separate `docs/` convention. The root file stays a short, general index; nested files carry the depth, and only load when you're actually working in that area. A bloated single file gets pattern-matched instead of actually read — keep the entry point short even as the project doesn't stay that way. `/drift` checks for this when it runs.

## Never

- Don't invent "Common Development Tasks," "Tips for Development," or similar sections not grounded in what was found or stated.
- Don't write a command, convention, or architecture claim nobody actually confirmed.
- Don't skip asking just because the repo is empty — empty is exactly the case this skill exists for.
