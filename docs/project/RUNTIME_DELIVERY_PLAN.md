# Reliable delegation in MoonClaw

The [runtime review](MOONCLAW_RUNTIME_REVIEW_2026-12-12.md) records the
starting evidence. The acceptance scenario is a caller who loses the CLI
after submission and returns with only a reference. They should be able to
inspect the run, distinguish partial output from completion, and open the
right revision without repeating any work.

## Phases and gates

1. **Observation and recovery.** Separate status reads from store startup.
   Reconcile only durable completion evidence. Exercise interrupted output,
   cancelled work, repeated reads and incomplete artifacts.
2. **Time and retry.** Correct signed wraparound, persist full-width retry
   deadlines and handle legacy checkpoints. Exercise early, due, restart and
   ambiguous cases. Keep scheduling with the existing runtime.
3. **Receipts and batch inspection.** Carry a scoped reference through
   submission and lookup. Reuse retained artifacts and revision checks.
   Exercise colliding IDs across stores, changed bytes and mixed batches.
4. **Failure and decision evidence.** Move provider classification out of
   the daemon. Preserve safe failure details and distinguish default analysis
   labels from explicit decisions. Test quota, transient failures, cancellation
   and recovery, and show actionable evidence on the operator surface.
5. **Continuity and release.** Replay existing long-turn, journal, one-off
   and tool recovery checks. Remove stale setup, document concrete commands,
   run native and Rabbita checks and tests, inspect interfaces and verify the
   pushed main revision.

## Boundaries

Keep one execution loop, existing stores and journals. Avoid extra model
calls for inspection or verification. A product chooses which facts to
accept and which inputs to rerun. The dispatcher controls cross-job pauses,
and the provider owns the scope of a quota reset. A new ID or a plausible
report alone cannot prove that an effect is safe to repeat.
