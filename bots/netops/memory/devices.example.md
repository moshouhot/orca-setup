# 受管设备档案与服务清单（示例模板）

> 本文件仅包含通用设备类别占位符、`example.com` 与 RFC 5737 文档网段示例（`192.0.2.0/24`、`198.51.100.0/24`、`203.0.113.0/24`）。
> 恢复到 `%USERPROFILE%\.orca\bots\bot-2\memory\devices.md` 后，请自行替换为真实设备信息。真实 `devices.md` 已被 `.gitignore` 忽略，严禁提交到仓库。

统一 SSH 登录参数（按需替换私钥路径）：`-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -i "%USERPROFILE%\.ssh\<YOUR_SSH_KEY>"`

| 名称 | 类别 | 用户 | 地址 | 端口 | 系统 / 说明 | 核心角色与主要服务 | 巡检重点 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **router-main** | Router | `root` | `192.0.2.1` | `22` | Router OS（如 OpenWrt / Linux） | 内网网关与基础网络服务示例（`router.example.com`） | 连通性、负载、内存、overlay / 磁盘水位 |
| **nas-main** | NAS | `<NAS_USER>` | `192.0.2.50` | `<SSH_PORT>` | Linux NAS | 存储卷 `/volume1`~`N` 与自托管 Docker 容器栈 | 存储卷使用率、RAID 健康与容器存活 |
| **pve-main** | Proxmox | `root` | `192.0.2.10` | `22` | Proxmox VE | 虚拟化宿主机，承载内网应用与测试 VM | 系统盘与备份盘水位、内存与 VM 运行态 |
| **vps-main** | VPS | `root` | `203.0.113.10` | `<SSH_PORT>` | Linux VPS（`vps.example.com`） | 公网业务应用、反向代理与监控服务示例 | 磁盘/内存水位、关键服务状态与流量趋势 |

## 忽略设备（不巡检、不触碰）

- `<IGNORED_HOST_NAME>` (`192.0.2.11`)：在本地标记为不巡检的设备示例。
