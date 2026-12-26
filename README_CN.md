<img align="right" src="assets/moonclaw.svg" width="88" height="88" alt="MoonClaw" />

# MoonClaw

[English](README.md)

> **平台服务 · 本地高阶 Alpha 阶段**。完整边界、权限模型、能力状态及发布门槛见 [产品契约](docs/PRODUCT_CONTRACT.md)。

MoonClaw 是基于 [moonbitlang/maria](https://github.com/moonbitlang/maria) 构建的 MoonBit 原生 Agent 与作业运行时，承担 MoonSuite 中唯一的 Agent 执行层角色。它面向需要长期运行、可追溯、可恢复的工程任务，超越了薄层对话包装器的定位。

在可执行 MoonBook 场景中，MoonClaw 掌管 Agent、任务、会话的执行生命周期，具体分工见 [Executable Book Runtime Boundary](docs/executable_book_runtime_boundary.md)。更多导航内容可先查阅 [docs/README.md](docs/README.md)。

## 定位与职责边界

MoonClaw 接收已批准的请求，将其转为持久化会话或作业，驱动模型与工具循环，并落盘事件日志、产物、控制决策及运行期记忆。

| 归属方 | 职责范围 |
| --- | --- |
| **MoonClaw** | 模型推理循环、Agent 会话、作业编排、工具调用、MoonCode 运行时行为、运行期记忆、ACP 远程 Agent 控制 |
| **MoonFlow** | 跨步骤的持久化依赖编排，并产出带版本的能力目录 |
| **MoonBook** | 已验收的书本真相，以及 Bookkeeper 的经验学习 |
| **MoonGate** | 模型供应商策略与用量治理 |
| **领域扩展包** | 领域排序、媒体制作、机器人控制、财务规则等业务策略，通过适配器接入 |

核心边界约束如下：

- 所有高影响操作都必须携带所需权限并产出回执。遇到未知状态时先对账，再决定是否重试。
- 工作区产物严格收敛在指定的产品根目录或 MoonBook 根目录之内。
- 单次运行成功只记录执行证据，人工验收与最终拍板留在运行时之外。
- MoonClaw 不承载领域专属接口。例如 MoonRobo 的动作经由 MoonRobo 自有适配器执行，MoonClaw 保持通用。
- 跨产品调用统一走 [已安装扩展包能力接口](docs/CAPABILITY_INVOCATION.md)（`moonflow.adapter.v2`）。MoonClaw 校验活跃扩展包、版本化 Schema、权限策略及有效健康证据，再交由扩展包适配器执行并对账。

## 核心能力

### 作业与运行环境

```text
聊天 / CLI / Feishu / Weixin / Web UI
  -> 起草提案
  -> 编译为工作流
  -> 启动持久化作业
  -> 落盘产物、记忆与工作区状态
  -> 在统一操作界面查看本地及远程活动
```

- **本地交互模式**：支持 `interactive` 命令行对话与 `tui` 终端界面。
- **常驻网关**：长期运行的 HTTP/RPC `gateway`，集成通道管理、ACP 控制与 `/v1/capability/*` 环回能力接口。
- **多通道接入**：内置 Feishu 与 Weixin 公众号回调通道，可同机共存运行。
- **独立作业工作区**：顶层作业位于 `.moonsuite/products/moonclaw/jobs/<run-id>`，子作业位于父工作区的 `moonclaw-subjobs/<run-id>`，内置独立 Git 历史检查点。
- **人类可读标识**：提案 ID 与运行 ID 均带有时间前缀（如 `run-YYYYMMDD-HHMMSS-...`），时间戳按本地时区展示。
- **暂停与恢复**：作业进入 `WaitingForInput` 状态后，操作员可在原线程用 `/resume` 补充缺失信息或附带文件，原地继续阻塞步骤。
- **外部提案导入**：通过 `moonclaw proposal import <packet.json> [--confirm]` 校验外部提案包并接入标准提案生命周期。
- **结构化记忆与产物**：支持记忆采集、检索与工作区物化，支持产物存档及基于产物的问答。

### MoonCode 原生运行时

MoonClaw 为 MoonDesk 的 MoonCode 场景开放原生守护端点（`/v1/code/capabilities`、`/v1/code/sessions/<id>/commands`、`/stream`、`/runtime-turn`、`/runtime-loop`、`/eval-report`、`/package-result` 等）：

- 围绕单一主 Agent 与 `finish` 收敛执行路径，以选定 MoonBook 根目录下的 `.moonsuite/products/moonclaw/mooncode/sessions/<session-id>/` 保存 `journal.jsonl` 权威日志及 `session.json` 检查点。
- 原生工具覆盖 `read`、`write`、`edit`、`apply_patch`、`revert_patch`、`shell`、`moon_check`、`finish`，支持按 hunk 局部应用补丁与变更后校验。
- 明确区分 `prompt`、`steer`、`cancel`、`accept`、`reject`、`commit`、`run_tests`、`run_eval` 指令，落盘对应审阅与评测证据。

### ACP 远程 Agent 与 Rabbita 操作界面

- **ACP 控制面**：管理远程 Agent 目标与会话生命周期，支持按步骤配置 `execution_mode: "acp"` 与 `execution_target`。
- **Rabbita Operator UI**：在 `/ui` 开放 `Jobs`、`ACP`、`Overview` 及 `Cowork` 视图，涵盖本地作业展开、远程 Agent 泳道、混合谱系追踪、全屏画布编辑与案例导出。

### 离线产物、日志与订阅工具

- **产物检索与导出**：支持 [离线产物检索](docs/SEARCH_ARTIFACTS.md)、[便携审阅包导出](docs/EXPORT_ARTIFACTS.md) 与 [便携审阅包导入](docs/IMPORT_ARTIFACTS.md)，离开原始机器仍可核对校验和与原文。
- **运行复盘与批注**：支持 [运行复盘视图](docs/RUN_REVIEW.md)、[版本绑定审阅批注](docs/ARTIFACT_REVIEW_NOTES.md)、[多审阅人反馈汇总](docs/ARTIFACT_FEEDBACK_COLLECTION.md) 以及 [CSV 审阅交换](docs/ARTIFACT_REVIEW_CSV.md)。
- **日志分析工具**：内置 `cmd/compare_runs`（[运行对比](docs/COMPARE_RUNS.md)）、`cmd/journal_csv`（[日志导出 CSV](docs/JOURNAL_CSV.md)）、`cmd/list_runs`（[已存运行目录](docs/SAVED_RUN_DIRECTORY.md)）、`cmd/run_report`（[独立 HTML 报告](docs/RUN_REPORT.md)）与 [作业日志浏览器](docs/JOB_JOURNAL_EXPLORER.md)。
- **信息源阅读**：内置 [RSS / Atom / JSON Feed 阅读器](docs/READ_FEED.md) 与 [订阅源发现](docs/DISCOVER_FEEDS.md)，无需联网模型即可离线筛选摘要。

## 核心子系统与目录

| 目录 | 职责说明 |
| --- | --- |
| `agent/` | 核心对话循环与工具执行运行时 |
| `gateway/` | 常驻服务、HTTP/RPC 接口、通道管理与 ACP 控制 |
| `job/` | 提案规划、工作流编译、作业执行、产物存档与记忆集成 |
| `workspace/` | 配置工作区运行时及按次隔离的作业工作区 |
| `security/` | 会话作用域、审批策略、配对机制与命令安全规则 |
| `acp/` | 远程 Agent 控制面与外部执行调度 |
| `mooncode/` | MoonCode 原生会话、日志协议与工具执行契约 |
| `job_journal/` | 持久化作业日志读写与回放 |
| `evidence/` | 工作区证据包校验（`moonclaw evidence validate`） |
| `ui/rabbita-job/` | 基于 Rabbita 的本地及远程操作界面 |
| `cmd/` | 命令行入口及独立离线分析子命令 |

## 快速开始

在仓库根目录执行以下命令。`--home /path/to/MoonSuiteRoot` 指定 MoonSuite 根目录，运行时状态默认落盘在 `/path/to/MoonSuiteRoot/.moonsuite/products/moonclaw/`。

### 初始化与认证

```bash
# 查看初始化状态
moon run cmd/main -- onboard status --home /path/to/MoonSuiteRoot

# 连接 Codex OAuth 并切换主模型
moon run cmd/main -- onboard auth codex --home /path/to/MoonSuiteRoot

# 注册 Codex ACP 远程目标
moon run cmd/main -- acp add codex --home /path/to/MoonSuiteRoot
```

如需配置 Feishu 通道：

```bash
moon run cmd/main -- onboard configure \
  --home /path/to/MoonSuiteRoot \
  --enable-feishu \
  --feishu-app-id <app_id> \
  --feishu-app-secret <app_secret>
```

### 启动网关与操作界面

建议指定独立工作目录，避免生成文件混入源码仓库：

```bash
mkdir -p /path/to/MoonSuiteRoot/.moonsuite/products/moonclaw/workspace
moon run cmd/main -- gateway start \
  --home /path/to/MoonSuiteRoot \
  --cwd /path/to/MoonSuiteRoot/.moonsuite/products/moonclaw/workspace
```

网关启动后访问 `http://localhost:18123/ui` 打开操作界面。如果提示缺少 Rabbita 前端构建产物，先运行：

```bash
./scripts/build-rabbita-ui.sh
```

### 本地交互与导入提案

```bash
# 本地命令行对话
moon run cmd/main -- interactive

# 本地终端界面
moon run cmd/main -- tui

# 导入外部提案包（附加 --confirm 可立即执行）
moon run cmd/main -- proposal import keeper/jobs/ingest-001.json --home /path/to/MoonSuiteRoot
```

### Feishu 常用指令

网关连通 Feishu 后，可在对话中使用以下指令：

- 规划与提案：`/plan <描述>`、`/preview`、`/promote`、`/plan-job <描述>`、`/e2e <描述>`
- 提案审批：`/confirm <proposal_id>`、`/revise <proposal_id> <建议>`、`/reject <proposal_id>`
- 作业控制：`/jobs`、`/job-status <job_id|run_id>`、`/resume <补充内容>`、`/job-stop <job_id|run_id>`、`/job-force-stop <job_id|run_id>`
- 记忆读写：`/remember <内容>`、`/memory-search <关键词>`

## 开发与验证

MoonClaw 是标准 MoonBit 项目，常用校验命令如下：

```bash
moon check --target native
moon test --target native --strip -j 2
moon info
moon fmt
```

`--strip` 会省略测试可执行文件中的调试符号，显著缩短大型测试驱动的链接耗时。需要原生调用栈调试时去掉 `--strip` 即可。

构建当前平台的桌面发布包与清单文件：

```bash
./scripts/package-release.sh dist
```

## 关键文档索引

- 产品与边界：[docs/PRODUCT_CONTRACT.md](docs/PRODUCT_CONTRACT.md)、[docs/executable_book_runtime_boundary.md](docs/executable_book_runtime_boundary.md)、[docs/RESPONSIBILITY_AND_TESTABILITY.md](docs/RESPONSIBILITY_AND_TESTABILITY.md)、[docs/CAPABILITY_INVOCATION.md](docs/CAPABILITY_INVOCATION.md)
- 架构与总览：[docs/README.md](docs/README.md)、[docs/system_architecture.md](docs/system_architecture.md)、[docs/job_system_architecture.md](docs/job_system_architecture.md)、[docs/GATEWAY_USAGE.md](docs/GATEWAY_USAGE.md)
- 通道与扩展：[docs/extension_packs.md](docs/extension_packs.md)、[docs/feishu_extension_reference.md](docs/feishu_extension_reference.md)、[docs/weixin_setup.md](docs/weixin_setup.md)、[docs/evidence_quality.md](docs/evidence_quality.md)
- 预期行为指南：[docs/expected_behaviors/README.md](docs/expected_behaviors/README.md)、[docs/expected_behaviors/chat_and_job_flow.md](docs/expected_behaviors/chat_and_job_flow.md)、[docs/expected_behaviors/workspace_and_memory.md](docs/expected_behaviors/workspace_and_memory.md)、[docs/expected_behaviors/operator_ui.md](docs/expected_behaviors/operator_ui.md)
