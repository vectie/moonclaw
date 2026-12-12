# MoonClaw runtime review · 12 December 2026

Design recommendations at `3b6a9019`. This document records the MoonClaw
findings from a broader work-system review. The proposed behaviours are
acceptance criteria for future changes.

## The promise to a caller

A caller should be able to submit one bounded request, disconnect, return
with its reference, and learn what happened without repeating the work.
The response should distinguish a recorded outcome, available evidence,
and anything still unknown. A caller should never need to guess which
workspace owns an output or whether another attempt could repeat an effect.

The shortest useful product demonstration is to interrupt a real job between
output creation and completion, inspect it twice, recover it once if justified,
and reopen the same output from a second client. Count extra model calls,
duplicate effects, manual lookups and incorrect terminal decisions. For a
completed job with intact evidence the target is zero for all four.

## Evidence from use

| Observed sample | Lesson for MoonClaw |
| --- | --- |
| A saved index held 769 distinct jobs with the same ACP launch failure, all on attempt 1, across 7–8 August. | A per-job retry cap cannot suppress fresh submissions. Expose the failed prerequisite and its scope so the dispatcher can pause affected work. The historical sample does not establish a current incident. |
| In a 7 December analysis batch, 36 step payloads said `accepted`, 35 matching jobs had success receipts, and 27 selected receipts matched installed pages. One run had a report and a Running index entry without a terminal receipt. | Show the producing step, run outcome and artifact revision independently. Selection for publication belongs to the caller. Files alone do not establish why the remaining entry was unfinished. |
| A room archive contained 491 events and 313 successful jobs across isolated homes. Only 142 distinct local run IDs appeared. A run-only join gave 383 events multiple candidates. The existing application resolved all 491 using the session, role-specific job, sender and run. | Preserve isolation and let clients carry a scoped reference. The archive already resolves these IDs correctly. |
| Two consumers independently parse CLI output for a receipt, then glob the artifact tree for exactly one report. | Offer one supported machine-readable path for retrieving the recorded outcome and the exact selected output. |

Counts describe local historical samples. Keep customer material, workspace
paths and private journals out of the repository. Use synthetic fixtures for
the checks below.

## Reproduced on the native runtime

Two temporary white-box tests ran against a clean export of `3b6a9019`
with Moon 20261126. Both failed their proposed correctness assertions.
These are independent reproductions, not diagnoses of the historical runs.

| Probe | Expected | Observed |
| --- | --- | --- |
| Save a running single-step analysis, write only `{}` at the step result path, omit the report, and call `GatewayJobApp.load()` as status does. | Observation leaves the run Running. | Both the loaded run and its on-disk metadata became Succeeded. The finish and start timestamps were both 10. |
| Disable periodic scheduling, fail at 2,147,483,600 ms with a 100 ms backoff, and ask for due work 1 ms later. | Zero retries so far. | The deadline wrapped to −2,147,483,596 and one retry was created after 1 ms. |

The first probe exercises the application method used by the CLI. It does
not launch the CLI or access a live store. The second uses a synthetic clock
to cross the signed boundary deterministically.

## 1. Make observation safe and recovery explicit

[Proposal status](../../cmd/main/proposal/main.mbt) calls
[GatewayJobApp.load](../../job/application.mbt), which reaches
[SystemStore.load](../../job/system_storage.mbt) through GatewayJobState
and RuntimeManager. Loading rebuilds indexes, reconciles delegate parents
and attempts to complete pending or running analysis steps from workspace
files. This is a consequential path for a status query.

The analysis recovery branch parses the result JSON, derives a report path,
and checks a specific patch receipt when configured. It can assign the
start time as the recovered finish time. The [workspace writer](../../job/analysis_workspace_outputs.mbt)
tolerates individual file-write failures. A best-effort copy is weak evidence
for a terminal decision.

- Give `proposal status` a read-only path in `job/`. Reuse per-run metadata
  and the current precedence rules. Report an unreadable record or stale
  index explicitly. A lookup must not repair the store or scan unrelated
  artifact contents.
- Keep recovery in the runtime's authorized startup or recovery path. Check
  for an active writer, bind evidence to the correct attempt and step, and
  apply the same declared output requirements used during execution. Do not
  impose report files on tasks that never promised them.
- If the evidence is incomplete, show the recorded state and the missing
  proof. A lost terminal receipt warrants reconciliation before any repeat
  execution. Preserve unknown completion time as unknown.
- Extend [storage tests](../../job/system_storage_wbtest.mbt) with two
  consecutive status reads, a live writer, a missing required artifact, a
  foreign step, a cancelled sibling and a complete interrupted result.
  Compare file contents and modification times before and after observation.
  Recovery twice must yield one terminal outcome without a second invocation.

## 2. Give clients one reference from submission through review

[Run ID generation](../../job/application.mbt) checks the current store.
[Saved-run discovery](../SAVED_RUN_DIRECTORY.md) already separates job/run
pairs and flags ambiguity. [Run review](../RUN_REVIEW.md) rejects conflicting
jobs. Carry those safeguards back to the point of submission.

Extend the existing proposal JSON response compatibly. Bind a non-secret
store or session identity, job ID and run ID. Retain the packet ID where
available and identify the producing step and exact artifact revision when
outputs exist. Let a caller check the expected identity on lookup. Never use
an absolute path as portable identity or scan other homes to guess a match.
Keep legacy local IDs readable in an explicitly selected home.

Make the same reference usable for inline completion, detached launch,
status, and artifact retrieval. Distinguish submission from a terminal
outcome. Return declared checksums separately from verified checksums.
Keep release approval and editorial acceptance outside this response.

**Acceptance test.** Create two stores with identical job and run IDs and
different bytes. Open each from its own submission reference. A swapped
home must fail clearly. A revised artifact must not silently replace the
revision selected in the original receipt. A consumer can retrieve the
correct report without a log parser or filesystem glob.

## 3. Make retry decisions specific and bounded

[One-off submission](../../job/external_oneoff.mbt) already persists an
exact packet, profile and workspace binding and only executes a pending run.
Its [tests](../../job/external_oneoff_wbtest.mbt) cover changed inputs and
uncertain work. Document this option alongside ordinary import. Preserve
intentional repeat experiments and do not deduplicate similar prompts.

The [job retry policy](../../job/runtime.mbt) tracks attempts and delay by
job. The [task stream](../../cmd/daemon/task_stream_failure.mbt) separately
classifies provider errors. Move reusable classification into the owning
runtime or model package. Keep response formatting in the daemon.

| Condition | What the runtime can establish | Action available to the caller |
| --- | --- | --- |
| Missing executable or required grant | Which prerequisite failed before launch | Wait for a changed configuration or authorization |
| Quota exhausted | Safe provider class and a validated reset when supplied | Pause the affected scope and leave unrelated work available |
| Transient rate limit | Whether a bounded retry is allowed and a valid delay | Retry within the remaining budget |
| Completion unknown after an effect | Last durable intent and available receipt | Reconcile with the effect owner before repeating anything |

The dispatcher owns cross-job scheduling. Keep model account policy in
MoonGate. Never group different users or grants by matching error text.
Exercise first-call failure, cancellation, restart, missing reset time,
invalid timestamps and failure to save the terminal event. A live-only
failure must not promise a durable replay. The current [server fallback](../../cmd/server/server.mbt)
can broadcast an event when persistence fails.

### Check the clock used for deadlines

The [proposal CLI](../../cmd/main/proposal/main.mbt) narrows epoch
milliseconds to a signed 32-bit integer. The job runtime adds a delay and
compares the resulting signed deadline directly to the current time.
[Display formatting](../../job/display.mbt) reconstructs an epoch near a
reference time, which cannot reliably date arbitrary old checkpoints.

Store new deadlines as full-width epoch milliseconds with an explicit
format version. Use elapsed time for in-process waits. For old records,
use trusted time anchors where available and flag genuinely ambiguous
deadlines for reconciliation. Avoid interpreting every old value as a
freshly due task. Test both sides of the signed boundary, restart during
a wait, and a legacy checkpoint alongside a new one.

## 4. Make the meaning of completion visible

[Analysis decision extraction](../../job/analysis_contracts.mbt) falls
back to `accepted` when no recognized blocking or review marker is found.
Existing callers may rely on that default. Expose whether the value came
from structured output, configuration, text inference or the fallback.
If an explicit decision is required, missing evidence must remain visible.

In the Rabbita run detail, show the recorded job state, last durable step,
output revision and available action together. For example, a running job
with an output and no terminal receipt should offer inspection. Avoid
suggesting a rerun until its effects are understood. Present a separate
product decision only when supplied by the owning product.

Preserve the existing MoonCode loop, journal, approvals, tool recovery
and `finish` semantics. Reuse their distinction between progress and proof.
Do not insert a reviewer model into every task or route deterministic work
through an agent.

## A better experience for long-running work

Consider a caller returning to a batch of 100 analyses. They want to
continue only the work that still needs attention. A read-only summary
over the caller's explicit references could group tasks into outputs ready
to open, work still in progress, blocked prerequisites and uncertain
outcomes. Show the last verified artifact next to any later failed attempt.
Let the caller select a group and inspect the reasons before resubmission.
Keep input selection and the decision to reuse a prior result with the
calling product.

For MoonCode, use the same interruption scenario with a completed tool
call and a new instruction arriving during compaction. Rebuild from the
existing journal. Check that the next request retains the new instruction,
preserves the complete tool exchange or a retrievable reference, and
does not repeat the mutation. Count all input tokens including recovery
and recall. A smaller context that forces another expensive investigation
can cost more over the whole task.

## Delivery order

1. Split observation from reconciliation and tighten recovery evidence.
2. Correct retry deadline arithmetic with an explicit legacy migration plan.
3. Carry scoped references and exact artifact selection through the existing CLI.
4. Reuse failure classes across jobs and task streams, then expose their
   meaning and decision provenance in the operator UI.

Evaluate each change with offline fixtures first. For the first live pilot,
use one bounded analysis batch and one interrupted job. Record elapsed time
to recover, extra provider calls, ambiguous lookups, false successes and
manual interventions. Broaden adoption only when the recovery path preserves
the original evidence and improves the caller's ability to decide what to do.
