#!/bin/bash
# Blocks edits to test files by default, so a bug fix can't quietly
# weaken the test that proves the bug is gone. To legitimately add or
# change a test (new coverage, a genuinely wrong assertion), set
# ALLOW_TEST_EDIT=1 for that one command — that's a deliberate choice,
# not a default.
#
# CUSTOMIZE: the pattern below covers common test-file naming. Adjust
# to match this project's actual test layout (e.g. add spec/ or __tests__/).

# Fail loudly, not silently: without jq this hook can't read the edit's path.
if ! command -v jq >/dev/null 2>&1; then
  echo "Blocked: jq isn't installed, so this guardrail hook can't check the edit. Install it (Windows: winget install jqlang.jq; macOS: brew install jq; Debian/Ubuntu: sudo apt install jq), restart Claude Code, then retry." >&2
  exit 2
fi

# Read stdin with cat: under Claude Code on Windows, "< /dev/stdin" reads nothing, which let every edit through.
path=$(cat | jq -r '.tool_input.file_path // .tool_input.path // ""')

# Normalize Windows backslashes so the directory checks work on every OS.
path="${path//\\//}"
name="${path##*/}"

# Real test files only: foo.test.ts, foo.spec.tsx, test_foo.py, foo_test.go,
# or anything under tests/ or __tests__/. Deliberately does NOT match
# specs/<slug>/spec.md or names like latest.ts.
if [[ "$name" =~ \.(test|spec)\.[A-Za-z0-9]+$ || "$name" =~ ^test_.+\.py$ || "$name" =~ _test\.(go|py)$ || "$path" == *"/tests/"* || "$path" == *"/__tests__/"* ]]; then
  # Creating a brand-new test file is always fine: there's no existing
  # assertion to weaken. Only edits to tests that already exist are guarded.
  [ -e "$path" ] || exit 0
  if [ -z "$ALLOW_TEST_EDIT" ]; then
    echo "Blocked: editing an existing test file ($path) is off by default during fixes. Set ALLOW_TEST_EDIT=1 if this edit is intentional (genuinely wrong assertion)." >&2
    exit 2
  fi
fi

exit 0
