#!/bin/bash
# Blocks edits to paths constitution.md lists under "Protected paths"
# (e.g. auth/, payments/, migrations/, infra/) unless explicitly allowed
# for that one command. Set ALLOW_PROTECTED_EDIT=1 when the edit is
# genuinely intended and has been confirmed with the user.
#
# CUSTOMIZE: this reads the list straight out of constitution.md so there
# is one source of truth — edit the list there, not here.

# Fail loudly, not silently: without jq this hook can't read the edit's path.
if ! command -v jq >/dev/null 2>&1; then
  echo "Blocked: jq isn't installed, so this guardrail hook can't check the edit. Install it (Windows: winget install jqlang.jq; macOS: brew install jq; Debian/Ubuntu: sudo apt install jq), restart Claude Code, then retry." >&2
  exit 2
fi

# Read stdin with cat: under Claude Code on Windows, "< /dev/stdin" reads nothing, which let every edit through.
path=$(cat | jq -r '.tool_input.file_path // .tool_input.path // ""')
constitution="${CLAUDE_PROJECT_DIR}/constitution.md"

[ -f "$constitution" ] || exit 0
[ -z "$ALLOW_PROTECTED_EDIT" ] || exit 0

in_protected_section=0
while IFS= read -r line; do
  if [[ "$line" == "## Protected paths"* ]]; then
    in_protected_section=1
    continue
  fi
  if [[ $in_protected_section -eq 1 && "$line" == "## "* ]]; then
    break
  fi
  if [[ $in_protected_section -eq 1 && "$line" == "- "* ]]; then
    pattern=$(echo "$line" | sed -E 's/^- *//; s/\{\{.*\}\}//' | xargs)
    [ -z "$pattern" ] && continue
    if [[ "$path" == *"$pattern"* ]]; then
      echo "Blocked: '$path' matches protected path '$pattern' in constitution.md. Confirm with the user, then set ALLOW_PROTECTED_EDIT=1 for this edit." >&2
      exit 2
    fi
  fi
done < "$constitution"

exit 0
