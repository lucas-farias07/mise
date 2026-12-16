# mise

mise en place: a Claude Code skill that scaffolds/audits project layout: AGENTS.md, docs/, plan recipes, lint/QA hooks, QA, fixer, TLA+ modeler and Lean prover subagents.

The skill is plain markdown and shell. It needs no npm, no node, no dependencies.

## Install (no npm)
```sh
git clone <repo> && cd mise
ln -s "$PWD/mise" ~/.claude/skills/mise   # live-linked, or:
sh bin/install.sh                          # copies into ~/.claude/skills/mise
```

## Install (optional, via npm)
```sh
npx mise-skill
```
`package.json` exists only as a distribution channel; it runs the same `bin/install.sh`.

## Install (skills CLI, from GitHub)
```sh
npx skills add <github-user>/mise
```

Then in any project: `/mise`.
