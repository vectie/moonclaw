# MoonClaw after a retry · 12 December 2026

The [five-phase delivery](RUNTIME_DELIVERY_PLAN.md) reached GitHub main at
`88d7a600`. Its 1,861 native and 75 UI tests passed. This follow-up tests a
different question. Can a caller leave after submission, return with the
original reference and make the right decision even when another attempt ran?

**Save the original receipt.** Refresh it in the same store, follow the
recorded retry and open the selected revision. The caller can do this
without another model call or a search through unrelated runs. See the
[CLI walkthrough](../external_proposal_packet.md#reconnect-and-open-an-exact-report).

The [follow-up review of request continuity](REQUEST_CONTINUITY.md)
reproduces gaps in queued launch, input persistence and replay after a
successful tool call. It records proposals for the next iteration.

## What changed for the caller

A researcher submits an analysis, disconnects and returns tomorrow. The
first attempt hit a temporary provider limit. The second finished. The
original receipt now yields this projection when refreshed with `batch`.

```json
{
  "run_id": "original",
  "status": "Failed",
  "request_action": "open_report",
  "attention": "ready",
  "latest": {
    "run_id": "recovery",
    "attempt": 2,
    "status": "Succeeded"
  }
}
```

This excerpt omits the identities and report references needed for
verification. Pass the entire `latest` receipt to `proposal report`.
The receiving product still decides whether to accept the result.

## What to remove and what to keep

| Question | Decision |
| --- | --- |
| What can disappear? | Drop the manual search for the winning attempt and the artifact-exists shortcut. |
| What was repeated? | Read one receipt projection across surfaces. Skip the judgment call when a validated patch carries a decision and no further request. |
| Which rules conflicted? | A live worker and an observer could both declare a terminal outcome. Serialize transitions and acknowledge a stop only when execution settles. |
| Which experience transfers? | Apply the existing MoonCode claim pattern and the retained artifact reader to jobs. Keep one scheduler and one model loop. |
| What is now inexpensive? | Replay failures, restarts, changed files and budget exhaustion offline. Refresh many saved references without model calls. |
| What belongs outside the runtime? | Keep product acceptance, provider quotas and reconciliation of external effects with their owners. |

## Five gaps reproduced at 88d7a600

The [original probes](https://github.com/vectie/moonclaw/blob/5a6e609886510256b705ad0fd1c75fe2f8538666/docs/examples/delegation_audit_wbtest.mbt.txt) ran in
an isolated source export with temporary stores, simulated clocks and stub
executors. Five proposed assertions failed and one comparison test passed.
These scenarios measure local behavior. They give no incident rates.

| Scenario | Observed | Consequence |
| --- | --- | --- |
| Two managers load the same due retry before either consumes it | Each created a distinct durable attempt 2 for the same failed run. Neither was executed in this probe. | A lease per run ID cannot prevent both IDs from being issued. |
| An observer cancels while the execution owner holds the lease | A fresh read showed `Cancelled`. After the owner saved success, the same run read `Succeeded`. | A caller cannot rely on the first terminal response. This exercised job APIs, separate from MoonCode service cancellation. |
| Retry succeeds after the caller saved the original failed receipt | Refreshing the original changed `await_retry` to `inspect_failure`. There was no successor reference. | A caller can resubmit completed work. |
| A prior report record survives deletion of its bytes | With opt-in `skip_if_artifact_exists`, the step succeeded with zero executor calls and an empty report list. | A record alone can suppress needed work. The [proposal compiler](../../job/compiler.mbt) currently disables this shortcut. |
| A plain answer leads to a judgment and a repair | Three stub calls supplied 30 tokens each. The step succeeded with `max_total_tokens=50` and recorded 30 tokens. | The old check applied per call. The step total understates the work. |

A control held the verified output bytes constant. Direct completion used one
call, valid follow-up judgment used two, and repairing malformed judgment
used three. All three reported 30 tokens. This measures accounting and call
count. It says nothing about the quality of skipping review on real tasks.

## Delivery plan

| Phase | Change | Exit condition |
| --- | --- | --- |
| 1 | Serialize job transitions and reserve the successor before launch | Two managers and a restart converge on one retry. Neither cancellation order reverses a terminal state. |
| 2 | Follow recorded retries from the original receipt | CLI, gateway and operator UI agree. A manual run cannot replace an attempt. |
| 3 | Verify opt-in reuse against the original producer | Missing or changed inputs and bytes cannot earn a cache hit. A valid hit opens the pinned output without calling the executor. |
| 4 | Share adaptive accounting and limits | Primary, judgment, repair and child usage remain visible. Optional work stops at the budget boundary. |
| 5 | Replay, document and release | The new probes and existing native and UI suites pass. Review interfaces and verify GitHub main. |

## Delivery record

```mermaid
flowchart TD
  input[Saved submission receipt] --> read[Validate scope, job and attempt]
  read --> first[Selected attempt]
  first -->|Failure with a due retry| lock[Scheduler checks checkpoint under the store lock]
  lock --> claim[Reserve one scoped successor]
  claim -->|Create or recover the same pending ID| worker[Acquire execution lease]
  worker --> step[Analysis step]
  stop[Operator requests stop] --> marker[Record cancellation intent]
  marker -->|Owner exits or recovery obtains lease| cancelled[Cancelled]
  step -->|Eligible verified hit| producer[Original producer and retained revision]
  step -->|Miss| calls[Primary and optional calls share the remaining budget]
  calls -->|Incomplete local tool boundary| hold[Reconcile with owner]
  calls -->|Retain report and decision| producer
  first -->|Read only| links[Follow recorded successors]
  links --> current[Request action and latest attempt]
  current -->|Select step and verify bytes| producer
  producer --> product[Receiving product reviews output]
  product -->|New input or explicit approval| input
```

### 1. Decide once and keep terminal history

[Run transitions](../../job/run_transitions.mbt) recheck the due checkpoint
under the existing store lock. The failed run holds a scoped reservation in
`successor.json`. If interrupted between reservation and launch, the next
scheduler pass uses the same ID. Only the execution lease spans handler work.

A stop during execution is a request. The owner acknowledges it at a
workflow boundary or on [gateway cancellation](../../gateway/server/job_cancellation_wbtest.mbt).
Startup can settle an abandoned running attempt once it acquires the lease.
It leaves the finish time unknown. A late stop preserves a committed success.
A stop does not roll back an external change.

### 2. Return to the same request

[One receipt reader](../../job/run_receipt.mbt) drives the CLI and gateway
snapshot. Rabbita can jump to the latest recorded retry. The selected
attempt stays pinned. Unlinked historical runs stay independent. Missing
metadata prompts inspection and a mismatched scope stops traversal. Batch
grouping is optional and uses the request action.

### 3. Reuse only work that can still be opened

[Verified reuse](../../job/analysis_reuse.mbt) is opt-in for pure analysis.
The input digest covers the configuration, role, system prompt and rendered
inputs, with the generated run ID normalized. A hit requires a successful
producer, a matching step, an accepted or no-change decision and exact
retained bytes. Opening the report or recovering the step checks the
producer again. Missing or changed bytes trigger fresh pure analysis.
A tool or provider candidate requires reconciliation before reuse.

The local agent checkpoints its most recent tool boundary in the existing
session journal. A recorded start without a finish stops automatic retries.
This best-effort local observation cannot certify what an external owner
committed. The owner remains responsible for reconciliation.

### 4. Count work and stop optional calls

[Analysis accounting](../../job/analysis_budget.mbt) covers one analysis
step attempt. Judgment, repair and fill use the remaining time and tokens.
Generated child steps split the remaining allowance and their usage rolls
up to the parent. Count parent totals once. Call counts refer to executor
invocations. The local executor sums its model turns. Missing usage yields
a null total. Under a token limit, unknown remaining capacity stops optional
work. A verified patch contract with an explicit decision skips redundant
judgment. Missing inputs and review remain explicit.

With 30 tokens per fixture call, direct completion, judgment and repair
record 30, 60 and 90 tokens. With a 50-token limit the second call returns
at 60, the third never starts and the primary report goes to review.
Token limits govern admission between calls. A provider can exceed the
remaining allowance before reporting usage. This is not a billing cap.

### 5. Replay and verify

The implementation in `61f2ce74` passed 1,875 native tests, including all
12 delegation regressions, and 76 Rabbita JavaScript tests. Type checks,
format checks and whitespace checks passed. Regenerating the public
interfaces produced no changes.

The [regression suite](../../job/delegation_audit_wbtest.mbt) now runs
with the package. Two managers observe a due retry. Recovery finishes an
interrupted reservation. A fresh reader opens the successful report twice
from the launch receipt, ignoring a later manual run. The executor runs
once. Changing the successor scope invalidates the link.

A separate built-CLI replay used two temporary homes and synthetic records.
Read-only lookups preserved the run metadata. A wrong-home row stayed
isolated. A stop selected by `--store-home` changed only that store. The
same launch receipt followed one retry and then a two-hop chain in the
fixture. The report command rejected a stale attempt and modified bytes.
No live provider call, deployment or product acceptance was part of this
replay.

```sh
moon test job gateway/server cmd/main/proposal --target native --frozen --jobs 3
(cd ui/rabbita-job && moon check --target js --frozen && moon test --target js --frozen)
moon check --target native --frozen
moon test --target native --frozen --jobs 3
moon info && moon fmt
git diff --check
```

To reproduce the baseline, copy the original probes linked above into an
isolated checkout of `88d7a600` as `job/delegation_audit_wbtest.mbt`.
Run `moon test job/delegation_audit_wbtest.mbt --target native --frozen --jobs 3`
with dependencies resolved. The five failures describe that revision.
