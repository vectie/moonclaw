# Runtime handoff

## 2026-12-26 · Opening a conversation in a large desktop workspace

MoonDesk resolves the owning book through the suite listing before opening or
watching a session. Direct books share a physical MoonCode store. Counting
sessions per book used to reopen every session lock and snapshot for every
book, even with journal counts disabled. One desktop request took 45.9 seconds
under concurrent reads with 397 books and six sessions.

Group visible roots by store, load each snapshot under its shared lock and
check the recorded owner and lifecycle there. Keep memory-only sessions in
the active listing. Test with `moon test cmd/daemon/mooncode_suite_listing_wbtest.mbt`
and measure a populated desktop with a conversation open.

## 2026-12-25 · Long-running research sessions

Budget the actual local DeepSeek request, including inherited history.
A 2,807-token question once sent 213,934 tokens after a long idle period.
Keep the full conversation and the original branch cursor on disk. Project
finished research turns into decisions and unresolved judgments for inference.
Retain the current question and its tool pairs. Do not replay obsolete
textual evidence invocations as instructions. Compare the first request
after a restart and subsequent tool calls separately.

## 2026-12-22 · Closing local evidence gathering

For the local DeepSeek research transport, keep both the original system
message and the evidence declarations when the last batch made no progress
or exhausted the snapshot. Send `tool_choice: "none"` and reject a provider
call before the agent can execute it. The same rule applies after resuming
from a completed read. Removing the declarations invalidates the cached
prefix of a long conversation. The server selects the checkpoint without
an opaque ticket from the client. Other transports retain their normal
tool controls.

## 2026-12-21 · Read-only research tools

An assistant message with tool calls is intermediate. Match each result to
its call ID and name, then wait for terminal text before sealing a turn.
Only requests with a nonempty evidence map offer list_evidence and
read_evidence. The latter looks up an exact key in the frozen request.
Keep the original request on retry. An interrupted turn may replay read-only
lookups, while a sealed request reuses its receipt. Never give this retry path
tools that can modify state.

## 2026-12-20 · Long research streams

MoonGate owns first-byte and idle timeouts for research sessions. An elapsed
180 s request cap cancelled active reasoning streams, even with HTTP 200.
Correlate the request round key with the gateway's outcome and token usage.
Require a completed session receipt before counting a success. HTTP diagnostics
carry the status and retry class without copying the provider body to Town.

## 2026-12-16 · Private research conversations

Build `moon build cmd/research_session` and install the native executable alongside the MoonTown resident service as `bin/session`. Call it with an owner-specific home and one immutable request file. Configure the owner's MoonGate route first. The existing one-off binary remains available for independent jobs.

A session turn can finish in the native conversation before the caller receives its receipt. Retry the identical request file and read `turns/<sha256-of-file>.json`. Standard output can contain provider logs. Use the previous receipt key to resume or fork. Forking inherits only the recorded prefix. Exclude inherited exchanges, partial requests and streaming deltas from length statistics. Never reuse an owner's home for a different resident.

## 2026-12-15 · Personal notification delivery

Build `cmd/private_notify` only for a user who has explicitly configured a personal recipient. Match the app ID and require an enabled account. Never infer an address from a group or previous sender. If an outbound claim exists without a provider receipt, reconcile it before retrying. The MoonChat channel works independently.

## 2026-12-15 · Oneoff round evidence

MoonTown may provide a private absolute MOONCLAW_TRACE_DIR per research attempt. Only loopback MoonGate requests without an existing progress key create a UUID receipt. Hash the final serialized request including the stream override. Reconstructing the earlier message list changes the digest. Never record keys, prompt text or endpoints in the receipt.

## Token splitting regression · 2026-12-13

The [scalar reference](../../internal/tiktoken/README.md) compares three
splitters independently of the production regex engine. For o200k, try
both choices of the optional prefix before taking the uppercase-only
alternative. Otherwise a combining mark followed by an uppercase letter
can merge into a single piece. Snapshot updates alone cannot check this.

## Resuming approved requests · 2026-12-12

Keep the original submission response. Use `proposal deliver` to follow
its retries and verify a report, adding `--step ID` for multiple outputs.
Batch readers should use `recorded` in place of `ready`. A live worker
needs no intervention. For a failed launch or a waiting question, use
[resume on the current attempt](../external_proposal_packet.md#resume-a-saved-attempt).
New one-offs pin their declared text sources by default. See the
[phase plan and verification](REQUEST_CONTINUITY.md) for scope and limits.

## Reconnecting to delegated work · 2026-12-12

Use the [proposal receipt commands](../external_proposal_packet.md#reconnect-and-open-an-exact-report)
for read-only inspection. Save the submission response, refresh it with
`proposal batch` in the same store, then use `proposal report` to verify a
selected completed report. Existing import and status JSON fields remain.

Refresh the original receipt even if its first attempt failed. Read
`request_action` and select `latest` when present. Use `proposal batch
--grouped` to find cases that need intervention. Wait for a requested stop
to settle and reconcile uncertain tool changes before reissuing work.
See [delegation after retry](DELEGATION_AFTER_RETRY.md) for the replay and
accounting limits.

During upgrades, leave old retry checkpoints with ambiguous timestamps on
hold. Reconcile the original effects and authorize a fresh manual run only
when safe. It clears the previous retry state. New deadlines survive signed
clock rollover. A missing terminal step still needs investigation, even
when the workspace contains a report. See the [phase record](RUNTIME_DELIVERY_PLAN.md)
for recovery, compatibility and verification details.

## MoonGate waiting feedback — 2026-12-12

The transport attempt owns the random round key, not the session or message.
Regenerate it on retries and Responses → Chat fallback. Poll only the existing
loopback MoonGate endpoint after 1.5 s. A progress error must not retry the
model. Project changes via the existing command ID. Queued turns omit work:
advance to running on a progress event, clear transient state on completion,
and never infer a missing request from some other turn's latest success.
The opt-in daemon test expects MoonGate's isolated UI fixture with Lunar connected.

## General research failure classes — 2026-11-29

MoonFish's Tencent weekly task e34c12b5-25f7-40ae-89c7-5713aa7c0e18 failed
with a durable HttpRetryError429/AccountQuotaExceeded, not a generic agent
algorithm error. Task-stream Failed projections now expose safe failure_code,
retryable and explicit resume_after/retry_after_ms metadata. Quota exhaustion
is non-transient. Its provider-specified reset timestamp can inform the durable
scheduler. Never return raw provider bodies, request IDs or credentials to
product task state, and never turn missing quota into an immediate retry loop.
The existing generic fallback remains for unknown failure shapes.

Source changes are in cmd/daemon/task_stream_failure.mbt and
task_stream_resume.mbt. Check/info/fmt completed. No automated tests or model
tasks were run for this change. Deployment is coordinated by MoonFish.

## ACP live text / session reuse — 2026-11-25

Cluster runtime is now **0.1.7-acp.5**, not the historical acp.4 below. MoonGate
resumes the same waiting ACP/MCP tool chain using actual caller tool results.
MoonClaw still owns Book scope, execution and approvals. Its ACP/text-chat
model branch now forwards live text into the canonical assistant_delta journal
lane, coalesced over 75 ms. The final planner progress event skips duplicate
full text after live delivery. No second projection or UI state machine added.

Clean daemon tests 500/500, focused streaming-before-completion test and existing
planner duplicate-text regression pass. Release minOS 15.0 and strict installed
signatures verified. MoonGate's handoff has rollback paths and detailed timing.
User declined native remote-desktop access. Installed resources/backend were
tested UI-to-UI over SSH, not by controlling the remote WKWebView.

Actual Argon session mooncode-1ac4196059a8aff7 wrote/ran latency_hello.py with
exit 0/Hello, World!, one ACP process across write/run/final reply. A separate
long reply first appeared in UI at 9,866 ms while Running and incomplete, then
finished at 19,889 ms backend time without reload. No promise that all models
or longer tasks complete in 20 seconds. Google authentication and sandbox
permissions were unchanged. Unrelated Book/MoonFish/OpenAI changes excluded.

## ACP coding deployed on cluster Mac — 2026-11-24

The user approved MoonFort LocalOs / AllowDegraded for ACP Coding Demo only,
then requested practical defaults. Installed MoonDesk now bundles and runs
**0.1.7-acp.4**, built from a clean export excluding unrelated Book-runtime and
OpenAI changes. MoonGate's HANDOFF contains private deployment/rollback paths.

Actual MoonDesk UI session mooncode-533681c58dd271fe (Argon) saved
acp_smoke.mbtx and verified 42 / exit 0 for ordinary and native runs.
Final command 9d8e519d9a835ce6 used plain moon_cmd run --target native, with
no environment overrides. Its UI receipt shows Degraded / cleanup verified.
No Enforced or VM-grade claim. Degraded artifact promotion remains disabled.

acp_tools retains real tool schemas/history while omitting unsupported
generation controls/cache hints. The bridge's MCP relay captures OpenAI tool
calls, never executes or fabricates results. Normal caller validation/approvals
remain. There is fresh ACP process startup per tool round. Do not promise low
latency. Model JSON defaults acp_tools=false.

Operator config loading accepts an optional workspace root. MoonCode always
passes its canonical Book root. It must match the executor-owned workspace
registry before grant publication. A global workspace_id must not redirect
another Book's commands into the demo. Existing fixture overrides stay test-only.

The public receipt projection needs flat approved network/limits fields,
string/null retention_id (not a bare Option array), and no file-content hash for
the executor's directory sentinel. Full execution evidence remains private and
validation remains intact. Before these corrections, successful commands showed
an invalid-receipt warning in MoonDesk.

Clean validation: 499 daemon tests, 44 strict model/adapter tests, 3 strict
operator-config tests. Info/fmt and whitespace checks completed. Existing
daemon warning debt prevents --deny-warn for the broad daemon package.
@mock.run requires executables physically below the source root in a single
build-directory component. External --target-dir and symlinks fail its path
guard. Current clean build: /tmp/moonclaw-acp-compat.p0QWSY/_build.
Source changes for this deployment are uncommitted. Earlier text-only changes
were already pushed. Preserve the user's unrelated MoonFish/Book-runtime work.

## Explicit MoonGate ACP text-chat transport — 2026-11-24

`MoonGateModel.text_only()` reads the explicit `moongate.text_only` catalog
flag and carries it into `Model.text_only` (default false, JSON round-trips).
Only this mode sends minimal text Chat Completions without tools, generation
controls or cache hints, and uses a text-chat system prompt instead of the
coding planner prompt. Tool histories fail instead of losing tool results.
The existing assistant-content -> finish completion path is reused. This does
not implement coding tools or token-budget enforcement, and no API request is
retried with fields stripped. Normal providers keep their previous behavior.

Cluster Mac macOS 15.7.3 qualification used a clean HEAD export plus only these
changes, minOS 15.0, in MoonDesk's disposable app-data runtime (not the installed
bundle). Two Neon turns in the same MoonDesk UI conversation succeeded through
MoonGate and official Google Antigravity ACP 1.5.16. Google AI Pro remaining
quota decreased during the first turn + provider-check batch, credits OFF,
API-key/ADC env unset. MoonGate's handoff has the request IDs and percentages.
Quota in an already-open CLI was stale. A fresh official CLI showed the debit.
Do not claim native remote-window automation, all-model qualification, or zero
token usage from missing ACP usage metadata.

Daemon/model/MoonGate adapter tests: 541 pass serially. An existing pending
approval timing test failed under concurrent build/test load but passed alone
and in the serial rerun. Model JSON snapshots add `text_only: false` by default.
Generated interfaces add the explicit capability. Unrelated dirty runtime and
MCP changes were excluded from the tested clean build. Existing repository
warnings still prevent broad deny-warn checks.
The two unused MoonGate adapter test imports were removed. Adapter and Model
checks now pass deny-warn, and all 13 adapter tests pass strictly. Only existing
daemon/test warnings remain in the broader focused deny-warn invocation.

## MoonBook MCP research — 2026-11-11

Changes in `internal/book_runtime` were implemented for the live MoonFish
NAS-only research workflow, not a synthetic task. No automated tests were run.
native builds, interface generation/formatting and deployment readiness are
separate from MoonFish native desktop business acceptance.

- A request for two saved query rows with full metadata returned about15MB
  because the upstream metadata included the entire snapshot's input rows.
  The owning MoonFish query projection now keeps raw rows behind its explicit
  source-record flag. Do not treat a row limit as a complete response-size bound.
- Agent `mcp_list_tools` without a server now returns an integration index.
  Select one server to fetch actual schemas. This avoids injecting every enabled
  integration's full schema catalog into each research context. The lower-level
  `call_mcp` result contract used by MoonCode remains unchanged.
- Per-server MCP initialization/call now shares a 60 second deadline, returning an
  explicit failure instead of indefinitely occupying a research task. This is
  not a successful tool result and must not be converted into fabricated data.
- Preserve source tokens internally and redact them from returned failures.
  The integration index exposes names/IDs only, never tokens.

Installed deployment receipt in the MoonFish workspace:
`outputs/real-sources/moonclaw-mcp-bounded-20261111.json`.
The first readiness observation after restart was too early. Deployment now uses
a short bounded retry. Existing conversations and failures remain intact.
# 2026-11-29: failed task durability before first provider response

First-request HTTP failures used to disappear after daemon restart: Agent::start
only saved after a successful AssistantMessage, and Server::start_moonclaw put
Failed directly in its in-memory broadcast without recording history. The daemon
conversation loader was correct. Missing files or terminal events were the cause.

Agent::start now checkpoints accepted input before its first provider call.
Agent::persist_failure appends Failed/Cancelled to the same history and saves
inside protect_from_cancel. Server broadcasts the returned event directly after
saving: Agent.start's dispatcher has already stopped at that point, so enqueueing
there would not reliably deliver the terminal event. If disk persistence itself
fails, log that distinct error and retain the live terminal fallback. Historical
tasks never saved cannot be reconstructed from the conversation directory.

The November29 actual Tencent weekly run confirms live quota exhaustion, not a
report algorithm fault: safe event provider_quota_exhausted, retryable=false,
HTTP429, resume_after=2026-11-30T00:00:00+08:00. Model-route readiness only checks
configuration; it cannot establish an available account balance.

## Build tools · 2026-12-13

Use [the MoonBit build tools](../../scripts/README.md). Standalone and
workspace builds can place binaries in different directories. The release
builder now reads the compiler's artifact record and checks a clean stage.
The source package keeps the checkout's generated version and omits its
pre-build rule so consumers do not pick up an unrelated commit.
The inline tests in internal/git still import internal/mock. Keep that
package in the library stage even when separate test files are excluded.

## Native offline artifact review (2026-12-13)

Run `moon run cmd/artifact_review -- --help` and see
[the replay suite](../../testdata/artifact-review/README.md). Packet contents may
be binary. Keep no-follow reads pinned through `read_resource_bytes`. Compare
reviewer names with full Unicode case folding. Preserve number spellings during
validation and serialize optional digests explicitly as strings or null. A direct
optional conversion wraps present values in an array and breaks coverage reports.

## Offline journal verification (2026-12-13)

The shared journal parser treats null or missing step IDs as run-level. The
original JSON keeps explicit null. CSV follows the same rule. The [offline
suite](../../testdata/offline-cli/README.md) covers null, empty and invalid
step IDs, real CSV reconstruction and cross-command reopen.

## Unicode terminal width and protocol fixtures (2026-12-13)

The width adapter uses moonbit-community/unicodewidth 0.2.1. Unicode 16
normalization vectors and their expected widths stay in a compressed fixture.
Each normalization row contains the original, NFC, NFD, NFKC and NFKD forms
paired with narrow and CJK widths. Keep the version and fixtures aligned.

The offline sandbox tests compile the embedded source of
`internal/execution_sandbox_fixture/bridge.mbtx` once per test process
with MoonBit. Each deployment receives its own private executable and approval
directory. The simulated responses are protocol fixtures. Real local fixture
commands report degraded enforcement. Never configure this helper as a service.

## Robot bridge executables · 2026-12-13

Build the three native [robot tools](../custom_robot_bridge_start.md#build-the-native-bridge)
and point target configuration at their absolute executable paths. The main
bridge starts in stub mode. A custom backend defaults to dry-run. Invalid
dry-run settings, missing publish or result helpers, and attempts to lower
the required motion class cannot enable dispatch. A failed hook stops the
sequence. The synthetic example hook validates the JSON contract only.
It provides no board, DDS or physical-motion evidence.

## SDK package generation · 2026-12-13

Node and Python both consume the native SDK. The Maria entry point passes
`--maria` to select the original two event types and their method prefix.
Regenerate the Python bootstrap and Pydantic definitions in `sdk/python`
with `moon run build.mbtx`. Its generated example prints JSON events.
Use `npm test` in `sdk/nodejs` and `moon run smoke.mbtx -- python INTERPRETER`
in `sdk` to run the compiled examples with a synthetic agent. A wheel can
contain platform-specific executables even with a generic Python tag.
Check its bin directory and executable permissions on each target.

## Operator browser runtime · 2026-12-13

The [Rabbita UI](../../ui/rabbita-job/README.md) owns the shared browser
runtime and the two small daemon and server consoles. Rebuild from the UI
directory with `npm run build` and verify with `npm run browser:check`.
The plugin needs `mainPkgDir: "main"` now that this project includes
foreign libraries. Limit its resolver to the application entry. The
installed version otherwise starts a MoonBit build per JavaScript import.

The stream tests inject an isolated clock and EventSource into the same
MoonBit functions used by the app. The optional preimage comparison still
accepts `STREAM_DRAIN_BASELINE_SOURCE`. Native authenticated fixtures retain
their separate opt-in gates. The ordinary tests use simulated browser and
transport objects and have no authority to perform external work.

## Client bindings · 2026-12-13

Run `npm --prefix ui/rabbita-job run clients` after editing a React or
Electron client package. The single project has two independent linkers,
`build-browser.mbtx` for the gateway and standalone consoles and
`build-clients.mbtx` for the other clients. Each supports `--check`.
Preserve variadic calls when adding editor commands. The editor calls
`executeCommand` with no trailing arguments as well as with data.
Keep the registration and disposal test in `client_core_components_commands`.

The native renderer consumes the core Tailwind stylesheet through the
workspace package. Its own package does not declare Tailwind directly.
The development server resolves Express from the core package for the same
reason. The checked-in type declarations preserve the existing author-facing
contracts. Client implementation checks run through MoonBit and the linker.

## MoonFind search transport · 2026-12-15

Build `moon build --target native cmd/deepseek_search`. This is a one-shot structured Search API transport for Chinese discovery. It requires both `--paid-search QUERY` and an operator-supplied DEEPSEEK_API_KEY. Only set the key in the runtime environment. No model selection, cookie reuse, chat or retry. Unlike server-side search included in a model conversation, this endpoint can charge per successful query. See [DeepSeek Search](https://api-docs.deepseek.com/zh-cn/guides/search/).

## 2026-12-22 · Recovering a research turn

A retry may follow a saved user message, a partial tool batch, or completed tool results without a final answer. Keep only the last completely paired batch, including earlier batches. Derive read keys from those results, scoped to the current request. One completed batch without new evidence closes the tool phase. Do not rewrite the prompt, issue the user message twice, or count an interrupted batch as evidence.

MoonTown opts into prefix reuse only for local MoonGate DeepSeek research turns. The lease belongs to one in-memory transport. Keep the full history in every request. Eviction or restart must only cost prefill time. Changing tool schemas during a productive turn invalidates the prefix. Verify reuse in the serving counters, never by logging a lease.
