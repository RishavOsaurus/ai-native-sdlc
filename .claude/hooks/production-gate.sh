#!/bin/bash
# Blocks any Bash command that looks like a production deploy unless
# RELEASE_APPROVAL is set. The /release skill sets this after you've
# explicitly confirmed sign-off (and, in team mode, confirmed a human
# actually signed off) — this hook is the backstop in case that step
# gets skipped, run from a different session, or run by mistake.
#
# CUSTOMIZE: the match below is generic ("deploy" + "production"/"prod").
# Once you know this project's real deploy command, narrow this to match
# it exactly so nothing else gets caught by accident.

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

if [[ "$cmd" == *"deploy"* ]] && [[ "$cmd" == *"production"* || "$cmd" == *"prod"* ]]; then
  if [ -z "$RELEASE_APPROVAL" ]; then
    echo "Blocked: production deploy needs RELEASE_APPROVAL=1 set (run /release, confirm sign-off, then retry)." >&2
    exit 2
  fi
fi

exit 0
