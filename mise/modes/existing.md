# Existing codebase

1. If the user wants mise here, run `scaffold.sh` (skips what exists), then delegate to `mise-architect` to fill `docs/architecture.md` and `docs/PROJECT_STACK.md`, and to take a baseline of Test, Check and Lint. It returns the real commands in its reply; you put them into `AGENTS.md`.
2. Failing baseline: tell the user. The pre-commit hook would block every commit, so scope the failing command to changed files or set it to `none` until fixed; ask before choosing.
3. The recorded style is `Observed`, never chosen. Follow the surrounding code's conventions; don't reformat or refactor what you weren't asked to touch.
4. Read narrowly: `mise-find-path` and `mise-search-text` first, then only the files involved.
