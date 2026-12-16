#!/usr/bin/env bash
# Stop: once per distinct working-tree state, ask for a quick QA pass. Never loops.
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
grep -q '"stop_hook_active": *true' && exit 0
s=$(git status --porcelain 2>/dev/null)
[ -z "$s" ] && exit 0
h=$( { echo "$s"; git diff HEAD 2>/dev/null; } | sha1sum | cut -d' ' -f1)
[ "$h" = "$(cat .claude/.qa-stamp 2>/dev/null)" ] && exit 0
echo "$h" > .claude/.qa-stamp
echo "Run subagent qa-quick on the changes. It only reports. Delegate each issue it finds to subagent fixer." >&2
exit 2
