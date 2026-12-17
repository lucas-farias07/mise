# Feature workflow

1. Write `docs/plans/todo-<feature>.md` from `_template.md` (Goal, Rigor, Tools, Steps, Verify), or have `mise-designer` draft it. Add `-<id>` only if names may repeat.
2. `Rigor: none|tla|lean`, limited by `Formal mode:` in `AGENTS.md` (missing = tla-lean; `off` = always `none`, skip this step and `formal.md`). `tla` = concurrency, protocols, state machines, retries/idempotency (proves the design); `lean` = pure logic where an error is unacceptable: parsers, money/arith, bounds, allocators (proves a model of the code); `none` = the rest. Always state the choice and reason when showing the plan, even `none`. If not `none`: read `formal.md` and get the user's OK on the tier.
3. Show the plan; build after approval.
4. Status lives in the filename only: `todo-` -> `review-` when built -> `done-` when reviewed, via `.claude/tools/mise-set-plan-status`. Progress is one `[NOW]` marker on the step last done (`2. [NOW] Create the DB`); move it with `mise-mark-step` after each step, so a new session resumes after it. Never tick or annotate steps otherwise. Don't read `done-*` unless asked.
   Content changes only when the plan itself changes (user redirect, deviation). Keep the original text and add an indented `update: <what changed and why>` line under the affected part; never rewrite or delete it.
5. Plan `Verify` items are runnable commands; have `mise-tester` pick the extra checks.
6. Commit after each finished step with `mise-commit` (format and rules in `AGENTS.md`). Run `mise-verify <feature>` before setting `review`.
7. Deviations and learnings go in `docs/architecture.md`.
