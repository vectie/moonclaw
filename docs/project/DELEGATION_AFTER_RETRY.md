# MoonClaw after a retry · 12 December 2026

The [five-phase delivery](RUNTIME_DELIVERY_PLAN.md) reached GitHub main at
`88d7a600`. Its 1,861 native and 75 UI tests passed. This follow-up tests a
different question. Can a caller leave after submission, return with the
original reference and make the right decision even when another attempt ran?

**Start with one request that survives retries.** Today the caller can verify
one attempt precisely. The caller can still lose sight of a successful
delivery or see two attempts claiming to be the same retry.

## What the caller should see

A researcher submits an analysis, disconnects and returns tomorrow. The first
attempt hit a temporary provider limit. The second finished. Opening the
original receipt should show something like this proposed view.

> **Report ready for review** · Attempt 2 succeeded
>
> Attempt 1 stopped at the provider limit. No tool changes were recorded.
>
> Open the verified report from attempt 2 · Inspect both attempts

Show the statement about tool changes only when the journal supports it.
Preserve the first attempt's failure and every previously selected revision.
An uncertain external effect should lead to reconciliation with its owner.
A successful execution leaves acceptance with the receiving product.

## Five gaps reproduced at 88d7a600

The [offline probes](../examples/delegation_audit_wbtest.mbt.txt) ran in
an isolated source export with temporary stores, simulated clocks and stub
executors. Five proposed assertions failed and one comparison test passed.
These are reproducible scenarios, not production incident counts.

| Scenario | Observed | Consequence |
| --- | --- | --- |
| Two managers load the same due retry before either consumes it | Each created a distinct durable attempt 2 for the same failed run. Neither was executed in this probe. | A lease per run ID cannot prevent both IDs from being issued. |
| An observer cancels while the execution owner holds the lease | A fresh read showed `Cancelled`. After the owner saved success, the same run read `Succeeded`. | A caller cannot rely on the first terminal response. This exercised job APIs, separate from MoonCode service cancellation. |
| Retry succeeds after the caller saved the original failed receipt | Refreshing the original changed `await_retry` to `inspect_failure`. There was no successor reference. | A caller can resubmit completed work. |
| A prior report record survives deletion of its bytes | With opt-in `skip_if_artifact_exists`, the step succeeded with zero executor calls and an empty report list. | A record alone can suppress needed work. The [proposal compiler](../../job/compiler.mbt) currently disables this shortcut. |
| A plain answer leads to a judgment and a repair | Three stub calls supplied 30 tokens each. The step succeeded with `max_total_tokens=50` and recorded 30 tokens. | The current check applies per call. The step total understates the work. |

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

## Design at the start of the work

1. **Make a retry a single durable decision.** In [job runtime](../../job/runtime.mbt),
   re-read the failed attempt and its due checkpoint under the store lock.
   Bind one successor to the scoped predecessor and retry number before
   launch. After interruption, finish the existing claim. Reuse the pattern
   in [MoonCode atomic claims](../../cmd/daemon/mooncode_runtime_claims.mbt).
   Serialize terminal writes through the same authority check. While a
   writer is active, record cancellation as requested until the owner settles
   or recovery can establish the outcome. Test both completion orders and
   restart between claiming and launching.
2. **Let the caller follow the request.** Extend the [receipt reader](../../job/run_receipt.mbt)
   with an explicit successor link and request summary derived from recorded
   ancestry. Keep attempt status and exact report opening unchanged. Never
   join by latest job, matching text or filename. Give CLI, gateway and
   Rabbita the same answer. Present a batch by what needs attention, with
   successful results available to open and waiting work quiet. An unrelated
   manual run of the same job must never appear as a successor.
3. **Remove unnecessary model work.** Count the primary call, judgment,
   repairs and any child calls separately and show their total once. Preserve
   unknown usage. [Adaptive follow-up](../../job/adaptive_policy.mbt) currently
   gets the original limits again. Make the scope of each limit explicit
   and pass remaining time and tokens to optional work. Skip judgment only
   when the declared contract can establish completion deterministically.
   Keep missing-input and review cases in a paired replay before relaxing
   any default. A budget stop must leave the output and review state visible.
4. **Reuse verified work.** Replace the [artifact shortcut](../../job/analysis.mbt)
   with a check of input revision, output contract, producing step and exact
   retained bytes. Reference the original producer in the new receipt.
   An absent report is a cache miss for pure analysis. For possible effects,
   use [owner reconciliation](../CAPABILITY_INVOCATION.md) before any repeat.
   Keep reuse opt-in until changed inputs and missing files are covered.

## The next demonstration

Run two independent clients against one temporary store. Disconnect the
submitter. Have both clients observe one due retry, interrupt the winner
after the claim, then restart. From the initial receipt alone, open the
successful successor's exact bytes. Repeat with cancellation and an
unconfirmed tool effect.

Pass when there is one successor, no duplicated mutation, no terminal
reversal, no manual ID search, and no inspection model calls. Compare recorded
usage with the sum of fixture calls. Track human interventions separately
from real approval decisions. Keep the current runtime and journal.

To reproduce the baseline, copy the linked fixture into an isolated checkout
of `88d7a600` as `job/delegation_audit_wbtest.mbt`. With dependencies resolved,
run `moon test job/delegation_audit_wbtest.mbt --target native --frozen --jobs 3`.
The fixture is outside the normal suite so the proposed behavior is clearly
distinguished from the shipped contract.
