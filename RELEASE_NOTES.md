# DSH Restart Toolkit 1.1.0

> 发布日期：2026-12-14  
> 适用平台：Windows 10/11  
> 适用 DSH：DeepSeek Harness Desktop 0.3.0-rc.1  
> 许可：MIT

## 1. 概述

**非官方 Windows 补丁工具包**，为 DSH Desktop 的原生托盘菜单添加“重启 DeepSeek Harness”，
并执行一次完整、可验证的桌面重启。

1.0.0 的补丁针对 DSH Desktop 0.2.2-rc.5。0.3.0-rc.1 将桌面壳的 `DesktopHostProcess`
构造参数重构为 options 对象，1.0.0 的三处 Host 锚点不再匹配；1.1.0 按新结构重新适配，
托盘菜单、重启编排、watchdog 和启动加固均保留。

本项目不是 DSH 插件市场包。托盘属于 Electron 桌面壳，工具包通过修改本地 `app.asar`
实现，并提供备份、校验和回滚。

## 2. 主要变更

### 2.1 0.3.0-rc.1 适配

- 补丁基线更新为 `@deepseek-ai/dsh-desktop` **0.3.0-rc.1**，共 11 处严格锚点；
- `DesktopHostProcess` 不再改构造器签名，重启回调通过
  `options.onRestartRequest` 注入；
- `restart-app` IPC 在 Host 消息入口处理，不进入通用 Host 事件校验；
- `DSH_DESKTOP_RESTART_IPC=1` 写入 Host 的 `environment` options；
- 移除 1.0.0 的字段、构造器参数和构造器赋值三处旧锚点。

### 2.2 保留能力

- 托盘项 `重启 DeepSeek Harness` / `Restart DeepSeek Harness`，保留原有“打开/退出”项；
- `app.relaunch()` + `quitWithoutConfirmation()` 完整退出链；
- 独立 watchdog：旧进程退出、新实例启动、稳定期校验、超时清理、回执与错误提示；
- 欢迎状态 RPC 瞬时错误重试，以及 `startup.log`、`host-stderr.log`、`host-events.log`；
- 可选 Cordis bundle `/restart-dsh`，复用同一 `restart-app` IPC。

### 2.3 更新影响

DSH 0.3.0-rc.1 的更新器会替换 `resources\app.asar`，并删除安装目录中不属于发行包的
`tray-restart-watchdog.cjs` 与 `app.asar.bak-*`。升级后必须从新的原始 `app.asar` 重新生成
补丁，不能复用 1.0.0 的补丁或旧备份。

## 3. 系统要求

| 项 | 要求 |
|---|---|
| 操作系统 | Windows 10/11 |
| DSH | DeepSeek Harness Desktop 0.3.0-rc.1 |
| Node.js | 20+，`PATH` 中可执行 |
| PowerShell | 5.1 |
| 终端 | 应用步骤从 DSH 之外的 PowerShell / Windows Terminal 运行 |

## 4. 安装

1. 下载 `dsh-restart-toolkit-1.1.0.zip` 与 `.sha256.txt`；
2. 解压到固定目录；
3. 运行 `doctor.ps1`，确认锚点匹配、ASAR integrity disabled；
4. 从本地 0.3.0-rc.1 的 `resources\app.asar` 生成补丁；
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
| 构建回读 | `lib/main.js` 1,048,211 字节，哈希 `42776a6f…` |
| 归档哈希 | `b6f6063f12ea2c7abc55927a9015434078bd3ba66832ba0ec18b1013e447c3fb` |
| 部署预检 | `apply-patched-asar.ps1` dry-run 通过（输入/输出哈希匹配） |
| 实机验收 | 0.3.0-rc.1 上 T1/T2 通过：托盘菜单正常；重启后新实例启动、无残留，`last-result.json` 为 `status=ok` |

详细测试与证据见 [docs/03-test-plan.md](docs/03-test-plan.md)。

## 6. 兼容性与限制

- 非官方，不隶属 DeepSeek；使用风险自负；
- 仅支持 Windows Desktop **0.3.0-rc.1**；0.2.2-rc.5 请使用 1.0.0，不得混用；
- 其它版本或构建可能锚点失败，不得强行应用；
- ASAR 完整性、代码签名、企业策略、杀毒或更新可能阻止/覆盖补丁；
- 应用脚本会生成新的 `app.asar.bak-<timestamp>`；应用无法启动时用它回滚；
- 重启会中断正在运行的轮次、工具、终端和任务；会话日志持久化，进行中的工作不会保留；
- 不得分发 `app.asar`、备份或 DeepSeek 二进制。

## 7. 校验和

ZIP 的 SHA-256 见附件：

```text
dsh-restart-toolkit-1.1.0.zip.sha256.txt
```

下载后校验：

```powershell
Get-FileHash .\dsh-restart-toolkit-1.1.0.zip -Algorithm SHA256
Get-Content .\dsh-restart-toolkit-1.1.0.zip.sha256.txt
```

## 8. 许可证与声明

工具包采用 MIT 许可证。DeepSeek Harness 采用 MIT 许可证，Copyright (c) 2026 DeepSeek；
Electron/Chromium 组件带有各自许可证。详见 [LICENSE](LICENSE)、[NOTICE.md](NOTICE.md)、
[DISCLAIMER.md](DISCLAIMER.md)。
