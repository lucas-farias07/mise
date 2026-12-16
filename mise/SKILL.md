---
name: mise
description: Scaffold or audit a project layout so the AI finds everything it needs (AGENTS.md, docs/, plan files, lint/QA hooks, QA/fixer/modeler/prover subagents), and govern how features are planned and checked. Use when starting a project, or when the user says "mise", "scaffold", "set up project docs/hooks", or "audit the layout".
---

# Mise

Copy from `templates/` (they double as the reference example). Never overwrite existing files; merge hooks into an existing `.claude/settings.json`. Fill `<...>` from the repo; ask only what can't be inferred (purpose, stack, lint/check commands). If a layout partly exists, run `.claude/tools/mise-audit` (copy it first if missing) and report gaps; fix only if asked. If `CLAUDE.md` exists, reduce it to `See @AGENTS.md`.

## Layout
```
AGENTS.md                 commands, conventions, boundaries (<60 lines)
README.md
.gitignore (copy of templates/gitignore)                      ignores .claude/.*-stamp
docs/architecture.md      system as it is now, incl. its Style
docs/plans/               todo-|review-|done-<feature>.md
docs/formal/{tla,lean}/   required once any plan has Rigor != none
.claude/settings.json
.claude/hooks/{lint,qa-gate,push-gate,commit-msg}.sh      (chmod +x)
.git/hooks/commit-msg   symlink to ../../.claude/hooks/commit-msg.sh (create if absent; if another commit-msg hook exists, tell the user instead of replacing it)
.claude/tools/mise-{list-plans,set-plan-status,mark-step,check-plan,find-path,search-text,changes,formal-gaps,audit}   (chmod +x; allowlisted in settings.json)
.claude/agents/{qa-quick,qa-deep,fixer,fixer-deep,mise-modeler,mise-prover}.md
```

## Feature workflow
1. Write `docs/plans/todo-<feature>.md` from `_template.md` (Goal, Rigor, Tools, Steps, Verify). Add `-<id>` only if names may repeat.
2. `Rigor: none|tla|lean`. If not `none`: read `formal.md` and get the user's OK on the tier.
3. Show the plan; build after approval.
4. Status lives in the filename only: `todo-` -> `review-` when built -> `done-` when reviewed, via `.claude/tools/mise-set-plan-status`. Progress is one `[NOW]` marker on the step last done (`2. [NOW] Create the DB`); move it with `mise-mark-step` after each step, so a new session resumes after it. Never tick or annotate steps otherwise. Don't read `done-*` unless asked.
   Content changes only when the plan itself changes (user redirect, deviation). Keep the original text and add an indented `update: <what changed and why>` line under the affected part; never rewrite or delete it.
5. Commit after each finished step, in the format in `AGENTS.md` (enforced by the commit-msg hook): title <=50 chars, short body paragraphs, `Plan:`/`Step:`/`Status:` lines, Co-Authored-By. The commit must work (Check passes), include the plan file, and say when it switched the plan's status.
6. Deviations and learnings go in `docs/architecture.md`.

## Quality loop (hooks)
- PostToolUse (Edit/Write): `lint.sh` lints the file (`.tla` via SANY, `.lean` via lake). Failures come back to you.
- Stop: `qa-gate.sh` blocks once per changed state. Run `qa-quick` (read-only; reports only), then give each issue to `fixer` (issues it answers `ESCALATE:` go to `fixer-deep`).
- Before `git push`: `push-gate.sh` blocks once per HEAD. Ask the user whether to run `qa-deep` first, then retry.

## Decisions belong to the user
- **Architecture:** never pick a style (hexagonal, layered, MVC, monolith vs services, ...). If the task needs one and `docs/architecture.md` has no `Style`, give 2-3 options with one-line trade-offs, ask, then record the answer there. Otherwise follow the recorded style.
- **Blocked or costly path:** keep the objective fixed. Look for an easier route to the same objective, list the options (including the current one) with their cost, and ask before switching. Never switch silently, and never narrow the objective to make it easier.
- Also ask before: new dependencies, schema changes, deleting files, pushing.
