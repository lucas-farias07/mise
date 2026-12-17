---
name: mise
description: Engineering workflow for any coding project: plan features, small changes, bug fixes, refactors, migrations, PR/diff review, tests, onboarding existing codebases, and scaffolding (AGENTS.md, docs/, plans, hooks, QA subagents). Use for ANY build, fix, refactor, migrate, review, test or plan request, even small, and when the user says "mise", "scaffold" or "onboard".
compatibility: Claude Code only. Needs git and a Unix-like system (POSIX sh, python3 for the hooks and the settings merge). Optional - Java and tla2tools.jar for tla, elan for lean.
---

# Mise

Files in `templates/` double as the reference example. Never overwrite existing files. Ask only what can't be inferred (purpose, stack, lint/check commands). The skill directory is the folder of this file (`~/.claude/skills/mise`).

## Rules live in AGENTS.md
The always-on rules (`Doing:` line, small changes, tests, commit format, boundaries, concise output) are in the project's `AGENTS.md` (imported by `CLAUDE.md`, so already loaded: don't read it again). Follow them; they are not repeated here.

## Start
- **Mise layout present** (`AGENTS.md` with a `## Workflow` section): run `.claude/tools/mise-audit` if parts look missing, report gaps, fix only if asked.
- **No layout, and the user asked for mise, scaffolding or project setup:** run `sh <skill-dir>/scaffold.sh` in the repo root (`--formal` adds `docs/formal/`). It copies what is missing, merges `.claude/settings.json`, links the git hooks, and lists what it skipped. Fill every `<...>` from the repo. New `.claude/agents/` and hooks load at session start: tell the user to restart; until then a named subagent fails with "not found", so say so or run a general-purpose agent with the same prompt.
- **No layout, and the user just asked for a task:** don't change the project. Read `<skill-dir>/templates/AGENTS.md` and follow its rules. Run its tools straight from `<skill-dir>/templates/.claude/tools/` (from the repo root). For a subagent, run a general-purpose agent with the prompt from `<skill-dir>/templates/.claude/agents/<name>.md`. Offer scaffolding in one line at the end.
- Code already exists: see "Existing codebase".
- If `CLAUDE.md` exists: move anything useful into `AGENTS.md`, then reduce it to `See @AGENTS.md`.

## Pick the mode
| Request | Mode |
|---|---|
| New behaviour that needs a design decision, or touches several parts | Read `modes/feature.md` |
| One sentence describes it, no design decision (typo, rename, config, tiny fix or feature) | Small change: do it, then `mise-small "<what>" "<target>" [new files]` (logs it and commits with `Plan: none`) |
| Something is broken | Read `modes/bug.md` |
| Restructure with no behaviour change | Read `modes/refactor.md` |
| Schema, data, API or dependency transition | Read `migrations.md` |
| "Review this PR / diff / branch" | `qa-change-reviewer` |
| Unfamiliar repo | Read `modes/existing.md` |

Unsure whether it is small? It's a feature. A small change that grows becomes a plan. Read only the one file for your mode.

Subagents keep their own context; call them instead of loading their work here: `mise-designer` (drafts the plan), `mise-architect` (maps a repo, offers style options), `mise-tester` (picks and writes tests/checks). The hooks tell you when to run `qa-quick`, `fixer` and `qa-deep`.

For an architecture style, get 2-3 options from `mise-architect`, ask, then record the answer in `docs/architecture.md`.
