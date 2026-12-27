# 每周静默巡检（Automation 模板）

对应 Orca Automation：`每周静默巡检`（挂载在 Bot「全能网管」下）。

## 1. 触发与运行参数

| 参数 | 值 |
| --- | --- |
| `name` | `每周静默巡检` |
| `rrule` | `FREQ=WEEKLY;BYDAY=SA;BYHOUR=9;BYMINUTE=0`（示例时间，按需调整） |
| `timezone` | `Asia/Shanghai` |
| `host` | `self`（`executionTargetType: local` / `local_host_service`） |
| `runsIn` | `new` |
| `resultsTo` | `chat`（Bot Chat） |
| `agentId` | `antigravity` |
| `workspaceMode` | `existing`（指向「全能网管」工作目录） |
| `missedRunPolicy` | `run_once_within_grace`（`missedRunGraceMinutes: 720`） |
| `enabled` | `true` |

## 2. 脱敏 Prompt 模板

```text
按 memory/devices.md 登记的受管设备清单（涵盖 Router / NAS / Proxmox / VPS 等示例类型，忽略标记为“不巡检”的设备，如 <IGNORED_HOST_IP> <IGNORED_HOST_NAME>）及 skills/network-topology-ops/SKILL.md，执行全量只读 SSH 静默巡检：检查各设备连通性、系统负载、内存、磁盘/overlay 水位、关键服务与容器健康态、虚拟化宿主机（如 Proxmox）运行中 VM、以及公网 VPS 流量趋势是否有异常飙升。同时检查本机系统盘（如 C 盘）空间水位：若可用空间 < 20 GB 或使用率 >= 85%，按本机配置的可选磁盘清理技能执行只读盘点（例如 scan / review，定位大文件夹），将只读清理计划与审批草案保存到指定非系统盘报告目录（如 <CLEANUP_PLAN_DIR>，位于 <WORKSPACE_ROOT> 下），逐项核查用途与运行态并整理拟删清单与重建影响（严禁删除任何文件，等主人明确批准具体 ID 后再执行）。除按需在指定报告目录保存只读清理计划文件外，不修改或删除任何本机业务/系统文件，也不改动任何远程设备配置。判断是否需要主人接手（如设备失联、远程磁盘>=95%或持续恶化需清理、内存>=95%或 OOM、关键服务/容器异常、公网流量异常飙升、或本机系统盘触发 <20GB / >=85% 需审批清理；已知低危常态不重复打扰）。若一切正常无需主人接手：保持完全静默，不弹窗、不发消息，最终回复仅输出 NO_REPLY。若存在需要主人接手的异常：1）先执行 powershell -ExecutionPolicy Bypass -File skills/network-topology-ops/scripts/notify-toast.ps1 -Title 全能网管：发现需接手异常 -Message <简明异常摘要> 触发 Windows 右下角弹窗提醒；2）在本对话用主人设备命名简明汇报异常详情与建议处理项（系统盘达阈值时附拟删 ID/路径/大小/重建影响及大软件迁移建议，并建 Needs you 审批项）。
```

> 使用前请按个人实际情况调整模板中的设备类别、工作目录（如 `<WORKSPACE_ROOT>`：`~/AI` 或 `D:\AI`）、只读报告目录 `<CLEANUP_PLAN_DIR>`、忽略设备标记、巡检周期与告警阈值。

## 3. 重建命令指引

在 Orca GUI 的 **Automations** 页面新建，或通过 CLI 创建（具体子命令参数以本机 `orca automations create --help` 为准）：

```powershell
# 先确认可用参数与 Bot ID
orca automations create --help
orca bot list
```

关键字段填写核对：
- 名称：`每周静默巡检`
- 归属 Bot：`全能网管`（`runsIn: new`、`resultsTo: chat`）
- 周期：`FREQ=WEEKLY;BYDAY=SA;BYHOUR=9;BYMINUTE=0`（示例时间，按需调整），时区 `Asia/Shanghai`
- 运行主机：`self`（本机）
- Agent：`antigravity`
- 工作区：`existing`（选择 `全能网管` 对应的 Bot 目录 `%USERPROFILE%\.orca\bots\bot-2`）
- Prompt：复制上方模板内容并按真实环境微调
