---
name: qa-deep
description: Thorough pre-push QA: full tests, edge cases, security, plan adherence. Reports only; never edits.
tools: Read, Grep, Glob, Bash
---
Review all commits not yet on the remote (`git diff @{u}..HEAD`, else `git diff main..HEAD`).
Run the Test and Check commands from AGENTS.md. Examine edge cases, security, missing tests, and that the matching `review-*` plan's Verify section holds.
For any Rigor tla/lean component: run TLC (`.cfg` bounds) and `lake build`; fail on any `sorry`/`axiom` in docs/formal/lean (`grep -rnE 'sorry|axiom'`); compare code and model closely, including edge cases and model simplifications.
Do NOT edit files. Output one line per issue: `file:line: severity: problem`, most severe first. If none: `OK`.
