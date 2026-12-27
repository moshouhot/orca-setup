# orca-setup

可移植、已脱敏的 Orca 全局设置参考与 4 位 Bot 配置模板仓库（基于 Orca v1.4.323）。

> **零敏感声明**：本仓库不包含任何真实公网/内网 IP、个人或企业域名、邮箱、本机主机名/用户名、私有业务绝对路径、SSH 密钥、Token/Cookie/配对码、Orca 数据库、`bot.json`、`AGENTS.md`、`CLAUDE.md`、`journal/` 或 `.bak*` 备份文件。所有网络拓扑示例均采用占位符、`example.com` 或 RFC 5737 文档网段（`192.0.2.0/24`、`198.51.100.0/24`、`203.0.113.0/24`）。

## 1. 架构总览与 4 位 Bot 分工

```text
                      ┌──────────────────────┐
                      │        小秘书         │  需求收件箱 / 模糊拆解 / 跨 Bot 汇总与派活
                      └──────────┬───────────┘
           ┌─────────────────────┼─────────────────────┐
           ▼                     ▼                     ▼
  ┌────────────────┐    ┌────────────────┐    ┌────────────────┐
  │    开发大神     │    │    全能网管     │    │    BOT管家      │
  │ 软件研发与验收  │    │ 运维/磁盘/VM模板│    │ Orca 体检与维护 │
  └────────────────┘    └────────────────┘    └────────────────┘
```

- **小秘书**（`secretary`）：统一需求收件箱与总调度员；单领域明确任务用 `handoff` 派发，跨领域复合任务先 `question` 调研再拆单。
- **全能网管**（`netops`）：远程设备（Router / NAS / Proxmox / VPS 示例）只读巡检与通用排障、本机系统盘盘点与审批清理计划、可选测试虚拟机管理；挂载每周六 09:00（示例时间，按需调整）静默巡检。
- **开发大神**（`dev-master`）：软件研发总控；按可选多模型协作审查流程（默认轻量 `lean`，按需 `strict`）协同本机主控、编码/审查 Agent 与可选远端主机（`<remote-host>`）自动推进与独立异族验收。
- **BOT管家**（`bot-manager`）：Orca 日志排障、Bot/Worker 健康监视、可维护配置优化（先草案后备份，只监不乱杀）。

## 2. 目录映射表

| 中文名 | 仓库目录 | 现网目录（`%USERPROFILE%\.orca\bots\`） | 头像文件 | Launch（模型 / 强度，运行 `orca agent models` 替换） | `tidyUp` |
| --- | --- | --- | --- | --- | --- |
| 小秘书 | `bots/secretary/` | `bot/` | `assets/avatars/secretary.jpg`（1024×1024） | `<primary-model>` / `high` | 关闭 |
| 全能网管 | `bots/netops/` | `bot-2/` | `assets/avatars/netops.jpg`（1024×1024） | `<primary-model>` / `high` | 每晚 `05:30`（示例时间，按需调整） |
| 开发大神 | `bots/dev-master/` | `bot-3/` | `assets/avatars/dev-master.jpg`（1024×1024） | `<primary-model>` / `high` | 关闭 |
| BOT管家 | `bots/bot-manager/` | `bot-4/` | `assets/avatars/bot-manager.jpg`（1024×1024） | 默认 | 关闭 |

> **头像说明**：`assets/avatars/*.jpg` 为 AI 生成的示例头像（1024×1024），已无损剥离 C2PA/APP11 等元数据，可自由替换。

## 3. 仓库结构

- [docs/orca-global-settings.md](docs/orca-global-settings.md)：Orca 全局设置与 rebuild 对照表
- [manifests/orca-settings.reference.json](manifests/orca-settings.reference.json)：非敏感结构化设置参考清单
- [automations/weekly-patrol.md](automations/weekly-patrol.md)：脱敏后的「每周静默巡检」模板与重建指引
- [scripts/restore-bots.ps1](scripts/restore-bots.ps1)：Windows PowerShell 5.1 安全的 Bot 配置恢复脚本（支持 `-WhatIf`）
- `bots/{secretary,netops,dev-master,bot-manager}/`：各 Bot 的 `SOUL.md`、`MEMORY.template.md`、`memory/board.template.md`；其中 `bots/netops/` 额外包含 `memory/devices.example.md`、1 个通用脱敏技能 `skills/network-topology-ops/SKILL.md` 及 `scripts/notify-toast.ps1`
- `assets/avatars/`：4 张 AI 生成的示例 JPG 头像（已无损剥离元数据）

## 4. 换机 / 重装恢复 SOP

### 第一步：人工操作项（前置）

1. 安装 Orca Desktop（安装目录示例 `<ORCA_INSTALL_DIR>`，如 `C:\Program Files\Orca`，可按需调整）并登录个人账号（Profile：`local-default`）。
2. 按 [docs/orca-global-settings.md](docs/orca-global-settings.md) 与 [manifests/orca-settings.reference.json](manifests/orca-settings.reference.json) 在 GUI 中配置全局开关、默认 Agent、工作区清理策略，并禁用不需要的 Agent。
3. 如使用远端 Claude 协同，按需配对自己的远端环境（文档中以 `<remote-host>` / `remote-claude` 作为示例）。
4. 在 Orca 中新建 4 个 Bot（顺序对应 `bot`、`bot-2`、`bot-3`、`bot-4`：`小秘书`、`全能网管`、`开发大神`、`BOT管家`），上传 `assets/avatars/` 中对应 JPG 头像（或替换为自定义头像），并运行 `orca agent models` 后填入各 Bot 的实际可用模型 ID、强度、`permissionMode`、通知开关与 `tidyUp`。
5. 按个人需要在本机技能目录（`~/.agents/skills`、`~/.gemini/config/skills`、`~/.codex/skills`）安装/同步所需外部公共或自定义 Skills，本仓库不打包第三方整库。

### 第二步：脚本自动恢复项

在 Windows PowerShell 5.1 中先用 `-WhatIf` 预览计划动作：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\restore-bots.ps1 -WhatIf
```

确认无误后执行恢复（可按需传入 `-BotsRoot` 指向自定义目录）：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\restore-bots.ps1
```

脚本行为说明：
- **自动备份并更新**：`SOUL.md` 若目标已存在，先备份为 `SOUL.md.<yyyyMMdd-HHmmss>.bak` 后写入新版。
- **同步技能与脚本**：复制 `bots/netops/skills/` 下的通用技能 `network-topology-ops/SKILL.md` 与 `scripts/notify-toast.ps1` 到 `bot-2/skills/`。
- **仅首次初始化（绝不覆盖）**：`MEMORY.md`、`memory/board.md`、`bot-2/memory/devices.md` 仅在目标文件**不存在**时从对应 template/example 创建。
- **严禁触碰**：脚本绝不读写 Orca 数据库、`bot.json`、`AGENTS.md`、`CLAUDE.md` 或任何凭据文件。

### 第三步：人工收尾项

1. 从本地加密备份恢复 SSH 密钥至 `%USERPROFILE%\.ssh\<YOUR_SSH_KEY>`。
2. 编辑 `%USERPROFILE%\.orca\bots\bot-2\memory\devices.md`，将占位符/RFC 5737 示例替换为真实设备清单（`.gitignore` 已忽略真实 `devices.md`）。
3. 核对并按需微调 `bot-2/skills/network-topology-ops/SKILL.md` 中的占位符与巡检重点。
4. 按 [automations/weekly-patrol.md](automations/weekly-patrol.md) 在 Orca 中创建「每周静默巡检」Automation（示例周期：`FREQ=WEEKLY;BYDAY=SA;BYHOUR=9;BYMINUTE=0`，按需调整；`host: self`，`runs in: new`，`results to: Bot Chat`）。
5. 执行只读检查（`orca status`、`orca bot list`、`orca automations list`）确认一切就绪。
