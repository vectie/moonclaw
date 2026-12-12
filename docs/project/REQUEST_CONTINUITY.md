# What should survive an interruption in MoonClaw?

Design review of `2cce61ab` · 12 December 2026 · Proposed changes

**Start with who may begin work.** A caller should be able to cancel before
launch, recover after a failed handoff and retry a failed summary without
publishing the source twice. The [last delivery](DELEGATION_AFTER_RETRY.md)
made attempts traceable. The next step is to carry the approved input,
completed effects and remaining work across those attempts.

## Evidence from the current runtime

Six offline probes ran twice with temporary homes. The first combined
run after fixture setup also passed all 12 existing delegation tests and the
gateway force-stop test. The probes assert observed behavior, including
undesirable outcomes. No live provider or real publication was involved.
They establish possible orderings, not production incident rates.

| Boundary | Observation | Why it matters |
| --- | --- | --- |
| Queued gateway start | A second manager committed `Cancelled`. A fresh read confirmed it. The queued gateway then completed an empty workflow as `Succeeded`. | A caller can receive a terminal stop and see it reverse. No tool was invoked in this test. |
| Workspace preparation | The lease check rejected a stale pending value after cancellation. Preparing the workspace with that value rewrote the record to `Pending`. The same lease check then succeeded. | A write before the lease invalidates the check. |
| Detached submission | Blocking the initial input write returned an error. The spawn callback never ran. After reload, the proposal was still a draft and a manager could claim its pending run. | An error response leaves the caller unsure whether resubmission could duplicate work. The probe stopped at the claim. |
| Step retry | A stub recorded a write start and finish, then returned a temporary error. With two attempts enabled the counter reached two. The final step recorded one retry, one executor call and six tokens. | A completed tool can repeat. The first call had unknown usage. Six tokens were known for the second call only. |
| Definition retry | Step one succeeded, step two failed. Recovery entered step one again without the supplied initial input. This happened with the workflow unchanged. Replacing revision A with B under the same ID also caused recovery to run B. | A link between attempts proves lineage. It cannot establish equivalent work. |
| One-off submission | After preparation, changing a referenced page left the packet unchanged. The executor read the new bytes under the same run ID. A second handle could not acquire the home initialization lock during execution. Deleting the retained report left batch attention at `ready`, while exact retrieval correctly refused it. | Specify which sources are fixed, shorten the lock and distinguish a recorded report from one verified on read. |

The [proposal compiler](../../job/compiler.mbt#L188) normally gives analysis
and delegation steps two attempts unless overridden. Its generated job
definition has no job-level retry policy. The definition probe enabled one
explicitly. The two replay mechanisms have different reach.

## Where the current paths diverge

```mermaid
flowchart TD
  A[Approved proposal] --> B[Create pending run]
  B --> C[Save detached input]
  C -->|Error| D[Caller sees failure]
  C -->|Success| E[Launch and save confirmation]
  B -->|Startup scans pending runs| G[Gateway launch]
  G --> H[Prepare workspace and attachments]
  H --> I[Claim execution lease]
  E --> I
  I --> J[Prepare workspace in lifecycle]
  J --> K[Run workflow]
  K -->|Temporary step error| L[Repeat step]
  L --> K
  K -->|Job retry enabled and due| M[Reserve successor]
  M --> G
  K -->|Waiting for input| N[Resume with prior successful steps]
  N --> K
  K --> O[Receipt and report references]
  O --> P[Verify specific bytes and return to product]
```

[Gateway startup](../../gateway/server/job_runtime.mbt#L557) selects pending
records. Even without attachments, [ingestion](../../gateway/server/attachment_ingestion.mbt#L597)
calls [workspace preparation](../../job/run_workspace.mbt#L473), which
saves a whole run. The [execution lifecycle](../../job/executor.mbt#L154)
then acquires the lease and prepares the workspace again. On the detached
path, [launch](../../job/external_proposal_packet.mbt#L936) creates the run
before saving input, and [confirmation](../../job/application.mbt#L437)
is recorded after launch returns.

## Phases and acceptance gates

| Phase | Change | Gate |
| --- | --- | --- |
| 1 | Claim before preparation and persist intake before dispatch | Stale cancellation survives. Failed handoff leaves no executable incomplete input. |
| 2 | Bind workflow, input and declared sources | Restart uses the original revision. Independent requests can work concurrently. |
| 3 | Recover completed steps and reconcile effects | One simulated write across retries. Failed calls remain visible in usage. |
| 4 | Return actionable receipts | Live progress, blocked questions, pinned reads and verified delivery are distinguishable. |
| 5 | Replay and release | Invert the probes, exercise the CLI, run native and UI suites, inspect interfaces and verify main. |

## Recommended sequence

### 1. Give one owner the right to start

Move attachment preparation into the claimed lifecycle. Prepare the workspace
once. Re-read the attempt under the store lock and update only its workspace
field. Keep file and network work outside that lock. A queued launch after
a committed stop must perform zero workspace writes, attachment fetches,
handler calls and notifications. Retain the existing live-worker stop test.

Publish a runnable record only after the approved revision and required
intake are durable. On a failed spawn, return the saved reference and a
specific next action. Recovery should resume that same request. Test failures
before input persistence, after persistence and after spawn but before reply.

### 2. Retry the unfinished operation

Reuse the [waiting workflow](../../job/workflow_engine.mbt#L358) pattern
for finding prior successful steps, then validate their dependencies.
Reuse still-valid pure outputs. For a consequential operation, carry its
owner receipt and stable operation identity across attempts. Resume from
the verified result, reconcile an uncertain result with its owner, or stop
if no reconciliation is available. A local tool finish only shows that the
call returned. Keep read-only retries inexpensive.

Use the existing [capability reconciliation contract](../CAPABILITY_INVOCATION.md)
where available. For ordinary local tools, start with the mutating tools
that lack a safe replay path. Preserve each attempt's usage before replacing
a step record. Show known usage and unknown calls separately. The fixture
should produce one write, two recorded executor calls if the summary is
retried, and no fabricated total.

### 3. Preserve the request's meaning

Bind the initial input, compiled workflow revision and declared source
revisions to the request. A caller can choose a fixed source or explicitly
request the latest version. Capture only the sources needed by the task.
Existing [one-off bindings](../../job/external_oneoff.mbt) protect packet,
profile and workspace identity. Extend them with source references where
fixed input matters. Keep product data out of public receipts.

Once launch is safe, release the home initialization lock before executor
work. Keep same-request deduplication. Test two unrelated packet IDs with a
barrier inside their stub executors and a duplicate of the first ID. Both
independent tasks should reach the barrier and the duplicate must do no work.

### 4. Ask the operator only for a decision

Keep [batch reads](../../job/run_receipt.mbt) cheap. Label reported output
as recorded until the caller verifies it. Offer one operation that follows
the original receipt, selects an unambiguous report, verifies it and returns
the exact pinned reference with the bytes. Preserve explicit selection for
multiple outputs and never redirect a previously pinned report.

A live worker and abandoned work currently both yield
`inspect_before_retry`. A waiting receipt says `provide_input` without a
question or answer checkpoint. Show progress quietly when ownership is known.
For blocked work, offer the specific question and validate the answer against
the current checkpoint, as [Cowork resume](../../gateway/server/cowork.mbt#L1131)
already does. Keep product review and approval with the receiving product.

## Release demonstration

Submit one fixed-source job, record one simulated write, disconnect and
fail the summary. Restart with a different source revision present. Open
the original receipt from a second client. Verify the approved source,
one write, one recovered summary, no manual ID search and zero model calls
for inspection. Repeat with a cancellation before launch. Nothing should
start. Count genuine approvals separately from avoidable operator work.

## Replay the baseline

In a disposable export of `2cce61ab` with dependencies resolved, copy the
[job probes](../examples/job_continuity_wbtest.mbt.txt) into
`job/continuity_wbtest.mbt` and the
[gateway probe](../examples/gateway_continuity_wbtest.mbt.txt) into
`gateway/server/continuity_wbtest.mbt`. Run the following from its root.

```sh
moon test job/continuity_wbtest.mbt gateway/server/continuity_wbtest.mbt \
  job/delegation_audit_wbtest.mbt gateway/server/job_cancellation_wbtest.mbt \
  --target native --frozen --jobs 2
```

The expected baseline is 19 passing tests. Replace the observations of
undesirable outcomes with the intended assertions before adding them to CI.
