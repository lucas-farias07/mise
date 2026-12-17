#!/bin/sh
# Deterministic tests for scaffold.sh, the tools and the git hooks. Run: sh tests/run.sh
root=$(cd "$(dirname "$0")/.." && pwd); fails=0
ok() { echo "ok   $1"; }; no() { echo "FAIL $1"; fails=$((fails+1)); }
check() { n=$1; shift; if "$@" >/dev/null 2>&1; then ok "$n"; else no "$n"; fi; }
refute() { n=$1; shift; if "$@" >/dev/null 2>&1; then no "$n"; else ok "$n"; fi; }

d=$(mktemp -d) && cd "$d" && git init -q . && git config user.email t@t && git config user.name t
export CLAUDE_PROJECT_DIR=$d

check "scaffold runs" sh "$root/mise/scaffold.sh"
check "re-run is idempotent, creates nothing" sh -c "! sh '$root/mise/scaffold.sh' | grep -q '^created'"
check "git hooks linked" test -L .git/hooks/commit-msg -a -L .git/hooks/pre-commit
check "no example plan or formal copied" sh -c "! ls docs/plans/todo-* docs/formal >/dev/null 2>&1"
out=$(.claude/tools/mise-audit); echo "$out" | grep -q 'unfilled' && ok "audit flags unfilled <cmd>" || no "audit flags unfilled <cmd>: $out"
echo "$out" | grep -qE '^(missing|not executable)' && no "audit missing/not-exec: $out" || ok "audit finds every file"

cp "$root/mise/templates/docs/plans/todo-add-search.md" docs/plans/
check "check-plan accepts the example" sh -c ".claude/tools/mise-check-plan add-search | grep -qx OK"
check "Formal mode off rejects tla" sh -c "sed 's/^none - /tla - /' docs/plans/todo-add-search.md > /tmp/mise-t.md && cp docs/plans/todo-add-search.md /tmp/mise-orig.md && cp /tmp/mise-t.md docs/plans/todo-add-search.md && sed -i 's/): tla-lean\$/): off/' AGENTS.md && .claude/tools/mise-check-plan add-search | grep -q 'not allowed'; r=\$?; cp /tmp/mise-orig.md docs/plans/todo-add-search.md; sed -i 's/): off\$/): tla-lean/' AGENTS.md; rm -f /tmp/mise-t.md /tmp/mise-orig.md; exit \$r"
check "audit accepts the Formal mode line" sh -c "! .claude/tools/mise-audit | grep -q 'Formal mode'"
check "resume prints next step and verify" sh -c ".claude/tools/mise-resume add-search | grep -q 'next step 1 of 4' && .claude/tools/mise-resume add-search | grep -q 'also match on tags' && .claude/tools/mise-resume add-search | grep -q 'npm test'"
check "mark-step moves [NOW]" sh -c ".claude/tools/mise-mark-step add-search 2 && grep -q '^2\. \[NOW\]' docs/plans/todo-add-search.md"
check "list-plans shows step" sh -c ".claude/tools/mise-list-plans | grep -q 'at step 2'"
check "resume advances after mark-step" sh -c ".claude/tools/mise-resume add-search | grep -q 'next step 3 of 4'"
check "set-plan-status renames" sh -c ".claude/tools/mise-set-plan-status add-search review && test -f docs/plans/review-add-search.md"
echo x > f.txt && git add f.txt && git commit -qm base --no-verify
echo y >> f.txt
check "mise-small logs and commits with Plan: none" sh -c '.claude/tools/mise-small "fix typo" "f.txt" f.txt && tail -1 docs/small_changes.md | grep -Eq "^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9:]{5}: fix typo - f.txt$" && git log -1 --format=%B | grep -q "^Plan: none"'
fx=$(mktemp -d); printf 'node_modules/\n.env\n# build\ndist/\n' > "$fx/Node.gitignore"; echo '{}' > package.json
check "language template appended on top" sh -c "MISE_GITIGNORE_URL=file://$fx sh '$root/mise/scaffold.sh' && grep -qxF 'dist/' .gitignore && grep -qxF '# github/gitignore: Node' .gitignore"
check "template does not duplicate existing lines" sh -c "[ \$(grep -cxF .env .gitignore) -eq 1 ]"
check "template is added only once" sh -c "MISE_GITIGNORE_URL=file://$fx sh '$root/mise/scaffold.sh' >/dev/null && [ \$(grep -cxF '# github/gitignore: Node' .gitignore) -eq 1 ]"
check "offline fetch failure does not break scaffold" sh -c "mkdir -p /tmp/mise-x && cd /tmp/mise-x && rm -rf ./* .git && git init -q . && echo '{}' > package.json && MISE_GITIGNORE_URL=file:///nonexistent sh '$root/mise/scaffold.sh' | grep -q 'could not fetch'"
rm -rf "$fx" /tmp/mise-x; rm -f package.json
check ".gitignore has .env and keeps .env.example" sh -c "grep -qxF .env .gitignore && grep -qxF '!.env.example' .gitignore"
echo "KEY=1" > .env && git add -f .env
refute "pre-commit blocks a staged .env" .git/hooks/pre-commit
git rm -q --cached .env; rm .env
echo 'k = "AKIAABCDEFGHIJKLMNOP"' > leak.txt && git add leak.txt
refute "pre-commit blocks an AWS-style key" .git/hooks/pre-commit
git rm -q --cached leak.txt; rm leak.txt
echo "KEY=" > .env.example && git add .env.example
check "pre-commit allows .env.example" .git/hooks/pre-commit
git rm -q --cached .env.example; rm .env.example
check "CLAUDE.md points to AGENTS.md" sh -c "grep -q '@AGENTS.md' CLAUDE.md"
check "settings.json is valid" python3 -m json.tool .claude/settings.json

sed -i 's|^- Test: .*|- Test: `echo ran-tests; true`|; s|^- Check[^:]*: .*|- Check: `echo boom; exit 3`|' AGENTS.md
check "mise-run PASS is one line" sh -c ".claude/tools/mise-run test | grep -q '^PASS test'"
refute "mise-run FAIL exits nonzero" .claude/tools/mise-run check
check "mise-run FAIL shows output" sh -c ".claude/tools/mise-run check | grep -q boom"
check "mise-run reports a missing command" sh -c ".claude/tools/mise-run lint | grep -q 'no lint command'"
sed -i 's|^- Check[^:]*: .*|- Check: `true`|' AGENTS.md
sed -i '/^## Verify/,$d' docs/plans/review-add-search.md; printf '## Verify\n- `true`: ok\n- `echo nope; false`: fails\n' >> docs/plans/review-add-search.md
refute "mise-verify fails when a command fails" .claude/tools/mise-verify add-search
check "mise-verify reports PASS/FAIL lines" sh -c ".claude/tools/mise-verify add-search | grep -q '^PASS true' && .claude/tools/mise-verify add-search | grep -q '1/2 passed'"
sed -i '/echo nope/d' docs/plans/review-add-search.md
git add -A >/dev/null 2>&1; git commit -qm wip --no-verify
echo z >> f.txt
check "mise-commit finishes a step with status" sh -c '.claude/tools/mise-commit add-search 4 "Finish search" "All steps done." --status done f.txt && git log -1 --format=%B | grep -q "^Status: review -> done" && test -f docs/plans/done-add-search.md && git log -1 --format=%B | grep -q "^Step: 4"'
echo z >> f.txt
git config core.hooksPath /dev/null 2>/dev/null; sed -i 's|^- Test: .*|- Test: `false`|' AGENTS.md; git add AGENTS.md; git commit -qm agents --no-verify; git config --unset core.hooksPath
refute "mise-commit fails and restores the plan when a hook rejects" .claude/tools/mise-commit add-search 2 "Another" "x" f.txt
check "plan restored after failed commit" sh -c "test -f docs/plans/done-add-search.md && ! grep -q '^2\. \[NOW\]' docs/plans/done-add-search.md"
git reset -q; git checkout -q -- . 2>/dev/null
m=$(mktemp)
good() { printf '%s\n' "$1" > "$m"; }
good "Fix typo

Fixed a typo in the readme.

Plan: none
Step: -

Co-Authored-By: Claude <noreply@anthropic.com>"
check "commit-msg accepts a good message" .claude/hooks/commit-msg.sh "$m"
good "fix typo"
refute "commit-msg rejects a bad message" .claude/hooks/commit-msg.sh "$m"
good "$(printf 'x%.0s' $(seq 51))

body

Plan: none
Step: -

Co-Authored-By: Claude <noreply@anthropic.com>"
refute "commit-msg rejects a 51-char title" .claude/hooks/commit-msg.sh "$m"

# fixes: qa-gate without sha1sum, hooksPath, staged guard, .gitignore newline
d5=$(mktemp -d) && cd "$d5" && git init -q . && git config user.email t@t && git config user.name t && export CLAUDE_PROJECT_DIR=$d5
sh "$root/mise/scaffold.sh" >/dev/null 2>&1; git add -A; git commit -qm base --no-verify
mkdir -p stub && printf '#!/bin/sh\nexit 127\n' > stub/sha1sum && chmod +x stub/sha1sum; echo dirty >> README.md
gate() { echo '{}' | PATH=$d5/stub:$PATH .claude/hooks/qa-gate.sh; }
check "qa-gate lets change 1 through" gate
echo d2 >> README.md; check "qa-gate lets change 2 through" gate
echo d3 >> README.md; refute "qa-gate fires on change 3 even without sha1sum" gate
check "qa-gate fires only once per state" gate
git checkout -q -- README.md; rm -rf stub; echo x > docs/only.md; git add docs/only.md; sed -i "s/^- Test[^:]*: .*/- Test: \`false\`/" AGENTS.md; git add AGENTS.md
check "pre-commit skips tests on docs-only commit" .claude/hooks/pre-commit.sh
git reset -q; git checkout -q -- AGENTS.md; rm docs/only.md
echo a > unrelated.txt; git add unrelated.txt; echo b > mine.txt
refute "mise-small refuses when other changes are staged" .claude/tools/mise-small "add mine" "mine.txt" mine.txt
check "refusal leaves no log line" sh -c "! grep -q 'add mine' docs/small_changes.md"
git reset -q unrelated.txt; rm unrelated.txt
refute "mise-small with no files and nothing staged fails" .claude/tools/mise-small "x" "y"
check "mise-small commits exactly the given file" sh -c '.claude/tools/mise-small "add mine" "mine.txt" mine.txt && git show --stat --format= HEAD | grep -q mine.txt'
d6=$(mktemp -d) && cd "$d6" && git init -q . && git config core.hooksPath .husky && printf 'foo' > .gitignore
check "scaffold does not link when core.hooksPath is set" sh -c "CLAUDE_PROJECT_DIR=$d6 sh '$root/mise/scaffold.sh' | grep -q 'core.hooksPath' && ! test -e .git/hooks/pre-commit"
check "audit reports core.hooksPath" sh -c "CLAUDE_PROJECT_DIR=$d6 .claude/tools/mise-audit | grep -q 'core.hooksPath'"
check ".gitignore without trailing newline is not corrupted" sh -c "grep -qx foo .gitignore && grep -qx '.env' .gitignore"
rm -rf "$d5" "$d6"; cd "$d"; export CLAUDE_PROJECT_DIR=$d
# merge into an existing settings.json without losing it
d2=$(mktemp -d) && cd "$d2" && git init -q . && mkdir .claude && echo '{"model":"x","hooks":{"Stop":[{"hooks":[{"type":"command","command":"echo mine"}]}]}}' > .claude/settings.json
check "scaffold merges existing settings.json" sh "$root/mise/scaffold.sh"
check "merge keeps user keys and hooks" sh -c 'grep -q "echo mine" .claude/settings.json && grep -q qa-gate.sh .claude/settings.json && grep -q "\"model\"" .claude/settings.json'
rm -rf "$d" "$d2" "$m"
[ $fails -eq 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
