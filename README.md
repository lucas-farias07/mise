<div align="center">

<h1>🔪 mise</h1>

<p><em>like <strong>mise en place</strong>: everything in its place before you start cooking</em></p>

<p>A Claude Code skill that sets up a project so the AI can find what it needs,<br>
plan before it builds, and get its work checked.</p>

<p>
  <img alt="Claude Code skill" src="https://img.shields.io/badge/Claude_Code-skill-d97757">
  <img alt="Markdown and shell" src="https://img.shields.io/badge/built_with-markdown_%2B_shell-4c566a">
  <img alt="MIT license" src="https://img.shields.io/badge/license-MIT-2ea44f">
</p>

<p>
  <a href="#what-it-does">What it does</a> ·
  <a href="#how-a-feature-gets-built">Workflow</a> ·
  <a href="#install">Install</a>
</p>

</div>

## What it does

AI-assisted coding tends to drift: the agent forgets the conventions, picks an architecture you didn't ask for, or calls something done before checking it. mise gives each project a small, predictable structure that counters this.

- **Gives the agent a map.** A short `AGENTS.md` with commands and boundaries, plus `docs/` for architecture and plans.
- **Plans before code.** Each feature starts as a written plan that you approve.
- **Checks the work.** Hooks lint edited files and prompt a QA pass; subagents report issues and fix them.
- **Proves what matters.** Critical parts can be modeled in TLA+ or proven in Lean.
- **Leaves decisions to you.** Architecture, new dependencies, schema changes, deletions and pushes are asked first.

On a new project it creates the layout. On an existing one it fills in only when you ask: if part of the layout is already there, it audits and reports the gaps. Existing files aren't overwritten, except that `CLAUDE.md` is reduced to a pointer to `AGENTS.md`.

## How a feature gets built

1. **Plan:** the agent writes `docs/plans/todo-<feature>.md` with Goal, Rigor, Tools, Steps and Verify.
2. **Approve:** you review the plan before anything is built.
3. **Build:** once built, the plan is renamed to `review-<feature>.md`.
4. **Review:** once reviewed, it becomes `done-<feature>.md`.

The filename is the status. A single `[NOW]` marker sits on the step last done, so a new session resumes right after it. When a plan changes, the original text stays and an `update:` line records what changed and why.

## Commits

One commit per finished plan step, and each one must work. A `commit-msg` hook rejects anything that doesn't follow this shape, for you and for the agent:

```
Add search to the store                  <- title, 50 chars max

Added search(term) with case-insensitive
substring match.

Wired it into the CLI as `app search`.

Plan: add-search                         <- plan name, so the commit is traceable
Step: 2
Status: todo -> review                   <- only when the commit switched it

Co-Authored-By: Claude <noreply@anthropic.com>
```

## Quality loop

| When | What happens |
|---|---|
| After each edit | The edited file is linted and failures go back to the agent |
| When the agent stops | It's blocked once to run `qa-quick`, then `fixer` handles each issue |
| Before `git push` | It's blocked once to ask you whether to run `qa-deep` |

## Formal verification (opt-in)

Each plan declares a rigor level. The agent proposes it and you confirm.

| Rigor | Use it for | What it checks |
|---|---|---|
| `none` | Ordinary code (the default choice) | No formal work |
| `tla` | Concurrency, protocols, state machines, retries | The **design** |
| `lean` | Parsers, money math, allocators, bounds | A **model** of the code |

Know the limits: TLC only explores the bounds you configure, and a Lean proof covers the model, not your source code.

## Subagents

| Agent | Role |
|---|---|
| `qa-quick` | Fast, read-only check for big problems (Haiku) |
| `qa-deep` | Thorough check before pushing |
| `fixer` | Fixes what QA reports (Sonnet, low effort); answers `ESCALATE:` when the cause isn't obvious |
| `fixer-deep` | Same job at high effort, for what `fixer` escalates |
| `mise-modeler` | Writes TLA+ specs |
| `mise-prover` | Models code in Lean and proves properties |

<details>
<summary><strong>What gets created in your project</strong></summary>

```
AGENTS.md
README.md
.gitignore
docs/architecture.md
docs/plans/
docs/formal/{tla,lean}/    # only if a plan needs rigor
.claude/settings.json
.claude/hooks/
  lint.sh                  # lint the edited file
  qa-gate.sh               # block once per change to run qa-quick
  push-gate.sh             # block once per HEAD before git push
  commit-msg.sh            # reject commit messages that break the format
.claude/tools/             # cheap, capped commands so the agent doesn't improvise
  mise-list-plans        # list plans by status, with their goal with the current step (mise-list-plans review = what awaits review)
  mise-set-plan-status   # change a plan's status (renames the prefix)
  mise-mark-step         # move the [NOW] marker to the step last done
  mise-check-plan        # plan format problems (sections, update: lines, one [NOW])
  mise-audit             # gaps in the mise layout
  mise-find-path         # find files by path
  mise-search-text       # capped grep, skips ignored files and done-* plans
  mise-changes           # status + diffstat + unpushed commits
  mise-formal-gaps       # sorry/axiom in Lean, TLA specs missing a .cfg
.claude/agents/
```

</details>

## Install

```sh
git clone <repo> && cd mise
sh bin/install.sh
```

<details>
<summary><strong>Other ways to install</strong></summary>

Live-linked, for working on the skill:

```sh
mkdir -p ~/.claude/skills
ln -s "$PWD/mise" ~/.claude/skills/mise
```

With Node, through npm or the skills CLI:

```sh
npx mise-skill
npx skills add <github-user>/mise -g
```

</details>

Then open any project in Claude Code and run `/mise`.

## Requirements

- Claude Code
- No npm or Node needed
- Only for `tla`: Java and `tla2tools.jar`
- Only for `lean`: Lean 4 via `elan`

If a formal tool is missing, its hook is skipped, so nothing has been verified.

## License

MIT
