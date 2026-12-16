# Formal rigor (read only when a plan's Rigor is not `none`)

## Choosing the tier (propose in the plan, user confirms)
- `tla`: concurrency, distributed, protocols, state machines, ordering/retry/idempotency. Proves the *design*.
- `lean`: pure, performance-critical, zero-error-tolerance logic (parsers, money/arith, allocators, encoders, bounds). Proves a *model* of the code.
- Both when a component is a protocol with a critical pure core. `none` for everything else; don't over-apply.

## Flow
1. Plan: set Rigor, name the properties to hold (Goal drives them).
2. `tla`: `mise-modeler` first; fix the design until TLC passes, then build.
3. `lean`: write the code in the project language, then `mise-prover` models and proves it. Code and model must stay in sync; changing the code means updating the proof.
4. `docs/formal/` is required when any plan is not `none`. Link each spec/proof from `docs/architecture.md` (Rigor column) and the code (`proof:` comment).

## QA split
- PostToolUse: SANY on `.tla`, `lake env lean` on `.lean` (fast, per file).
- qa-quick: compiles + code matches model; big errors only.
- qa-deep (pre-push/commit): TLC, `lake build`, no `sorry`/`axiom`, edge cases, model simplifications.

## Limits (state them in reviews)
- TLC is bounded; passing means "no violation within the cfg bounds".
- A Lean proof covers the Lean model, not the source; the guarantee is only as good as the model's fidelity. Prefer small pure functions so the model can be near line-for-line.

## Setup
- TLA+: Java + `tla2tools.jar` at `.claude/tla2tools.jar` (or `$TLA2TOOLS`).
- Lean 4: `elan` (provides `lake`). Hooks skip silently if a tool is missing; say so to the user instead of claiming verification.
