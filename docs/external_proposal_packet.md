# External Proposal Packets

MoonClaw can ingest externally generated proposal packets without teaching the external system how MoonClaw stores proposals, workflows, or runs.

The boundary is intentionally thin:

- the external producer writes a packet JSON file
- MoonClaw validates it
- MoonClaw converts it into a normal draft proposal
- the usual confirm and run lifecycle takes over

## CLI

Import a packet as a draft proposal:

```bash
moon run cmd/main -- proposal import keeper/jobs/ingest-001.json --home /path/to/MoonSuiteRoot
```

Gateway-path alias:

```bash
moon run cmd/main -- gateway proposal import keeper/jobs/ingest-001.json --home /path/to/MoonSuiteRoot
```

Import, confirm, and execute immediately:

```bash
moon run cmd/main -- proposal import keeper/jobs/ingest-001.json --home /path/to/MoonSuiteRoot --confirm
```

A confirmed import launches in the background by default. Add `--inline` to
wait for execution. Ordinary imports are independent requests, so repeating
one can repeat work. For a replayable submission use `proposal oneoff` with
a stable `packet_id` (1–96 ASCII letters, digits, hyphens or underscores).
This checks the exact packet, profile and workspace binding. A changed binding
is an error. Only a pending run can start through this path. An interrupted
running attempt needs inspection.

For new one-offs, `metadata.source_mode` defaults to `"fixed"`. MoonClaw
copies the declared `context_pages` and `skill_paths` when preparing the
request. Use workspace-relative paths to UTF-8 files inside `--cwd`, up to
16 MiB combined. A local directory such as `input/` with fixed sources
replaces the corresponding live directory mount. Declare each file you
need there. Choose `"latest"` to use the live mounts for these files.
The rest of the workspace, packet provenance such as `source_path` and
external services are outside the snapshot. Protect the job store as
private data. A run's `request.json` can include source text and user input.

## Reconnect and open an exact report

These examples use the installed CLI, a configured profile and `jq`. Choose
one submission command per request. Save its JSON response outside the
workspace if the job edits the workspace.

```sh
moonclaw proposal import packet.json --home "$ROOT" --confirm --json > launch.json
# For a one-off request with a stable packet ID, use this submission instead
# moonclaw proposal oneoff packet.json --home "$ROOT" > launch.json

jq -s '.' launch.json > requests.json
moonclaw proposal batch requests.json --home "$ROOT" > current.json
jq '.[] | {run_id, status, request_action, attention, latest}' current.json
```

For a larger batch, give `jq -s` each saved response in the desired order.
The batch reader accepts both response objects and bare receipts. A row with
`action=check_reference` failed lookup or identity validation. The other
rows still resolve. Repeat the batch command to refresh status. It never
starts work or searches other homes. If you used `--store-home` with oneoff,
pass the same store home to inspection, resume and cancellation commands.

Add `--grouped` to `proposal batch` for an object keyed by the attention
needed. Only populated groups appear. `inspect` includes interrupted work
and unresolved references. `input` needs a prerequisite or answer. `review`
has a report marked for review or blocked. `recorded` replaces `ready` for a report that can be opened.
`waiting` covers pending work, live execution, scheduled retries and outstanding stops.
`closed` contains cancellations. Use the default array for the example below.

### Collect the result

When `request_action=open_report`, use the saved submission to follow the
recorded retries and verify the bytes in one read. With multiple reports,
add `--step ID` to select one. This operation never starts a model.

```sh
moonclaw proposal deliver launch.json --home "$ROOT" > delivery.json
jq -ej 'select(.verified == true) | .content' delivery.json > report.md
```

Save `delivery.json` to reopen the same selection. It includes the exact
successful `receipt`, its `report` reference, `verified` and `content`.
A previously selected successful receipt stays pinned. For an explicit
attempt and step, use the lower-level command below.

```sh
# Select a completed row and choose one of its listed step IDs
jq -e '.[0] | (.latest // .) | select(.status == "Succeeded" and (.reports | length > 0))' current.json > done.json
step=$(jq -er '.reports[0].step_id' done.json)
moonclaw proposal report done.json --step "$step" --home "$ROOT" > report.json
jq -ej 'select(.verified == true) | .content' report.json > report.md
```

For local discovery, `moonclaw proposal status RUN --home "$ROOT" --receipt-only`
returns a bare receipt. `--json` also includes the full run and steps, which
can contain private input and output. A bare run ID only has meaning in
the selected store. Use batch with the original receipt to validate scope.

### Resume a saved attempt

A live worker returns `in_progress`. Wait and refresh. If the attempt says
`inspect_before_retry`, check the interrupted work with its owner. For
`resume_launch` or `provide_input`, select the current attempt after a fresh
batch read. Use the original home and working directory. Resume executes
work synchronously and can invoke the configured provider.

```sh
jq -e '.[0] | (.latest // .)' current.json > attempt.json
jq '{action, question}' attempt.json
```

- For `resume_launch` after a failed background launch, run
  `moonclaw proposal resume attempt.json --home "$ROOT"`.
- For `provide_input`, read `question.text` and `question.step_id`. Keep
  `question.checkpoint` intact. Save a nonblank answer of up to 16,000
  characters in `answer.txt`, then run
  `moonclaw proposal resume attempt.json --answer-file answer.txt --home "$ROOT"`.
  If the question is missing or stale, inspect a fresh receipt. Resume
  checks the selected attempt under the execution lease and never forwards
  an answer to a successor.

### Reading a receipt

- Confirmed import and oneoff retain their original response fields and add
  `receipt`. Draft import has no run. A launch may still be pending.
- A `moonclaw.proposal-receipt.v1` reference binds an opaque scope, job ID,
  run ID and attempt. New runs persist the scope beside the metadata. Older
  stores derive it from the resolved store root, so moving a legacy store
  invalidates old references. Possession of a receipt grants no authority.
- `status`, `action` and `reports` describe the selected attempt. Follow
  `request_action` to decide what to do now. When a recorded retry exists,
  `successors` lists the attempt summaries and `latest` holds the exact
  receipt for the last one. Select that receipt explicitly to open its report.
  Older unlinked attempts and unrelated manual runs stay separate.
- `inspect_claim` means a retry was reserved and its run record is missing.
  Refresh after scheduler recovery. `check_reference` means identity could
  not be established. Never submit again on either signal alone.
- `cancellation_requested` means the worker still needs to acknowledge
  the stop. Refresh the receipt to see the terminal outcome. A cancellation
  cannot undo a tool change. For `reconcile_effect`, check with the tool
  or provider owner before repeating work.
- `terminal` describes this attempt. A failed attempt may have
  `action=await_retry` with a separate `retry.deadline_ms` in decimal Unix
  milliseconds. `inspect_checkpoint` means the saved timing needs attention.
  `resolve_prerequisite` indicates a configuration, grant or provider issue.
  A reset time is advisory. The dispatcher controls cross-job pauses.
- `reports` holds producer claims for revision-bound analysis outputs.
  `report_state=recorded` means verification is still required. Both
  delivery and exact report reads check the completed run, selected step, retained
  artifact identity, version and SHA-256 before returning verified UTF-8
  content up to 16 MiB. Each fails on a missing or changed revision.
  Older steps without a pinned revision remain visible in full status.
  A reused report carries `producer_run_id`. Opening it rechecks that run,
  its step and the original bytes.
- `usage` summarizes executor calls and tokens by analysis step. A null
  total means some usage is unknown. `known_tokens` gives the subtotal.
  See step metrics in full status for individual calls. A budget stop during optional
  analysis can leave a completed report marked for review.
- `result_decision` records the analysis label. `decision_source` distinguishes
  execution metadata, configuration, inferred text and the compatibility
  default. Set analysis metadata `require_explicit_decision: true` to send
  unmarked output to review. The receiving product decides what to accept.
- Inspect unfinished work and its effects before retrying. Workspace copies,
  progress events and an `accepted` label cannot settle a running attempt.

## Packet Contract

Required fields:

- `profile`
- `context_pages` as a non-empty string array
- `skill_paths` as a non-empty string array
- `output_contract` as a non-blank string, non-empty string array, or non-empty object
- one of:
  - `request_text`
  - `request`
  - `goal`
  - `objective`
  - `title`

Optional fields:

- `packet_id`
- `title`
- `summary`
- `output_contract`
- `context_pages`
- `skill_paths`
- `notes`
- `tags`
- `metadata`

Example:

```json
{
  "packet_id": "keeper-20260413-001",
  "title": "Ingest source into wiki",
  "summary": "Review the new source, update the relevant wiki pages, then summarize the revision.",
  "request_text": "Ingest the new source into the wiki and revise the relevant pages.",
  "profile": "wiki_ingest_controller",
  "output_contract": {
    "artifact": "wiki/report.md"
  },
  "context_pages": [
    "wiki/index.md",
    "wiki/log.md"
  ],
  "skill_paths": [
    "skills/wiki-maintainer/SKILL.md"
  ],
  "notes": [
    "Prefer concise citations."
  ],
  "metadata": {
    "producer": "keeper"
  }
}
```

## Runtime Behavior

On import, MoonClaw:

- requires the packet `profile` to exist in `moonclaw.jobs.json`
- creates a normal draft proposal with a human-readable proposal id
- stamps packet data into `proposal.profile_metadata.external_packet`
- stores packet data into `proposal.profile_metadata.job_intake`
- applies the named MoonClaw job profile
- merges packet context into each proposal step's metadata
- stores the proposal in the same proposal store used by chat-originated `/plan-job`

If `--confirm` is passed, MoonClaw then:

- compiles the imported proposal
- creates a real run
- executes it through the standard workflow engine

During execution, the imported packet becomes visible through the normal proposal path:

- `initial_input` contains the packet-derived intake
- analysis prompts include that `initial_input`
- step metadata includes `context_pages`, `skill_paths`, derived `preferred_skills`, notes, and output contract details

This keeps the contract stable:

- external systems own packet generation
- MoonClaw owns proposal persistence, confirmation, and execution
