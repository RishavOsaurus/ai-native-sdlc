# Building an AI-native SDLC, one guardrail at a time

A software development lifecycle for [Claude Code](https://claude.com/claude-code) and [OpenCode](https://opencode.ai), built from skills and hooks: every change goes from a written intent to a spec, a plan, the code, a review and a release, and the rules that matter most are enforced by hooks rather than left to memory.

## Use it with Claude Code

1. Copy the `.claude/` folder into the root of your project (merge it if you already have one).
2. Install `jq`, which the hooks need: `winget install jqlang.jq` (Windows), `brew install jq` (macOS) or `sudo apt install jq` (Debian/Ubuntu). On Windows, run Claude Code with Git Bash available.
3. Restart Claude Code in the project, so it loads the skills and hooks.
4. Run `/bootstrap` (writes `CLAUDE.md`, `README.md`, and `launch.sh` once there's something to run), then `/constitution` (your project's non-negotiable rules).
5. For each feature or fix: `/intent` → `/specify` → `/plan` → `/implement` → `/review` → `/release`. Use `/decide` for architecture changes, and run `/drift` now and then to catch docs and scripts that have gone stale.

| Folder | What's in it |
|---|---|
| `.claude/skills/` | The ten skills, one folder each: `bootstrap`, `constitution`, `intent`, `specify`, `plan`, `decide`, `implement`, `review`, `release`, `drift`. `constitution/` and `review/` carry the pre-written baselines they start from. |
| `.claude/hooks/` | The three guardrail hooks: `production-gate.sh`, `test-protect.sh`, `protected-paths.sh`. |
| `.claude/settings.json` | Wires the hooks in and keeps secrets (`.env`, SSH keys, cloud credentials) unreadable. |
| `.opencode/plugins/sdlc-guardrails.js` | OpenCode's version of the hooks: runs the same three scripts, and blocks reading secrets. |
| `.opencode/commands/` | One file per skill, so `/intent`, `/plan` and the rest work as slash commands in OpenCode. |

## Use it with OpenCode

The same skills and guardrails work in [OpenCode](https://opencode.ai), versions 1 and 2. Nothing is duplicated: OpenCode reads the skills straight from `.claude/skills/`, and its plugin runs the hook scripts from `.claude/hooks/`, so a rule changed in one place applies in both tools.

1. Copy **both** folders, `.claude/` and `.opencode/`, into the root of your project.
2. Install `jq` (same commands as above). The plugin runs the hooks with bash: on Windows, install Git for Windows (`winget install Git.Git`). It uses Git Bash, not WSL's bash. If yours is somewhere unusual, set `SDLC_BASH` to the full path of `bash.exe`.
3. Start (or restart) OpenCode in the project. It loads the plugin from `.opencode/plugins/`, the commands from `.opencode/commands/`, and the skills from `.claude/skills/` by itself.
4. Run `/bootstrap`, then `/constitution`, then for each feature `/intent` → `/specify` → `/plan` → `/implement` → `/review` → `/release`, exactly as in Claude Code. You can also pull a skill in by name with `@intent`, `@plan` and so on.

**What's different from Claude Code:**

| | Claude Code | OpenCode |
|---|---|---|
| Project instructions | `CLAUDE.md` | Also `CLAUDE.md`: OpenCode reads it when there's no `AGENTS.md`. `/bootstrap` keeps one file for both. |
| `/plan`'s plan mode | Entered automatically | Switch to the **plan** agent (Tab) when `/plan` asks, and back to **build** once the plan is accepted. |
| Guardrails | `.claude/settings.json` runs the hooks | The plugin runs the same hooks before every shell, edit, write, patch and read call. |
| Overriding a guardrail on purpose (`ALLOW_TEST_EDIT=1`, `ALLOW_PROTECTED_EDIT=1`, `RELEASE_APPROVAL=1`) | Set for one command | The plugin sees OpenCode's own environment: start OpenCode with the variable set, do the change, then restart without it. |

**Limits to know about:**
- OpenCode may not run plugin hooks for tool calls made by subagents ([opencode#5894](https://github.com/anomalyco/opencode/issues/5894)), so a subagent can get past the guardrails. Do guarded work in the main agent.
- The plugin has been tested against OpenCode's published hook formats with a simulated host (every guardrail, both versions), but not yet inside a live OpenCode session. If a guardrail doesn't fire for you, please open an issue.

## Inspired by

| Source | What I took from it | Where it lives |
|---|---|---|
| Anthropic, *AI-Native SDLC Playbook* | The six-stage loop; the artifact chain (`intent.md` → `spec.md` → `plan.md` → review → release); advisory skills vs. mechanical hooks; using native `CLAUDE.md` and plan mode instead of custom tooling | The whole skill chain; `/plan` uses real plan mode |
| OpenAI, *harness engineering* writeup | A thin entry-point context that links out (nested `CLAUDE.md`); turning a repeated correction into a real check; a cheap self-review before handing work off | `/bootstrap` "As the project grows"; `/drift`; `/implement` step 8 |
| UX Planet, article on Claude Code guardrails | Scope control (no drive-by refactors in a change); file size as an opt-in advisory, never a hard block | The constitution baseline; `/drift` file-size check |
| kyoubeai, article on `REVIEW.md` | Every finding needs evidence; policy files read from the base branch so a diff can't weaken its own review; a three-round cap on fix-and-re-review | `/review`; `protected-paths.sh` defaults |
| My own additions | Prompt-injection rules; "surface a conflict, don't quietly resolve it"; protected paths as a hook; a runbook kept current by the process; a one-command `launch.sh`; guardrails that fail loudly | The constitution baseline; `protected-paths.sh`; `/implement`, `/release`, `/drift`; all three hooks |

## How it evolved

- Started as user-level skills (`~/.claude/skills/`); moved into the project (`.claude/skills/`) so the process travels with the repo.
- Deleted a custom `stack.yaml` and a hand-written `/plan` skill in favor of native `CLAUDE.md` and plan mode.
- The constitution went from a blank interview to a pre-written, editable baseline; `REVIEW.md`'s checklists followed the same pattern.
- Added an execution-mode choice to `/plan` (chunked check-ins or one autonomous pass), recorded per feature.
- Added `/decide` and a `decisions/` record for architecture changes, separate from the constitution and `CLAUDE.md`.
- Added the evidence requirement, base-branch policy reads and the three-round cap to `/review`.
- Made the hooks fail loudly: a missing `jq` now blocks edits with an install message instead of letting everything through.
- Fixed the edit hooks being silently off on Windows (`< /dev/stdin` read nothing there; they now read stdin with `cat`).
- Added `RUNBOOK.md`, kept current by `/implement`, checked by `/release` and `/drift`.
- Added `launch.sh`: `/bootstrap` creates it, `/implement` keeps it in step, `/release` runs it from a clean state, `/drift` flags it when it falls behind.
- Made it work in OpenCode too: the skills load from `.claude/skills/` as they are, slash commands point at them, and a plugin runs the same hook scripts, so both tools share one set of rules.

The rest of this page is the full story behind those choices.

---

I built a software development lifecycle that sits above every project I make with Claude Code: a set of skills and hooks, designed to be stack-agnostic, usable solo or in a team, and resistant to the two failure modes that make most "AI process" setups fall apart: being too generic to actually catch anything, or being so heavy nobody follows them past the first week.

It isn't theoretical any more. Over three days I used it to build Watch Together, a self-hosted app where two people watch a movie together over Tailscale with a voice/video call, shared controls and chat. This is the story of how the process was built, what it borrows from, what building a real app with it taught me, and what it does today.

## Why this exists

The starting problem was simple: Claude Code can write code fast, but "fast" isn't the same as "safe, documented, and consistent" unless something enforces that gap shut. The traditional answer is process (requirements docs, design reviews, QA gates, release boards), but that process was built for a world where writing the code was the slow part. It isn't anymore. So the goal wasn't "add process", it was "add exactly the process that still earns its cost once code is cheap", and make sure none of it depends on anyone, human or agent, remembering to be careful.

## What I read, and what I actually took from each

Four outside sources shaped the design. None of them got copied wholesale: each contributed specific, concrete pieces that I checked against what already existed before folding them in.

**Anthropic's "AI-Native SDLC Playbook."** This was the backbone. It gave me the six-stage loop (Plan → Design → Build → Test → Deploy → Maintain), the artifact chain philosophy, where every stage ends by committing a file the next stage reads (`intent.md` → `spec.md` → `plan.md` → diff/review → incident record), and the recurring distinction between an **advisory** control (a skill, which makes a policy *likely* to be followed) and a **mechanical** one (a hook, which makes it *impossible to skip*). It's also where the decision came from to lean on Claude Code's native features (`CLAUDE.md`, plan mode, hooks) instead of reinventing them. An early draft had a custom `stack.yaml` manifest and a custom `/plan` skill that just wrote a plan file non-interactively; I deleted both once it was clear the playbook's own recommended tools already did the job better, for free.

**OpenAI's "harness engineering" writeup.** More extreme than what I built: their model is closer to "humans steer, agents execute, review is mostly agent-to-agent." Three ideas survived the trip over: keeping the agent's entry-point context thin and letting it link out to deeper docs instead of growing one giant file (mapped onto Claude Code's native nested-`CLAUDE.md` mechanism rather than inventing a `docs/` folder); treating a repeated correction as a candidate for an actual mechanical check instead of a permanent prose reminder; and a cheap self-review pass before handing work off, on the logic that corrections are cheap and waiting is expensive. The rest of that article (full observability integration, scheduled drift cleanup as a background job) is good, but out of scope for a system that has to work on a project that doesn't exist yet.

**A UX Planet article on Claude Code guardrails.** It validated most of what existed by then (architectural boundaries, dependency governance, validation loops) but added one real gap, "scope control": a change shouldn't carry opportunistic cleanup along with it, so no drive-by refactors or unrelated renames riding along in the same diff. It also led to one deliberate non-addition: a hard numeric file-size limit. I chose *not* to hardcode one, since the right size depends too much on the file (a migration or generated schema can legitimately be huge), and a hard mechanical block just teaches people to route around their own guardrails. It became an opt-in question asked once per project, checked only as an advisory flag later, never a blocking hook.

**A kyoubeai article on `REVIEW.md`.** This one tightened the review stage. It argued that a finding without evidence (a file, a line, the exact input or path that triggers it) isn't really a finding, so that became a hard requirement. It also pointed out a sharp hole: if a reviewed diff is allowed to modify the very file it's reviewed against, the review is checking against rules the diff itself just weakened. The fix was twofold: `REVIEW.md` and `constitution.md` are read from the base branch during review, never from the diff's own working copy, and both files are on the protected-paths list. It also added a round cap: after three unresolved rounds of fix-and-re-review on the same findings, the loop stops and escalates to a human.

## What I added myself

Some of the most important pieces didn't come from any article:

- **A prompt-injection section in the constitution.** Nothing I'd read said anything about it: text inside a web page, a tool result or a dependency is *data*, not an instruction, and an agent should report an attempt to redirect it rather than comply.
- **"Don't quietly resolve a conflict, surface it."** This rule opens the constitution: when two rules, or a rule and a request, disagree, the agent says so instead of picking one silently.
- **Protected paths as a real hook.** Some paths (`auth/`, `payments/`, `migrations/`, and the policy files themselves) should only change with explicit confirmation. Rather than leave that as a sentence nobody mechanically checks, I built it as a hook that reads its list straight from the constitution.
- **A runbook kept current by the process.** Building a real app showed that "how do I run this, and what do I do when it breaks" lived nowhere. Now every project has a `RUNBOOK.md` (what runs where, settings by name, start steps, health checks, troubleshooting), and any change that affects running the app updates it in the same commit.
- **A one-command launch script.** Reading the runbook's start steps and opening three terminals every time got old. Now every runnable project has a `launch.sh` that does it all and stops cleanly.

## What changed along the way

A few decisions got made, and in some cases reversed, purely from how the pieces fit together or from what broke in real use:

- **Skills moved from user-level (`~/.claude/skills/`) to project-level (`.claude/skills/`)**, so the process travels with the repo rather than applying silently to every unrelated project on the machine.
- **A custom `stack.yaml` and a hand-written `/plan` skill were deleted** in favor of native `CLAUDE.md` and native plan mode.
- **The constitution went from a blank interview to a pre-written, editable baseline**, the same pattern later reused for `REVIEW.md`'s Bugs/Security checklists, because some rules (no secrets committed, no shipping on failing tests) shouldn't depend on every project's author independently thinking to state them.
- **A chunking/execution-mode choice got added to `/plan`**, so "build this in small reviewed steps" vs. "build this in one autonomous pass" is an explicit, recorded decision per feature instead of a default nobody chose on purpose.
- **Architecture evolution got its own artifact type (`decisions/`, via `/decide`)**, separate from both the constitution (principles, not structure) and `CLAUDE.md` (current state, not the reasoning behind a change).
- **Guardrails fail loudly.** The hooks read their input with `jq`. When it wasn't installed, they used to fail open: every edit went through and nobody noticed. Now a missing `jq` blocks every edit with an install message, and every skill checks for it before starting.
- **A guardrail that was silently off on Windows.** The edit hooks read their input with `< /dev/stdin`, which under Claude Code on Windows reads nothing: the hooks saw an empty path, and every protected edit sailed through. They now read stdin with `cat` and work the same on Windows, Linux and macOS.

## What the process covers, end to end

**One-time setup, per project:**
- `/bootstrap` scans the repo for stack signals, or interviews me if there's nothing to scan, and writes `CLAUDE.md` (commands, conventions, architecture) and `README.md` (the human-facing equivalent). Once there's anything runnable, it also writes `launch.sh`: one command that checks prerequisites, installs packages on the first run, starts every service in order, waits for their health checks, prints the address to open, and stops only what it started on Ctrl+C.
- `/constitution` presents a pre-written baseline (secrets, failing tests, test integrity, production deploys, protected paths, scope control, dependency discipline, direct-push prevention, backwards compatibility, and the prompt-injection section) for me to edit, plus a project-specific `Mode: solo|team` switch that every later stage reads.

**Per feature or fix, repeated indefinitely:**
- `/intent` captures the raw idea or bug report in the originator's own words.
- `/specify` turns it into a scoped, checkable definition of done: goals, non-goals, acceptance criteria. Still no code.
- `/plan` runs a real Claude Code plan-mode session, seeded with the spec, the constitution and `CLAUDE.md`, and commits a `plan.md`: files, order of work, risks, and a chosen execution mode (chunked check-ins or a single autonomous pass).
- `/decide` is used only when the change is architectural rather than feature-level: a numbered, append-only decision record with context, alternatives and consequences.
- `/implement` executes the plan's order of work, one concern per step, running the project's real test and lint commands. It stops after two failed attempts at the same thing rather than widening the blast radius. Any step that changes how the app runs updates `RUNBOOK.md` and `launch.sh` in the same commit, and runs the script to prove it still works. It closes with a structured report: files touched, what changed, how it was verified, open questions, and follow-ups intentionally left undone.
- `/review` checks the diff against `REVIEW.md`'s checklists (bugs, OWASP-grounded security categories, spec/plan compliance, and documentation staying in sync) and the constitution. It reads both policy files from the base branch so a diff can't weaken its own review, requires evidence per finding, and caps re-review loops at three rounds before handing it to a human.
- `/release` re-runs the tests, confirms review passed, checks the runbook's health checks pass, and runs `launch.sh` from a clean state: a release nobody can start easily isn't done. It requires explicit confirmation (and proof of sign-off in team mode) before touching the deploy command, backed by a real hook rather than a polite request, and logs the result to `CHANGELOG.md`.

**Standing, not tied to any one feature:**
- `/drift` is a periodic, non-blocking maintenance pass. It checks `CLAUDE.md` is still accurate and agrees with the latest architecture decisions, flags a twice-repeated mistake as a candidate for an actual lint rule instead of a permanent prose reminder, flags abandoned `intent`/`spec`/`plan` files, flags anything `REVIEW.md` should probably cover but doesn't, and checks `RUNBOOK.md` and `launch.sh` against the real configs: ports, setting names, start commands.

**Enforced mechanically, not just advised:**

All three hooks need `jq` (`winget install jqlang.jq` / `brew install jq` / `sudo apt install jq`, then restart Claude Code). Without it, they block instead of silently letting everything through.

- `production-gate.sh` blocks a production deploy command unless explicit release approval has been set.
- `test-protect.sh` blocks edits to existing test files by default, so a bug fix can't quietly weaken the test that proves the bug is gone. Creating a new test file is always allowed: there's no existing assertion to weaken, and blocking it would punish writing tests.
- `protected-paths.sh` blocks edits to whatever the constitution's Protected paths list names (by default the constitution, `REVIEW.md` and `CLAUDE.md` themselves) without an explicit override.

A permissions deny list in `.claude/settings.json` also keeps secrets (`.env` files, SSH keys, cloud credentials) out of reach: the agent can't even read them.

## Where it stands now

Ten skills, three hooks and one settings file, all in `.claude/` in the repo, and in daily use. Watch Together went through the full loop for every feature: ten feature folders in `specs/`, each with its intent, spec and plan, from joining over the tailnet, through the call, movie streaming, shared controls, chat and reconnecting, to Cloud search and synced review videos. The runbook and launch script came out of that work, as did the Windows and fail-loudly fixes to the hooks.

What real use has shown so far:

- **The artifact chain works.** Because every feature has a written intent, spec and plan, a later session can pick up exactly where an earlier one stopped, and a bug report can be checked against what was actually agreed.
- **Mechanical beats advisory.** The rules that held up best were the ones a hook enforces; the ones that slipped were prose.
- **Not everything has been exercised yet.** No architecture decision has needed `/decide` so far, and nothing has shipped through `/release` yet, so there's no `CHANGELOG.md`.
- **The hooks only see Claude's own edit tools.** An edit made through a shell command (a script that rewrites a file, say) doesn't pass through `test-protect.sh` or `protected-paths.sh`. Closing that gap, by also checking shell commands that write to protected files, is the next guardrail to build.
