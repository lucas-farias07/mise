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
- Feature request: write `docs/plans/todo-<feature>.md` first. Status is the filename prefix only: todo -> review (built) -> done (reviewed); no progress ticks. Ignore `done-*`. If the plan itself changes, keep the old text and add an indented `update: <change, why>` under it; never rewrite or delete.
- Plan `Rigor`: none | tla (`mise-modeler` specs first) | lean (code stays in project language; `mise-prover` proves a Lean model in `docs/formal/lean/`; code must match it; no `sorry`/`axiom`).
- QA agents report only; `fixer` fixes.

## Decisions are the user's
- Never choose an architecture style. If none is recorded in `docs/architecture.md`, offer 2-3 options with trade-offs, ask, record the answer.
- If a path is blocked or too costly: keep the objective, find easier routes to it, list options with cost, ask before switching.
- Ask before: new dependencies, schema changes, deleting files, pushing (offer `qa-deep`).
- Never: commit secrets, edit generated files.

## Tools (`.claude/tools/`, use instead of ad-hoc shell)
- `plans [todo|review|done|all]`: list plans with goal (default: open ones). `plans review` = what awaits review.
- `plan-mv <feature> <todo|review|done>`: change plan status.
- `find-file <text>`: locate files by path. `search <regex> [path]`: capped grep.
- `changed`: status + diffstat + unpushed commits. `formal-gaps`: sorry/axiom and missing .cfg.

## Conventions
- <style rules that differ from defaults>
