#!/bin/bash
# Production deploys require an explicit release authorization env var.
# Wire this up in .claude/settings.json as a PreToolUse hook matching Bash
# (see settings-snippet.json in this skill's directory), then adjust the
# command match below to whatever this project's actual deploy command is.

input=$(cat)
if command -v jq >/dev/null 2>&1; then
  cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
else
  # jq missing: check the raw JSON instead so the deploy gate still works.
  # Don't block every command here, or installing jq itself would be blocked;
  # the Edit/Write hooks do the loud blocking.
  echo "Warning: jq isn't installed; guardrail hooks are degraded. Install it (winget install jqlang.jq / brew install jq / sudo apt install jq) and restart Claude Code." >&2
  cmd="$input"
fi

if [[ "$cmd" == *"deploy"* && "$cmd" == *"production"* ]]; then
  if [ -z "$RELEASE_APPROVAL" ]; then
    echo "Production deploys need RELEASE_APPROVAL set. Get sign-off, then re-run with RELEASE_APPROVAL=1." >&2
    exit 2   # exit 2 blocks the action; stderr is shown to Claude
  fi
fi

exit 0
