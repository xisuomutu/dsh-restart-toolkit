# DSH Restart Toolkit 1.1.1

> 发布日期：2026-12-15  
> 适用平台：Windows 10/11  
> 适用 DSH：DeepSeek Harness Desktop 0.3.0-rc.2  
> 许可：MIT

## 1. 概述

**非官方 Windows 补丁工具包**，为 DSH Desktop 的原生托盘菜单添加“重启 DeepSeek Harness”，
并执行一次完整、可验证的桌面重启。

1.1.1 是针对 DSH Desktop 0.3.0-rc.2 的兼容性发布。0.3.0-rc.2 的桌面壳仍使用与
0.3.0-rc.1 相同的补丁锚点；本次没有修改托盘、重启编排或 watchdog 逻辑，只重新校验补丁、
更新版本与文档，并重新生成发布包。

1.1.0 继续适用于 0.3.0-rc.1；0.2.2-rc.5 使用 1.0.0，不得混用。

本项目不是 DSH 插件市场包。托盘属于 Electron 桌面壳，工具包通过修改本地 `app.asar`
实现，并提供备份、校验和回滚。

## 2. 主要变更

### 2.1 0.3.0-rc.2 兼容

- 11 处锚点在 0.3.0-rc.2 上全部匹配，`build-patch.mjs` / `check-patch.mjs` 通过；
- 0.3.0-rc.1 → 0.3.0-rc.2 的 `lib/main.js` 变化主要来自打包依赖和内部重构，
  `desktopClientVersion()` 更新为 `0.3.0-rc.2`，未改变托盘、Host、退出或重启代码；
- 重新生成 `desktop-shell/patch/main.js.patch`；补丁逻辑与 1.1.0 相同；
- 0.3.0-rc.2 更新仍会替换 `app.asar` 并删除 `tray-restart-watchdog.cjs` 与
  `app.asar.bak-*`，升级后需要重新应用。

### 2.2 保留能力

- 托盘项 `重启 DeepSeek Harness` / `Restart DeepSeek Harness`，保留原有“打开/退出”项；
- `app.relaunch()` + `quitWithoutConfirmation()` 完整退出链；
- 独立 watchdog：旧进程退出、新实例启动、稳定期校验、超时清理、回执与错误提示；
- 欢迎状态 RPC 瞬时错误重试，以及 `startup.log`、`host-stderr.log`、`host-events.log`；
- 可选 Cordis bundle `/restart-dsh`，复用同一 `restart-app` IPC；
- README 第 1 节 AI 安装提示词，版本更新为 1.1.1。

### 2.3 文档与版本

- `VERSION`、README、INSTALL、架构/测试文档、NOTICE、DISCLAIMER 更新为 1.1.1；
- 兼容版本和参考构建值更新为 `0.3.0-rc.2`；
- README 的 AI 提示词同步更新为下载 1.1.1，并拒绝用 1.0.0 或 1.1.0 顶替。

## 3. 系统要求

| 项 | 要求 |
|---|---|
| 操作系统 | Windows 10/11 |
| DSH | DeepSeek Harness Desktop 0.3.0-rc.2 |
| Node.js | 20+，`PATH` 中可执行 |
| PowerShell | 5.1 |
| 终端 | 应用步骤从 DSH 之外的 PowerShell / Windows Terminal 运行 |

## 4. 安装

1. 下载 `dsh-restart-toolkit-1.1.1.zip` 与 `.sha256.txt`；
2. 解压到固定目录；
3. 运行 `doctor.ps1`，确认锚点匹配、ASAR integrity disabled；
4. 从本地 0.3.0-rc.2 的 `resources\app.asar` 生成补丁；
5. dry-run；
6. 应用并重启；
7. 验证托盘项与 `/restart-dsh`。

不想手动执行命令时，可直接复制 [README](README.md) 第 1 节的 AI 提示词；AI 会先询问
解压目录，并从 GitHub Releases 下载匹配版本。

完整命令、兼容性判断和回滚步骤见 [INSTALL.md](INSTALL.md)。

## 5. 验证

| 项 | 结果 |
|---|---|
| 自动化测试 | 17/17 通过（托盘 9、watchdog 4、命令 4） |
| 环境检查 | `doctor.ps1`：锚点匹配、ASAR integrity disabled、RunAsNode enabled |
| 字节一致性 | `git apply` 重建的 `lib/main.js` 与 `build-patch.mjs` 输出一致 |
| 构建回读 | `lib/main.js` 1,055,837 字节，哈希 `3fe55e54…` |
| 归档哈希 | `b24e7a7ca982dda84ad238f42885390d33c77c4b9474a671096a550215453d62` |
| 部署预检 | `apply-patched-asar.ps1` dry-run 通过（输入/输出哈希匹配） |
| 实机验收 | 0.3.0-rc.2 上 T1/T2 通过：托盘菜单正常；重启后新实例启动、无残留，`last-result.json` 为 `status=ok` |

详细测试与证据见 [docs/03-test-plan.md](docs/03-test-plan.md)。

## 6. 兼容性与限制

- 非官方，不隶属 DeepSeek；使用风险自负；
- 仅支持 Windows Desktop **0.3.0-rc.2**；`0.3.0-rc.1` 请使用 1.1.0，`0.2.2-rc.5` 请使用
  1.0.0，不得混用；
- 其它版本或构建可能锚点失败，不得强行应用；
- ASAR 完整性、代码签名、企业策略、杀毒或更新可能阻止/覆盖补丁；
- 应用脚本会生成新的 `app.asar.bak-<timestamp>`；应用无法启动时用它回滚；
- DSH 更新会替换 `app.asar` 并删除 watchdog/备份，升级后必须重新生成并应用补丁；
- 重启会中断正在运行的轮次、工具、终端和任务；会话日志持久化，进行中的工作不会保留；
- 不得分发 `app.asar`、备份或 DeepSeek 二进制。

## 7. 校验和

ZIP 的 SHA-256 见附件：

```text
dsh-restart-toolkit-1.1.1.zip.sha256.txt
```

下载后校验：

```powershell
Get-FileHash .\dsh-restart-toolkit-1.1.1.zip -Algorithm SHA256
Get-Content .\dsh-restart-toolkit-1.1.1.zip.sha256.txt
```

## 8. 许可证与声明

工具包采用 MIT 许可证。DeepSeek Harness 采用 MIT 许可证，Copyright (c) 2026 DeepSeek；
Electron/Chromium 组件带有各自许可证。详见 [LICENSE](LICENSE)、[NOTICE.md](NOTICE.md)、
[DISCLAIMER.md](DISCLAIMER.md)。
