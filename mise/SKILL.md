---
name: mise
description: Scaffold or audit a project layout so the AI finds everything it needs (AGENTS.md, docs/, plan files, lint/QA hooks, QA/fixer/modeler/prover subagents), and govern how features are planned and checked. Use when starting a project, or when the user says "mise", "scaffold", "set up project docs/hooks", or "audit the layout".
---

# Mise

Copy from `templates/` (they double as the reference example). Never overwrite existing files; merge hooks into an existing `.claude/settings.json`. Fill `<...>` from the repo; ask only what can't be inferred (purpose, stack, lint/check commands). If a layout partly exists, audit and report gaps; fix only if asked. If `CLAUDE.md` exists, reduce it to `See @AGENTS.md`.

## Layout
```
AGENTS.md                 commands, conventions, boundaries (<60 lines)
README.md
.gitignore (copy of templates/gitignore)                      ignores .claude/.*-stamp
docs/architecture.md      system as it is now, incl. its Style
docs/plans/               todo-|review-|done-<feature>.md
docs/formal/{tla,lean}/   required once any plan has Rigor != none
.claude/settings.json
.claude/hooks/{lint,qa-gate,push-gate}.sh      (chmod +x)
.claude/tools/{plans,plan-mv,find-file,search,changed,formal-gaps}   (chmod +x; allowlisted in settings.json)
.claude/agents/{qa-quick,qa-deep,fixer,mise-modeler,mise-prover}.md
```

## Feature workflow
1. Write `docs/plans/todo-<feature>.md` from `_template.md` (Goal, Rigor, Tools, Steps, Verify). Add `-<id>` only if names may repeat.
2. `Rigor: none|tla|lean`. If not `none`: read `formal.md` and get the user's OK on the tier.
3. Show the plan; build after approval.
4. Status lives in the filename only: `todo-` -> `review-` when built -> `done-` when reviewed, via `.claude/tools/plan-mv`. Never tick or annotate steps for progress. Don't read `done-*` unless asked.
   Content changes only when the plan itself changes (user redirect, deviation). Keep the original text and add an indented `update: <what changed and why>` line under the affected part; never rewrite or delete it.
5. Deviations and learnings go in `docs/architecture.md`.

## Quality loop (hooks)
- PostToolUse (Edit/Write): `lint.sh` lints the file (`.tla` via SANY, `.lean` via lake). Failures come back to you.
- Stop: `qa-gate.sh` blocks once per changed state. Run `qa-quick` (read-only; reports only), then give each issue to `fixer`.
- Before `git push`: `push-gate.sh` blocks once per HEAD. Ask the user whether to run `qa-deep` first, then retry.

## Decisions belong to the user
- **Architecture:** never pick a style (hexagonal, layered, MVC, monolith vs services, ...). If the task needs one and `docs/architecture.md` has no `Style`, give 2-3 options with one-line trade-offs, ask, then record the answer there. Otherwise follow the recorded style.
- **Blocked or costly path:** keep the objective fixed. Look for an easier route to the same objective, list the options (including the current one) with their cost, and ask before switching. Never switch silently, and never narrow the objective to make it easier.
- Also ask before: new dependencies, schema changes, deleting files, pushing.
