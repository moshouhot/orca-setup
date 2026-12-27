# Orca 全局设置与重建对照表

基于 **Orca v1.4.323** 整理，仅记录非敏感设置项。结构化参考见 [orca-settings.reference.json](../manifests/orca-settings.reference.json)。

> **安全边界**：本仓库不包含任何 Orca 数据库（`*.db` / `*.sqlite`）、账号凭证、配对码、E2EE 密钥（`orca-e2ee-keypair.json`）、`bot.json`、`AGENTS.md` 或 `CLAUDE.md`。

## 1. Profile 与路径约定

| 项目 | 参考值 | 说明 |
| --- | --- | --- |
| Profile | `local-default` | Personal（cloud-linked） |
| 安装目录示例 | `<ORCA_INSTALL_DIR>`（如 `C:\Program Files\Orca`） | 按本机实际安装路径调整 |
| Bot 根目录 | `%USERPROFILE%\.orca\bots` | 4 个 Bot 分别对应 `bot`、`bot-2`、`bot-3`、`bot-4` |
| 默认工作区目录 | `%USERPROFILE%\orca\workspaces` | 托管 worktree 根目录 |
| 统一业务工作目录 | `<WORKSPACE_ROOT>`（示例：`D:\AI` 或 `~/AI`） | 项目与计划报告默认存放地 |

## 2. 默认项与权限

| 设置键 | 参考值 |
| --- | --- |
| `defaultTuiAgent` | `antigravity` |
| `agentDefaultSurface` | `chat` |
| `localWindowsRuntimeDefault` | `windows-host` |
| `botsEnabled` | `true` |
| `uiLanguage` | `system` |
| `theme` | `system` |
| `agentPermissionDefault` | `full-access` |
| `nativeChatPermissionMode` | `full-access` |

## 3. 恢复与空闲策略

| 设置键 | 参考值 | 说明 |
| --- | --- | --- |
| `nativeChatAutoContinueAfterUsageLimit` | `true` | 额度窗口恢复后自动继续 |
| `nativeChatResumeWorkOnRestart` | `true` | 重启 Orca 后恢复未完成任务 |
| `nativeChatIdleCompaction` | `true` | 空闲 30 分钟自动停驻压缩 |

## 4. 工作区与自动清理

| 设置键 | 参考值 | 说明 |
| --- | --- | --- |
| `nestWorkspaces` | `true` | 嵌套工作区 |
| `worktreeVisibilityDefaults.external` | `hide` | 隐藏外部 worktree |
| `workspaceCleanupPolicy.botWorkspaces` | `true` | 自动清理已完成的 Bot 工作区 |
| `workspaceCleanupPolicy.merged` | `true` | 自动清理已合并分支工作区（保留含未提交改动的工作区） |
| `deleteOrcaChatsWithWorkspace` | `true` | 随工作区删除关联对话 |
| `deleteChatHistoryWithWorkspace` | `true` | 随工作区删除历史 |
| `deleteAgentTranscriptsWithWorkspace` | `true` | 随工作区删除转录 |

## 5. Agent 启停

- **活跃主力**：`antigravity`、`codex`、`claude`（可选配对远端主机 `<remote-host>`）
- **禁用列表**：`grok`、`opencode`、`mimo-code`、`pi`、`gemini`、`cline`、`droid`、`qwen-code`、`codebuddy`

## 6. 配对环境角色示例

| 环境名 | 角色 |
| --- | --- |
| `local` | 本机主宿主（运行 Orca Desktop、Antigravity 与 Codex） |
| `<remote-host>`（示例：`remote-claude`） | 可选远端配对主机，运行 Claude Code（模型占位符：`<claude-opus-model>` / `<claude-sonnet-model>`，通过 `orca agent models` 替换为本机/远端实际可用模型 ID） |

## 7. 4 个 Bot 运行设置

> 运行 `orca agent models` 查看本机可用模型 ID，将下表中的 `<primary-model>` 替换为实际选用的模型 slug。

| Bot 名称 | 现网目录 | 仓库目录 | 底层 Agent | 权限 | Launch 模型 / 强度 | 通知（三项） | `tidyUp` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **小秘书** | `bot` | `bots/secretary` | `antigravity` | `full-access` | `<primary-model>` / `high` | 全开 | 关闭 |
| **全能网管** | `bot-2` | `bots/netops` | `antigravity` | `full-access` | `<primary-model>` / `high` | 全开 | 开启（每晚 `05:30`，示例时间，按需调整） |
| **开发大神** | `bot-3` | `bots/dev-master` | `antigravity` | `full-access` | `<primary-model>` / `high` | 全开 | 关闭 |
| **BOT管家** | `bot-4` | `bots/bot-manager` | `antigravity` | `full-access` | 默认 | 全开 | 关闭 |

## 8. 可选外部 Skills 目录说明（不随库打包）

换机后可按个人需要自行在以下目录安装/同步公共或自定义技能（示例占位）：

- `~/.agents/skills`：可选跨工具通用技能（如多模型审查协作、远端主机委派、只读磁盘盘点、测试虚拟机管理等，按需替换）
- `~/.gemini/config/skills`：可选 Antigravity 公共技能（如 `orca-cli`、`orchestration`、浏览器自动化技能等）
- `~/.codex/skills`：可选 Codex 公共技能
