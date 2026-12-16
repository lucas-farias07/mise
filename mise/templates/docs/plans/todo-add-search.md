# Add search

Example plan (rename prefix as work progresses: todo- -> review- -> done-).

## Goal
Let users find items by name via `app search <term>`.

## Rigor
none - ordinary lookup, no concurrency, not zero-error.

## Tools
- `src/store.js`: reuse `list()`; no new dependency.
- `node --test` for tests.

## Steps
1. Add `search(term)` to `src/store.js` (case-insensitive substring).
   update: also match on tags (user request).
2. Register `search` command in `src/cli.js`.
3. Add tests in `test/search.test.js`.
4. Add a row for the command in `docs/architecture.md`.

## Verify
- `npm test` passes.
- `app search tom` lists "Tomato" and not "Basil".
