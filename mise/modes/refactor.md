# Refactor

1. `mise-run test` and `mise-run check` first; keep the result. Red before you start: stop and tell the user; no refactoring on red.
2. No tests covering the code: have `mise-tester` write characterization tests first.
3. Small steps, tests after each. Behaviour doesn't change, and tests aren't edited to pass (unless they tested internals you moved).
4. Run `mise-run test` and `mise-run check` after: results must match the "before" run. Commit refactors separately from behaviour changes.
