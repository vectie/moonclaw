# What should survive an interruption in MoonClaw?

12 December 2026 · [Operator guide](../external_proposal_packet.md#reconnect-and-open-an-exact-report) · [Previous delivery](DELEGATION_AFTER_RETRY.md)

**Keep the user's decision and the work already done.** The caller should be
able to leave after approval, cancel before launch, answer a real question
or collect the same report later. An interrupted summary should cost another
summary. A change with an uncertain outcome needs its owner's decision.

## Running design

```mermaid
flowchart TD
  A[Approved definition, workflow and input] --> B[Save private run request]
  S[Declared one-off text sources] -->|fixed by default| B
  B --> C[Publish pending run]
  C --> D{Claim live attempt}
  D -->|cancelled or already owned| X[Skip preparation and execution]
  D -->|lease acquired| E[Prepare workspace and attachments once]
  E --> F[Execute unfinished steps]
  F -->|needs input| G[Question and checkpoint]
  G -->|answer this attempt| D
  F -->|uncertain change| H[Owner reconciliation]
  F -->|eligible failure| I[Schedule linked retry]
  I -->|same request and verified completed steps| C
  F -->|completed| J[Recorded report references]
  C --> K[Original receipt]
  K -->|refresh chain| L[Current action]
  L -->|open report| M[Verify selected revision and return bytes]
  J --> M
  M --> N[Receiving product decides acceptance]
```

## Phase plan and acceptance evidence

| Phase | Implemented change | Acceptance test |
| --- | --- | --- |
| 1. Start once | Persist intake before publishing a pending run. Claim before gateway preparation. Resume a failed handoff with the saved reference. | A queued cancelled run stays cancelled. Input failure publishes no run. Losing the reply after dispatch causes no second launch. |
| 2. Preserve meaning | Bind workflow, definition, input and declared fixed files to each request. Release the home initialization lock before execution. | A changed workflow or page cannot replace the approved revision. A missing bound request stops execution. Two independent one-offs overlap while a duplicate does no work. |
| 3. Retry unfinished work | Verify the retry claim, completed step digests and pinned reports. Carry forward the successful prefix with zero new calls. Retain usage across read retries. | One simulated write survives restart. A failed analysis after a mutation stops for reconciliation. A read retry records two calls, a known subtotal and an unknown total. |
| 4. Reduce interruptions | Share the execution path with checkpoint-bound resume. Separate active work, abandoned runs, blocked questions and recorded reports. | A stale answer fails. Delivery follows the launch receipt and rejects ambiguous, missing or changed outputs. |
| 5. Verify and release | Promote the probes into native tests, exercise the built CLI, run the native and Rabbita suites and inspect generated interfaces before pushing main. | See the replay below. |

### What changed and what remains outside the contract

- [Execution](../../job/executor.mbt) owns preparation. The gateway supplies
  its attachment callback. A stale workspace write can no longer publish an
  old run status. Attachment fetching and model execution stay outside the store lock.
- [Request storage](../../job/run_request.mbt) keeps private input out of
  receipts. [Source capture](../../job/request_sources.mbt) covers declared
  local one-off text files up to 16 MiB total. Live sources are opt-in for
  those files. Other workspace data, credentials and external services can
  still change. Older runs cannot retroactively acquire a missing snapshot.
- [Recovery](../../job/retry_steps.mbt) uses the existing retry schedule
  and step results. A restored step retains its original output and any
  owner receipt. A local tool finish proves only that the call returned.
  If the analysis fails after a possible change, reconcile with the owner
  before repeating it. The [capability contract](../CAPABILITY_INVOCATION.md)
  still governs provider-side reconciliation.
- [Receipts](../../job/run_receipt.mbt) describe recorded state. Only
  [delivery](../../job/receipt_actions.mbt) or an exact report read checks
  the bytes on demand. Neither performs a model call or approves publication.

## Release replay

The [job tests](../../job/continuity_wbtest.mbt) capture a fixed input, issue
one simulated write and finish an evidence report. The summary fails. A new
manager loads the store after the source changes and retries only the summary.
A second client opens both reports from the original receipt. Both contain
the approved text. The executor sees `evidence, summary, summary`. The
[gateway test](../../gateway/server/continuity_wbtest.mbt) covers a separate
cancellation before launch. All fixtures use temporary stores.

```sh
moon test job/continuity_wbtest.mbt gateway/server/continuity_wbtest.mbt \
  job/delegation_audit_wbtest.mbt gateway/server/job_cancellation_wbtest.mbt \
  --target native --frozen --jobs 2
moon test --target native --frozen --jobs 3
(cd ui/rabbita-job && moon test --target js --frozen)
```

### Verification on 12 December 2026

All 1,888 native tests and 77 Rabbita JS tests passed for the
[implementation](https://github.com/vectie/moonclaw/commit/171cd6ed). The built CLI
checked store isolation, cancellation, grouped inspection and delivery
across linked retries. It rejected modified report bytes. The public job
interface adds optional intake arguments and the two receipt operations.
These checks used local fixtures. They did not publish to a provider or
deploy a service.

## Historical baseline at `2cce61ab`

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

The original [job probes](https://github.com/vectie/moonclaw/blob/7e9784168cb40b3093e707122ea80ac2e4a531e9/docs/examples/job_continuity_wbtest.mbt.txt)
and [gateway probe](https://github.com/vectie/moonclaw/blob/7e9784168cb40b3093e707122ea80ac2e4a531e9/docs/examples/gateway_continuity_wbtest.mbt.txt)
are archived in the plan commit. Copy them to the two continuity test paths
in a disposable checkout of `2cce61ab` and run the first command above to
reproduce the 19 baseline tests. The active tests now assert the corrected
behavior.
