#!/bin/sh
# Copies the skill into ~/.claude/skills/mise. No node/npm needed: run this directly from a clone too.
set -e
src="$(cd "$(dirname "$0")/../mise" && pwd)"
dst="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}/mise"
mkdir -p "$(dirname "$dst")"
rm -rf "$dst"
cp -R "$src" "$dst"
echo "installed: $dst"
