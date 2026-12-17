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
  <a href="#work-modes">Work modes</a> ·
  <a href="#how-a-feature-gets-built">Feature workflow</a> ·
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

On a new project, `scaffold.sh` creates the layout. On an existing codebase it copies only what is missing and a subagent maps the code into `docs/`. If part of the layout is already there, it audits and reports the gaps. Existing files aren't overwritten, except that `CLAUDE.md` is reduced to a pointer to `AGENTS.md`.

## Work modes

Every task starts with one line, e.g. `Doing: todo-add-search.md steps 1-2` or `Doing: bug - slugify on empty input`.

| Request | What happens |
|---|---|
| Feature | A plan first, then build after you approve (below) |
| Small change (one sentence, no design decision) | No plan. Done, then one line in `docs/small_changes.md`: `<date time>: <description> - <target>` |
| Bug | Reproduce, failing test first, root cause, minimal fix, full suite, grep for the same bug elsewhere |
| Refactor | Tests before (red means stop), no behaviour change, same results after |
| Migration | Uses your stack's own tool (named in `docs/PROJECT_STACK.md`); asks first, keeps it reversible, verifies on a copy |
| PR / diff review | `qa-change-reviewer`, read-only, one line per issue plus a verdict |
| Existing codebase | `mise-architect` maps it, takes a baseline of Test/Check/Lint, records the observed style without choosing one |

## How a feature gets built

1. **Plan:** the agent writes `docs/plans/todo-<feature>.md` with Goal, Rigor, Tools, Steps and Verify.
2. **Approve:** you review the plan before anything is built.
3. **Build:** once built, the plan is renamed to `review-<feature>.md`.
4. **Review:** once reviewed, it becomes `done-<feature>.md`.

The filename is the status. A single `[NOW]` marker sits on the step last done, so a new session resumes right after it. When a plan changes, the original text stays and an `update:` line records what changed and why.

## Commits

One commit per finished plan step, and each one must work: a `pre-commit` hook runs the project's Lint, Check and Test commands and blocks the commit if one fails. A `commit-msg` hook rejects anything that doesn't follow this shape, for you and for the agent:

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

## Tests

Each step that adds behaviour adds a few tests for its basic behaviour: the main path plus the one or two edge cases that matter. Not a thousand tests for simple code: no tests for trivial code, no near-duplicates. A bug fix gets the test that would have caught it. Plan `Verify` items are runnable commands, and `qa-deep` runs them. Beyond unit tests, `mise-tester` picks from 10 common checks (boot smoke test, end to end, contract, dependency failure, input boundaries, config failure, integration, regression, security, repeat/parallel) and writes them.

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

To switch it off, set the line in `AGENTS.md` to `Formal mode (tla-lean | tla-only | lean-only | off): off`. Plans are then always `Rigor: none` and the agent doesn't discuss it; `mise-check-plan` flags anything else. QA still runs.

Know the limits: TLC only explores the bounds you configure, and a Lean proof covers the model, not your source code.

## Subagents

Each runs in its own context, so its instructions only load when it is used.

| Agent | Role |
|---|---|
| `mise-designer` | Drafts the plan: interfaces, steps, Rigor, runnable Verify. Writes only the plan |
| `mise-architect` | Maps an existing codebase into `docs/`; lays out style options (never picks one) |
| `mise-tester` | Picks and writes tests and checks for a plan, bug or refactor |
| `qa-quick` | Fast, read-only check for big problems (Haiku) |
| `qa-deep` | Thorough check of your unpushed commits before pushing |
| `qa-change-reviewer` | Read-only review of any PR, branch or diff, no plan needed |
| `fixer` | Fixes what QA reports (Sonnet, low effort); answers `ESCALATE:` when the cause isn't obvious |
| `fixer-deep` | Same job at high effort, for what `fixer` escalates |
| `mise-modeler` | Writes TLA+ specs |
| `mise-prover` | Models code in Lean and proves properties |

<details>
<summary><strong>What gets created in your project</strong></summary>

```
AGENTS.md
CLAUDE.md                   # just: See @AGENTS.md (so Claude Code loads it)
README.md
.gitignore
docs/architecture.md
docs/PROJECT_STACK.md      # language, tools, how migrations are done here
docs/small_changes.md      # one line per change too small for a plan
docs/plans/
docs/formal/{tla,lean}/    # only if a plan needs rigor
.claude/settings.json
.claude/hooks/
  lint.sh                  # lint the edited file
  qa-gate.sh               # block every 3rd change (MISE_QA_EVERY) to run qa-quick
  push-gate.sh             # block once per HEAD before git push
  commit-msg.sh            # reject commit messages that break the format
  pre-commit.sh            # run Lint, Check and Test; block the commit if one fails
.claude/tools/             # cheap, capped commands so the agent doesn't improvise
  mise-list-plans        # list plans by status, with their goal with the current step (mise-list-plans review = what awaits review)
  mise-small             # log a small change in docs/small_changes.md and commit it
  mise-resume            # open plan, next step, Verify commands, git state (session start)
  mise-run               # test|check|lint from AGENTS.md: one PASS line or the failure tail
  mise-verify            # run a plan's Verify commands, one PASS/FAIL line each
  mise-commit            # finish a plan step: move [NOW], rename plan, build the commit message
  mise-set-plan-status   # change a plan's status (renames the prefix)
  mise-mark-step         # move the [NOW] marker to the step last done
  mise-check-plan        # plan format problems (sections, update: lines, one [NOW])
  mise-audit             # gaps in the mise layout
  mise-find-path         # find files by path
  mise-search-text       # capped grep, skips ignored files and done-* plans
  mise-changes           # status + diffstat + unpushed commits
  mise-formal-gaps       # sorry/axiom in Lean, TLA specs missing a .cfg
.claude/agents/
  qa-quick qa-deep qa-change-reviewer   # read-only QA
  fixer fixer-deep                      # fix what QA reports
  mise-designer mise-architect mise-tester
  mise-modeler mise-prover              # TLA+ / Lean, only with Rigor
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

Then open any project in Claude Code and run `/mise`, or just describe the work: the skill is written to trigger on any build, fix, refactor, review or setup request.

If a project was never scaffolded and you just ask for a task, the skill leaves the project alone: it follows the rules in its own `AGENTS.md` template, runs the template tools directly, and offers to scaffold at the end.

`.gitignore` is built in two layers, never overwritten: a short safety block (`.env`, keys, deps, logs), then the matching language template from [github/gitignore](https://github.com/github/gitignore), picked by manifest files (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `pom.xml`, ...) and fetched at scaffold time. Offline, only the safety block is added and it says so.

To scaffold without the model: `sh ~/.claude/skills/mise/scaffold.sh` in a repo root (add `--formal` for `docs/formal/`). It never overwrites and prints what it created and skipped.

## Testing the skill

- `npm test` (or `sh tests/run.sh`): deterministic tests for `scaffold.sh`, the tools and the git hooks, in a throwaway repo. Run it after any change to `mise/templates/` or `scaffold.sh`.
- `evals/evals.json`: behaviour evals (does the model follow the workflow?). Each has a prompt, a repo setup and checkable assertions. Run them with the `skill-creator` skill, which runs every prompt with and without mise and grades the assertions; or by hand in a scratch repo, using the assertions as a checklist.

## Requirements

- Claude Code only, for now
- git and a Unix-like system (the hooks and `scaffold.sh` are POSIX `sh`; the hooks also use `python3`; `scaffold.sh` uses it to merge `settings.json`)
- No npm or Node needed
- Only for `tla`: Java and `tla2tools.jar`
- Only for `lean`: Lean 4 via `elan`

If a formal tool is missing, its hook is skipped, so nothing has been verified.

## License

MIT
