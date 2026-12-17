#!/bin/sh
# scaffold.sh [target-dir] [--formal]
# Copies the mise templates into a git repo. Never overwrites: existing files are skipped.
# Merges .claude/settings.json, appends .gitignore lines, links the git hooks. Needs git, POSIX sh, python3.
set -e
here=$(cd "$(dirname "$0")" && pwd); t=$here/templates
dst=.; formal=
for a in "$@"; do case $a in --formal) formal=1;; *) dst=$a;; esac; done
cd "$dst"
[ -d .git ] || { echo "run in the repo root (no .git here); git init first if needed" >&2; exit 1; }

(cd "$t" && find . -type f | sed 's|^\./||' | sort) | while read -r f; do
  case $f in
    gitignore|.claude/settings.json|docs/plans/todo-*) continue;;
    docs/formal/*) [ -n "$formal" ] || continue;;
  esac
  if [ -e "$f" ]; then echo "skipped (exists): $f"; continue; fi
  mkdir -p "$(dirname "$f")"; cp "$t/$f" "$f"; echo "created: $f"
done
chmod +x .claude/hooks/*.sh .claude/tools/* 2>/dev/null || true

if [ ! -e .claude/settings.json ]; then
  cp "$t/.claude/settings.json" .claude/settings.json; echo "created: .claude/settings.json"
else
  python3 - "$t/.claude/settings.json" .claude/settings.json <<'PY'
import json, sys
src = json.load(open(sys.argv[1])); p = sys.argv[2]; dst = json.load(open(p))
hooks = dst.setdefault("hooks", {})
for ev, entries in src["hooks"].items():
    cur = hooks.setdefault(ev, [])
    have = json.dumps(cur)
    cur.extend(e for e in entries if e["hooks"][0]["command"] not in have)
allow = dst.setdefault("permissions", {}).setdefault("allow", [])
allow.extend(x for x in src["permissions"]["allow"] if x not in allow)
json.dump(dst, open(p, "w"), indent=2); open(p, "a").write("\n")
PY
  echo "merged: .claude/settings.json"
fi

touch .gitignore
[ -s .gitignore ] && [ -n "$(tail -c1 .gitignore)" ] && echo >> .gitignore
n=0; while read -r l; do grep -qxF "$l" .gitignore || { echo "$l" >> .gitignore; n=$((n+1)); }; done < "$t/gitignore"
[ $n -gt 0 ] && echo "appended to .gitignore: $n safety lines (secrets, deps, logs)"

# Language templates from github/gitignore (CC0), added on top of the safety block. Offline: skipped with a note.
base=${MISE_GITIGNORE_URL:-https://raw.githubusercontent.com/github/gitignore/main}
has() { find . -maxdepth 2 -name "$1" -not -path './.git/*' -not -path '*/node_modules/*' 2>/dev/null | grep -q .; }
for pair in package.json:Node pyproject.toml:Python requirements.txt:Python setup.py:Python go.mod:Go Cargo.toml:Rust \
  pom.xml:Maven build.gradle:Gradle build.gradle.kts:Gradle Gemfile:Ruby composer.json:Composer '*.csproj:VisualStudio' \
  '*.sln:VisualStudio' mix.exs:Elixir pubspec.yaml:Dart Package.swift:Swift CMakeLists.txt:CMake; do
  m=${pair%%:*}; n=${pair##*:}
  has "$m" || continue
  grep -qxF "# github/gitignore: $n" .gitignore && continue
  tmp=$(mktemp)
  if command -v curl >/dev/null 2>&1 && curl -fsSL --max-time 10 "$base/$n.gitignore" -o "$tmp" 2>/dev/null; then
    { printf '\n# github/gitignore: %s\n' "$n"
      while IFS= read -r l; do case $l in ''|'#'*) printf '%s\n' "$l";; *) grep -qxF -- "$l" .gitignore || printf '%s\n' "$l";; esac; done < "$tmp"; } >> .gitignore
    echo "appended to .gitignore: github/gitignore $n template"
  else
    echo "NOTE: could not fetch the $n .gitignore template (offline?). The generic block still applies; add it from github.com/github/gitignore."
  fi
  rm -f "$tmp"
done

hp=$(git config core.hooksPath 2>/dev/null || true)
if [ -n "$hp" ]; then
  echo "NOTE: core.hooksPath=$hp, so git ignores .git/hooks. Not linked: make your hooks manager run .claude/hooks/commit-msg.sh (with the message file) and .claude/hooks/pre-commit.sh, or the secret scan and commit checks won't run."
else
  for h in commit-msg pre-commit; do
    l=.git/hooks/$h
    if [ -L "$l" ]; then echo "ok: $l"
    elif [ -e "$l" ]; then echo "NOTE: $l exists, not replaced; make it run .claude/hooks/$h.sh"
    else mkdir -p .git/hooks; ln -s "../../.claude/hooks/$h.sh" "$l"; echo "linked: $l"; fi
  done
fi

[ -f CLAUDE.md ] && ! grep -q "@AGENTS.md" CLAUDE.md && echo "NOTE: CLAUDE.md exists: move anything useful into AGENTS.md, then reduce it to: See @AGENTS.md"
echo "next: fill every <...> in AGENTS.md, README.md, docs/; restart the Claude Code session so the agents and hooks load."
