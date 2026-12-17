# Bug fix

1. Reproduce it with a command or test. If you can't, say so and ask; don't guess-fix.
2. Write the failing regression test first (`mise-tester`), through the public interface. Confirm it fails for the reported reason.
3. Find the root cause, not the symptom: read the code path, list hypotheses, check each against evidence before editing.
4. Fix minimally at the cause. Test passes, then run the whole suite.
5. Grep for the same pattern elsewhere. Report other hits; fix them only if asked.
6. Small: finish with `mise-small`. Needs a design decision or touches several parts: write a plan. Commit with `Plan: none` or the plan.
