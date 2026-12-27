---
name: network-topology-ops
description: 通用多节点受管设备（Router、NAS、Proxmox、VPS 示例）的只读 SSH 健康巡检、拓扑速查与桌面弹窗告警模板。执行定期巡检、排查连通性、定位服务位置或汇总异常时使用。
---

# 通用多节点只读 SSH 健康巡检与桌面告警模板

> **默认红线**：所有 SSH 排查默认严格只读；未经主人明确授权不改动任何远程设备配置、防火墙、容器或服务。在 `memory/devices.md` 中标记为忽略的设备（示例：`192.0.2.11` / `<IGNORED_HOST_NAME>`）始终跳过。
>
> **脱敏说明**：以下地址全部为 RFC 5737 文档示例网段（`192.0.2.0/24`、`198.51.100.0/24`、`203.0.113.0/24`）、`example.com` 或占位符；实机执行时以本地 `memory/devices.md` 为准。

## 1. 通用设备分类模板（示例）

统一 SSH 密钥位于本机 `%USERPROFILE%\.ssh\<YOUR_SSH_KEY>`（完整连接参数见本地 `memory/devices.md`）。

| 名称 | 类别 | 地址:端口 (用户) | 系统 / 角色示例 | 重点巡检项 |
| --- | --- | --- | --- | --- |
| **router-main** | Router | `192.0.2.1:22` (`root`) | 内网主路由 / 网关（`router.example.com`） | 连通性、负载、内存、`overlay`/磁盘余量、关键网络服务 |
| **nas-main** | NAS | `192.0.2.50:<SSH_PORT>` (`<NAS_USER>`) | 存储与内网自托管 Docker 服务 | 存储卷使用率、异常重启容器、关键端口存活 |
| **pve-main** | Proxmox | `192.0.2.10:22` (`root`) | 虚拟化宿主机（承载业务/测试 VM） | 系统盘与备份存储水位、内存、VM 运行态 |
| **vps-main** | VPS | `203.0.113.10:<SSH_PORT>` (`root`) | 公网应用与反向代理示例（`vps.example.com`） | 磁盘/内存水位、关键服务与证书、近 7 天流量趋势 |

## 2. 简化拓扑示意图（示例）

```text
[局域网 192.0.2.0/24]
  ├─ 工作站 (<CLIENT_IP>) / nas-main (.50) / pve-main (.10)
  └─ 默认网关: router-main (192.0.2.1)
                  │
                  ▼ 公网 / 上联
           [vps-main] (203.0.113.10, vps.example.com)
```

## 3. 只读 SSH 健康巡检清单

按设备类型挑选只读命令（避免任何写操作或长时间阻塞命令）：

- **通用基础状态**：`uptime`、`uname -a`、`free -h`（或 `/proc/meminfo`）、`df -h`
- **系统服务**：`systemctl list-units --failed`（systemd 主机）或对应轻量系统服务状态命令
- **Docker 容器**（如已部署）：`docker ps -a --format "table {{.Names}}\t{{.Status}}"`
- **虚拟化宿主机（Proxmox）**：`qm list`（只读查看 VM 运行态）与存储水位
- **流量与异常日志**：只读查看近期流量统计或最近数行系统告警日志（如 `journalctl -p err -n 20 --no-pager`）

## 4. 故障快速定界表

| 现象 | 第一跳排查设备 | 建议只读检查方向 |
| --- | --- | --- |
| 内网多设备同时失联 | `pve-main` / `router-main` | 检查宿主机与网关 VM 状态、上联连通性 |
| 存储空间接近阈值 / 容器不可用 | `nas-main` | 检查各存储卷 `df -h` 与容器运行状态 |
| 公网服务异常 / 流量异常飙升 | `vps-main` | 检查关键服务状态、错误日志与流量统计 |
| 某台受管设备 SSH 超时 | 目标设备 | 确认是否在 `devices.md` 忽略清单；检查路由与端口可达性 |

## 5. 本机右下角弹窗提醒（仅需主人接手时触发）

定期静默巡检发现需要主人人工介入的异常时，执行：

```powershell
powershell -ExecutionPolicy Bypass -File 'skills/network-topology-ops/scripts/notify-toast.ps1' -Title '全能网管：发现需接手异常' -Message '<异常摘要>'
```

无异常或无新增需处理项时严禁弹窗，直接静默结束（`NO_REPLY`）。
