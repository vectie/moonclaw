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

## Implemented flow

```mermaid
flowchart TD
  caller[Caller with an approved packet] --> import[Confirm import or bind exact oneoff]
  import --> pending[Pending run and scope]
  pending --> lease{Can this attempt acquire its lease?}
  lease -->|Yes| handler[Existing workflow and step handlers]
  lease -->|No| inspect[Read only the selected records]
  handler -->|Model or tool work| owner[Provider or effect owner]
  owner -->|Output or failure| handler
  handler -->|Best effort copies| workspace[Workspace]
  handler -->|Retained bytes and metadata| artifact[Artifact revision]
  handler -->|After output checks and adaptive work| step[Step checkpoint]
  step --> terminal[Run outcome]
  step --> recovery[Startup checks idle running attempts]
  artifact -->|Check pinned bytes| recovery
  recovery -->|All steps terminal| terminal
  recovery -->|Evidence incomplete| inspect
  terminal -->|Eligible failure| retry[Job retry policy and epoch deadline]
  retry -->|Due within budget| pending
  terminal --> inspect
  pending --> inspect
  inspect --> receipt[Status or batch receipt]
  receipt -->|Selected successful revision| report[Verify producer and digest]
  artifact --> report
  report --> review[Product review]
  receipt -->|Input or unresolved effect| caller
```

A workspace copy can precede adaptive review. It has no path to the terminal
decision. The run index accelerates lookups and preserves legacy entries.
Newer per-run records take precedence, including when an expected step is
missing. Status reads never rebuild an index.

## Delivery record

| Phase | Shipped behavior | Regression evidence |
| --- | --- | --- |
| 1 | Separate inspection from startup, hold an execution lease, replace checkpoints atomically and update the shared run index by changed row. Remove workspace promotion and guessed finish times. | [Store fixtures](../../job/system_storage_wbtest.mbt) exercise a live owner, missing step, draft output, cancellation and stale writers. |
| 2 | Persist `next_retry_epoch_ms_v2` and retain the old low bits. A missing or inconsistent epoch holds the retry. After reconciling effects, an authorized fresh manual run clears the old retry state. | [Clock fixtures](../../job/runtime_wbtest.mbt) cover both sides of signed rollover, restart, legacy data and provider delay. |
| 3 | Add a scoped receipt to confirmed responses. Batch lookup preserves input order and isolates mismatches. Report reads verify one producing step and retained revision. | [Receipt fixtures](../../job/run_receipt_wbtest.mbt) use colliding IDs, changed bytes and repeated recovery. Two initial executions across two homes are the only model calls. |
| 4 | Share HTTP classification, stop retries for known prerequisites, label default decisions and show guidance on the operator surface. Require a declared patch receipt before accepting the step. | [Class tests](../../internal/openai/provider_failure_wbtest.mbt), [task stream tests](../../cmd/daemon/task_stream_resume_wbtest.mbt) and [operator fixtures](../../ui/rabbita-job/main/run_evidence_wbtest.mbt) cover invalid resets, transient delays, unsaved terminals and provenance. |
| 5 | Keep the existing MoonCode loop. Persist cancellation before releasing gates, align replay fixtures with current tool events and MoonBit, and check the bundled guide in CI. | [Service lifecycle](../../cmd/daemon/mooncode_runtime_service.mbt), [active cancellation](../../cmd/daemon/mooncode_runtime_active_cancel_wbtest.mbt), [post-commit repair](../../cmd/daemon/mooncode_runtime_post_commit_wbtest.mbt) and [oneoff](../../job/external_oneoff_wbtest.mbt). |

Use the [operator walkthrough](../external_proposal_packet.md#reconnect-and-open-an-exact-report)
to exercise the public CLI. Run the nested UI checks before the native suite,
which also exercises authenticated gateway integration.

```sh
(cd ui/rabbita-job && moon check --target js && moon test --target js --frozen)
moon check --target native --frozen
moon test --target native --frozen --jobs 3
moon info && moon fmt
git diff --check
```

## Local verification · 12 December 2026

All five phases passed their local checks. On the integrated source at
`817e2b2e`, the native suite passed 1,861 tests and the Rabbita JavaScript
suite passed 75. Native type checking, interface generation, formatting and
`git diff --check` passed. Regenerating the interfaces left no changes.

The built proposal CLI was also exercised with temporary stores and synthetic
records. Two lookups preserved the metadata file's inode, size and modification
time. Batch lookup isolated a wrong home and a wrong attempt. Report retrieval
returned the original bytes, rejected a different revision and detected
changed content. A quota response omitted the raw body. A legacy retry
checkpoint surfaced as `inspect_checkpoint`.

These checks used offline fixtures. The opt-in delayed MoonGate integration,
a live provider batch and long-running deployment tests remain separate
operational checks. The [product maturity and release gates](../PRODUCT_CONTRACT.md)
are unchanged.

## Follow-up after delivery

The [delegation review at 88d7a600](DELEGATION_AFTER_RETRY.md) records five
additional probes covering concurrent retries, cancellation, reconnecting,
artifact reuse and whole-step usage. The follow-up
[delivery record](DELEGATION_AFTER_RETRY.md#delivery-record) describes the
implemented behavior and its replay tests.

## Boundaries

Keep one execution loop, existing stores and journals. Avoid extra model
calls for inspection or verification. A product chooses which facts to
accept and which inputs to rerun. The dispatcher controls cross-job pauses,
and the provider owns the scope of a quota reset. A new ID or a plausible
report alone cannot prove that an effect is safe to repeat.
