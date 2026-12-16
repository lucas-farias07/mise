# AGENTS.md

## Project
<one sentence: what it is, who it's for>

## Commands
- Install: `<cmd>`
- Run: `<cmd>`
- Test: `<cmd>`
- Check (compile/typecheck): `<cmd>`   <!-- qa-quick -->
- Lint: `<cmd>`   <!-- .claude/hooks/lint.sh -->
- TLC (tla): `java -cp .claude/tla2tools.jar tlc2.TLC -config docs/formal/tla/<X>.cfg docs/formal/tla/<X>.tla`
- Lean (lean): `cd docs/formal/lean && lake build`

## Where things are
`docs/architecture.md` (incl. Style), `docs/plans/`, `docs/formal/`.

## Workflow
- Feature request: write `docs/plans/todo-<feature>.md` first. Status is the filename prefix: todo -> review (built) -> done (reviewed). Progress is one `[NOW]` marker on the step last done (`mise-mark-step`); move it after each step. Ignore `done-*`. If the plan itself changes, keep the old text and add an indented `update: <change, why>` under it; never rewrite or delete.
- Plan `Rigor`: none | tla (`mise-modeler` specs first) | lean (code stays in project language; `mise-prover` proves a Lean model in `docs/formal/lean/`; code must match it; no `sorry`/`axiom`).
- QA agents report only; `fixer` fixes. If `fixer` replies `ESCALATE:`, give that issue to `fixer-deep`.
- After context compaction or in a new session: run `mise-list-plans`, re-read the plan marked `[at step N]` and `docs/architecture.md`; continue after step N.

## Commits (enforced by `.claude/hooks/commit-msg.sh`)
One commit per finished plan step, working (Check passes). Include the plan file (moved `[NOW]`, status rename) in it. Never push without asking.
```
<title, max 50 chars>

<what was done: short paragraphs, ~2 lines each>

Plan: <feature>          (or `none`)
Step: <n>                (or `-`)
Status: todo -> review   (only if this commit switched it)

Co-Authored-By: Claude <noreply@anthropic.com>
```

## Decisions are the user's
- Never choose an architecture style. If none is recorded in `docs/architecture.md`, offer 2-3 options with trade-offs, ask, record the answer.
- If a path is blocked or too costly: keep the objective, find easier routes to it, list options with cost, ask before switching.
- Ask before: new dependencies, schema changes, deleting files, pushing (offer `qa-deep`).
- Never: commit secrets, edit generated files.

## Tools (`.claude/tools/`, use instead of ad-hoc shell)
- `mise-list-plans [todo|review|done|all]`: plans with goal and `[at step N]` (default: open ones). `mise-list-plans review` = what awaits review.
- `mise-set-plan-status <feature> <todo|review|done>`: change plan status. `mise-mark-step <feature> <n|clear>`: move `[NOW]`.
- `mise-check-plan <feature>`: plan format problems. `mise-audit`: layout gaps.
- `mise-find-path <text>`: locate files by path. `mise-search-text <regex> [path]`: capped grep.
- `mise-changes`: status + diffstat + unpushed commits. `mise-formal-gaps`: sorry/axiom and missing .cfg.

## Conventions
- <style rules that differ from defaults>
