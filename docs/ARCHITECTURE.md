# MoonClaw Architecture

MoonClaw (`vectie/moonclaw`) is the MoonBit-native agent and job execution runtime for MoonSuite. This document maps the real module layout, runtime boundaries, execution flows, durable state, and external interfaces. For capability maturity and release gates, read [PRODUCT_CONTRACT.md](PRODUCT_CONTRACT.md).

## System Boundaries

MoonClaw owns agent reasoning loops, session and job state, tool execution, MoonCode runtime behavior, runtime memory, gateway and daemon APIs, and ACP remote-agent coordination.

Sibling MoonSuite repositories hold separate responsibilities:

- MoonBook stores accepted book truth and Bookkeeper learning.
- MoonFlow orchestrates cross-product dependency graphs and publishes compiled capability catalogs.
- MoonDesk renders desktop surfaces from MoonClaw projections without running its own agent loop.
- MoonTown schedules standing goals and cross-book coordination.
- MoonGate manages provider routing and usage policy.
- MoonLib defines shared product-home paths and common journal envelopes.

Domain-specific workflows stay outside MoonClaw core. Installed product packs supply domain tools through the generic capability seam documented in [CAPABILITY_INVOCATION.md](CAPABILITY_INVOCATION.md).

## Module and Package Structure

The repository is a single MoonBit module (`moon.mod`, preferred target `native`) paired with operator UI assets under `ui/`.

| Area | Key paths | Responsibility |
| --- | --- | --- |
| Root runtime facade | `moonclaw.mbt`, `suite_adapter.mbt` | Shared `Moonclaw` session lifecycle (`new`, `resume_`, `start`, `close`) and MoonSuite adapter glue |
| CLI and service binaries | `cmd/main/`, `cmd/daemon/`, `cmd/gateway/`, `cmd/server/`, `cmd/onboard/`, `cmd/acp/` | Top-level dispatch, long-running daemon and gateway processes, onboarding, and ACP provisioning |
| Inspection and utility CLIs | `cmd/search_artifacts/`, `cmd/compare_artifacts/`, `cmd/compare_runs/`, `cmd/run_report/`, `cmd/artifact_review/`, `cmd/read_feed/` | Offline artifact search, diffing, portable export/import, review notes, journal CSV/HTML reports, and feed readers |
| Core agent loop | `agent/`, `ai/`, `model/`, `prompt/`, `event/` | Conversation turns, model/provider loading, prompt assembly, and typed runtime event streams |
| Tooling | `tool/`, `tools/` | Tool contracts and built-in tools (`read_file`, `write_to_file`, `replace_in_file`, `patch_edit`, `apply_patch`, `execute_command`, `delegate_run`, `web_search`, `web_fetch`, `read_feed`, worktree and job tools) |
| Job and evidence engine | `job/`, `job_journal/`, `evidence/`, `artifact_diff/` | Proposal drafting, workflow compilation, step execution, artifact storage, memory hooks, evidence validation, and journal inspection |
| Gateway and channels | `gateway/`, `channel/`, `channels/` | HTTP/RPC/SSE server, session routing, Feishu and Weixin adapters, mailboxes, coordination tasks, and stage pipelines |
| Pack capability seam | `packtool/`, `plugin/` | Installed-pack manifest verification, catalog matching, health-digest checks, execution receipts, and reconciliation |
| Remote agents | `acp/` | ACP target configuration, session lifecycle, remote run execution, and transcript export |
| Runtime support | `workspace/`, `file/`, `security/`, `oauth/`, `onboarding/`, `sdk/`, `browser/` | Workspace isolation, file helpers, command and approval policies, Codex/Copilot OAuth, onboarding flows, and protocol SDK |
| Internal libraries | `internal/mooncode_tools/`, `internal/context_pruner/`, `internal/httpx/`, `internal/moondesk_sandbox_config/`, `internal/moonfort_config/`, `internal/skills/`, `internal/tui/` | Pure MoonCode tool policy, context projection, HTTP transport, sandbox config, embedded skills, and terminal UI |
| Operator UI | `ui/rabbita-job/` | Rabbita web surface for cowork conversations, job boards, ACP lanes, and artifact review, served at `/ui` |

## Entry Points and Execution Modes

`cmd/main/main.mbt` dispatches subcommands into five runtime modes:

```text
cmd/main/main.mbt
  -> gateway -> cmd/gateway (HTTP/RPC/SSE server, channels, jobs, ACP, /ui)
  -> daemon  -> cmd/daemon  (long-running task and native MoonCode session service)
  -> server  -> cmd/server  (direct HTTP task server)
  -> tui     -> cmd/main/tui (terminal UI over a local Moonclaw instance)
  -> default -> cmd/main/interactive (local CLI chat loop)
```

Standalone binaries under `cmd/` handle offline operations such as journal reporting, run comparison, artifact review, and feed discovery without requiring a running gateway or model provider. See [daemon_vs_gateway.md](daemon_vs_gateway.md) for process selection.

## Control and Data Flow

### Direct Agent and Channel Turns

Requests arrive from local CLI/TUI, `POST /v1/agent`, `POST /v1/rpc`, or channel adapters (`feishu` webhook/websocket and `weixin` webhook).

```text
Ingress (CLI / HTTP / RPC / Channel)
  -> session key resolution (gateway/server/session_route.mbt)
  -> load or resume Moonclaw session + model
  -> agent/Agent turn loop (model call -> tool calls -> event stream)
  -> persist session mapping and final run payload
  -> return reply or emit SSE/channel output
```

### Proposal and Job Workflows

Chat commands (`/plan`, `/plan-job`, `/e2e`, `/confirm`, `/resume`) and CLI imports (`proposal import`) flow through `job/` under the gateway.

```text
Proposal draft or imported packet
  -> job/application.mbt compiles workflow against moonclaw.jobs.json
  -> RuntimeManager triggers run and allocates isolated run workspace
  -> WorkflowEngine executes job.analysis and job.delegate steps
  -> optional ACP routing via execution_mode and execution_target
  -> SystemStore persists step outputs, artifacts, and run events
  -> gateway tick loop sends heartbeats and completion notices
```

Details on proposal lifecycles, adaptive expansion, and notification hooks live in [job_system_architecture.md](job_system_architecture.md).

### Native MoonCode Execution

Executable-book coding runs in `cmd/daemon` on dedicated `/v1/code/*` routes, separate from generic `/v1/task*` jobs.

```text
MoonDesk or CLI submits command to /v1/code/sessions/<id>/commands
  -> append exact-sequence record to book-local journal.jsonl
  -> runtime-turn / runtime-loop claims command under session lease
  -> internal/context_pruner compiles bounded working context
  -> model round + native tool batch (read, write, edit, patch, shell, moon_check, finish)
  -> write tool/test/package/review evidence to journal.jsonl
  -> stream canonical conversation projections back to callers
```

One primary agent drives implementation, checks, repair, and `finish`. Checkpoint recovery reuses committed tool results and reconciles uncommitted operations. See [executable_book_runtime_boundary.md](executable_book_runtime_boundary.md) and [LONG_CONTEXT_COMPACTION.md](LONG_CONTEXT_COMPACTION.md).

### Installed-Pack Capability Invocation

Cross-product execution enters through `@packtool.execute_installed_capability_v1` and loopback gateway routes (`/v1/capability/submit`, `/reconcile`, `/status`).

```text
Capability invocation request
  -> verify active pack.json, MoonFlow catalog row, schema versions, and health digest
  -> check host authority, review receipts, and budget policy
  -> execute pack-owned PackToolExecutor or reconcile existing idempotency key
  -> return canonical moonclaw.capability-invocation-receipt.v1
```

Unknown outcomes after a crash or timeout reconcile through the pack adapter before any retry. See [CAPABILITY_INVOCATION.md](CAPABILITY_INVOCATION.md) and [EXECUTION_SANDBOX.md](EXECUTION_SANDBOX.md).

## Durable State Layout

Runtime state resolves through MoonLib under `<MoonSuiteRoot>/.moonsuite/products/moonclaw/` (or a standalone book root for local MoonCode sessions):

- `moonclaw.json` holds model defaults, provider auth references, channel settings, and ACP target definitions.
- `gateway/sessions/sessions.json` maps direct, channel, coordination, and pipeline session keys to conversation state.
- `gateway/channels.json` stores channel configuration and per-account `auto_start` intent restored asynchronously at gateway startup.
- `jobs/<run-id>/` stores top-level run workspaces, git checkpoints, and artifacts, with child runs nested under `moonclaw-subjobs/<run-id>/`.
- `mooncode/sessions/<session-id>/` holds the authoritative `journal.jsonl` log and replaceable `session.json` checkpoint.
- `<cwd>/moonclaw.jobs.json` provides optional workspace-local job profiles without modifying MoonBit code.

## External Interfaces

- Gateway HTTP/RPC/SSE surface: `/health`, `/v1/events`, `/v1/agent`, `/v1/rpc`, `/v1/runs/*`, `/v1/jobs/*`, `/v1/channels/*`, `/v1/extensions/*`, `/webhook/{channel_id}/*`, `/v1/mailbox*`, `/v1/coordination/*`, `/v1/pipeline/*`, `/v1/capability/*`, and `/ui`. See [system_architecture.md](system_architecture.md) and [http.md](http.md).
- Native MoonCode daemon routes: `/v1/code/capabilities`, `/v1/code/sessions`, `/v1/code/sessions/<id>/commands`, `/stream`, `/runtime-claim`, `/runtime-events`, `/tool-exec`, `/runtime-turn`, `/runtime-loop`, `/package-result`, and `/eval-report`.
- Event schemas and stream resume contracts: documented in [events.md](events.md) and [MOONCODE_STREAM_RESUME.md](MOONCODE_STREAM_RESUME.md).

## Related Architecture Documents

- [PRODUCT_CONTRACT.md](PRODUCT_CONTRACT.md): product scope, capability table, authority rules, and release gates.
- [system_architecture.md](system_architecture.md): detailed gateway call chains, HTTP route table, TUI loop, and channel flows.
- [job_system_architecture.md](job_system_architecture.md): job application services, workflow engine, storage, and notifications.
- [executable_book_runtime_boundary.md](executable_book_runtime_boundary.md): MoonCode agent machine responsibilities, locking, and recovery.
- [CAPABILITY_INVOCATION.md](CAPABILITY_INVOCATION.md): installed-pack capability contract and reconciliation semantics.
- [EXECUTION_SANDBOX.md](EXECUTION_SANDBOX.md): Fort sandbox integration, authorization, and receipts.
- [RESPONSIBILITY_AND_TESTABILITY.md](RESPONSIBILITY_AND_TESTABILITY.md): pack ownership boundaries and verification gates.
- [project/HANDOFF.md](project/HANDOFF.md): operational handoff notes and known pitfalls.
