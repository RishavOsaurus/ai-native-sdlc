// SDLC guardrails for OpenCode: the same checks as Claude Code's hooks, from the same scripts.
//
// Before each tool call it runs the scripts in .claude/hooks/ (the single source of truth),
// passing the call in Claude Code's hook format. A script that exits 2 blocks the call, with its
// message shown to the agent. It also refuses to read secrets, like .claude/settings.json's deny
// list does.
//
// One file for both OpenCode versions: OpenCode 1 calls `server`; OpenCode 2 calls `setup`.
// No imports beyond Node's own, so it needs no package.json or install step. Keep the default
// export the only export: OpenCode 1 would try to run any other export as a plugin.
import { spawnSync } from "node:child_process"
import { existsSync } from "node:fs"
import { homedir } from "node:os"
import { basename, isAbsolute, join, resolve, sep } from "node:path"

// Tool names and argument names differ between versions:
// OpenCode 1: bash {command}, edit/write {filePath}, apply_patch {patchText}, read {filePath}
// OpenCode 2: shell {command}, edit/write {path}, patch {patchText}, read {path}
const SHELL_TOOLS = new Set(["bash", "shell"])
const EDIT_TOOLS = new Set(["edit", "write", "multiedit"])
const PATCH_TOOLS = new Set(["apply_patch", "patch"])
const READ_TOOLS = new Set(["read"])

const EDIT_HOOKS = ["test-protect.sh", "protected-paths.sh"]
const SHELL_HOOKS = ["production-gate.sh"]

// Tool IDs may come namespaced (e.g. "opencode.tool.write"); keep the last part.
function toolName(tool) {
  const name = String(tool ?? "")
  return name.slice(name.lastIndexOf(".") + 1).toLowerCase()
}

function filePathOf(args) {
  if (!args || typeof args !== "object") return ""
  return String(args.filePath ?? args.path ?? args.file_path ?? "")
}

// Paths named in a patch: "*** Add File: x", "*** Update File: x", "*** Delete File: x", "*** Move to: x".
function patchPaths(patchText) {
  const paths = []
  for (const line of String(patchText ?? "").split(/\r?\n/)) {
    const match = line.match(/^\*\*\* (?:Add File|Update File|Delete File|Move to): (.+)$/)
    if (match) paths.push(match[1].trim())
  }
  return paths
}

// On Windows, a bare "bash" can resolve to WSL's bash, which can't see Windows paths: prefer Git Bash.
function findBash() {
  if (process.platform !== "win32") return "bash"
  const candidates = [
    process.env.SDLC_BASH,
    join(process.env.ProgramFiles ?? "C:\\Program Files", "Git", "bin", "bash.exe"),
    join(process.env.LOCALAPPDATA ?? "", "Programs", "Git", "bin", "bash.exe"),
  ]
  return candidates.find((p) => p && existsSync(p)) ?? "bash"
}

const slashes = (p) => p.replace(/\\/g, "/")

function runHook(root, script, payload) {
  const file = join(root, ".claude", "hooks", script)
  if (!existsSync(file)) return // The project hasn't set this guardrail up.
  const result = spawnSync(findBash(), [file], {
    input: JSON.stringify(payload),
    encoding: "utf8",
    cwd: root,
    env: { ...process.env, CLAUDE_PROJECT_DIR: slashes(root) },
    timeout: 30_000,
  })
  // Fail loudly: a guardrail that can't run blocks instead of letting everything through.
  if (result.error) {
    throw new Error(
      `Blocked: the guardrail ${script} couldn't run (${result.error.message}). Install bash (on Windows, Git for Windows: winget install Git.Git), restart OpenCode, then retry.`,
    )
  }
  if (result.status === 2) {
    throw new Error((result.stderr || `Blocked by ${script}.`).trim())
  }
  if (result.status !== 0) {
    throw new Error(`Blocked: the guardrail ${script} failed (exit ${result.status}): ${(result.stderr || "").trim()}`)
  }
}

// Mirrors .claude/settings.json's deny list: .env*, ./secrets/**, ~/.ssh/**, ~/.aws/credentials.
function isSecret(root, absolute) {
  const home = homedir()
  const norm = (p) => resolve(p).toLowerCase()
  const target = norm(absolute)
  const inside = (dir) => target === norm(dir) || target.startsWith(norm(dir) + sep)
  return (
    basename(absolute).startsWith(".env") ||
    inside(join(root, "secrets")) ||
    inside(join(home, ".ssh")) ||
    target === norm(join(home, ".aws", "credentials"))
  )
}

function checkToolCall(root, tool, args) {
  const name = toolName(tool)
  const absolute = (p) => (isAbsolute(p) ? p : resolve(root, p))

  if (READ_TOOLS.has(name)) {
    const path = filePathOf(args)
    if (path && isSecret(root, absolute(path))) {
      throw new Error(`Blocked: ${path} holds secrets, and reading it is denied (see .claude/settings.json).`)
    }
    return
  }
  if (SHELL_TOOLS.has(name)) {
    const command = String(args?.command ?? "")
    for (const script of SHELL_HOOKS) {
      runHook(root, script, { tool_name: "Bash", tool_input: { command } })
    }
    return
  }
  const paths = EDIT_TOOLS.has(name) ? [filePathOf(args)] : PATCH_TOOLS.has(name) ? patchPaths(args?.patchText) : []
  for (const path of paths.filter(Boolean)) {
    for (const script of EDIT_HOOKS) {
      runHook(root, script, { tool_name: "Edit", tool_input: { file_path: slashes(absolute(path)) } })
    }
  }
}

export default {
  id: "sdlc-guardrails",

  // OpenCode 1
  async server({ worktree, directory }) {
    const root = worktree || directory
    return {
      "tool.execute.before": async (input, output) => {
        checkToolCall(root, input.tool, output.args)
      },
    }
  },

  // OpenCode 2
  async setup(ctx) {
    const root = ctx.location?.project?.directory ?? ctx.location?.directory ?? process.cwd()
    await ctx.tool.hook("execute.before", (event) => {
      checkToolCall(root, event.tool, event.input)
    })
  },
}
