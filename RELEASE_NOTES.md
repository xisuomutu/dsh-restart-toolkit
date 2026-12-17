# DSH Restart Toolkit 1.1.2

> 发布日期：2026-12-17  
> 适用平台：Windows 10/11  
> 已验证 DSH：DeepSeek Harness Desktop 0.3.0-rc.3（其它版本以锚点检查为准）  
> 许可：MIT

## 1. 概述

**非官方 Windows 补丁工具包**，为 DSH Desktop 的原生托盘菜单添加“重启 DeepSeek Harness”，
并执行一次完整、可验证的桌面重启。

1.1.2 是针对 DSH Desktop 0.3.0-rc.3 的兼容性发布，也是首个采用锚点驱动兼容策略的版本。
0.3.0-rc.3 的 `lib/main.js` 哈希与 rc.2 不同（文件大小不变），但 11 处补丁锚点仍全部匹配；
本次没有修改托盘、重启编排或 watchdog 逻辑，并新增通用安装向导。

1.1.1 及更早版本是按 DSH 版本发布的固定适配版本，继续适用于各自验证过的 DSH 版本。

本项目不是 DSH 插件市场包。托盘属于 Electron 桌面壳，工具包通过修改本地 `app.asar`
实现，并提供备份、校验和回滚。

## 2. 主要变更

### 2.1 0.3.0-rc.3 兼容与锚点驱动

- 11 处锚点在 0.3.0-rc.3 上全部匹配，`build-patch.mjs` / `check-patch.mjs` 通过；
- `desktopClientVersion()` 更新为 `0.3.0-rc.3`；`lib/main.js` 原始哈希为
  `16a8072b06d3ffe223ae938053626ab507816d9a341be6ffe4264e4f9178d782`（1,050,174 字节），
  补丁后哈希为 `49c03b64f827f2289d06322d43dfbbf76158f7b95f29e91779a5020628a71323`
  （1,055,837 字节）；
- 重新生成 `desktop-shell/patch/main.js.patch`；补丁逻辑与 1.1.1 相同；
- 取消 DSH 版本号硬拦截：兼容性是 `doctor.ps1` READY、11 处锚点匹配且 ASAR 完整性校验
  关闭；1.1.2 已在 0.3.0-rc.3 上验证，其它版本通过锚点检查时会显示“未验证”提示并继续；
- 工具包不再因每个 DSH 版本单独发布；只有锚点/补丁逻辑需要修改时才需要更新补丁实现；
- 0.3.0-rc.3 更新会替换 `app.asar` 并删除 `tray-restart-watchdog.cjs` 与
  `app.asar.bak-*`，升级后仍需重新应用补丁。

### 2.2 通用安装向导

- 新增根目录 `APPLY.cmd` 与 `desktop-shell/patch/apply-wizard.ps1`，解压发布包后可直接双击；
- 自动查找 DSH 安装目录（运行中的进程、卸载注册表项和常见安装位置），无法判断时要求输入，
  支持把目录拖入窗口；
- 安装前检查 Windows、Node.js 20+、DSH 版本（仅提示）、补丁锚点和 ASAR 完整性；已应用补丁时
  停止，避免重复覆盖；
- 在临时目录生成补丁副本，调用 `apply-after-exit.ps1` 预检，等待用户从托盘退出 DSH 后
  应用补丁、安装 watchdog 并重新启动；
- 如果向导运行在 DSH 内部的终端中（进程祖先包含 `DeepSeek Harness.exe`），会拒绝执行并
  提示从资源管理器双击 `APPLY.cmd`。

### 2.3 保留能力

- 托盘项 `重启 DeepSeek Harness` / `Restart DeepSeek Harness`，保留原有“打开/退出”项；
- `app.relaunch()` + `quitWithoutConfirmation()` 完整退出链；
- 独立 watchdog：旧进程退出、新实例启动、稳定期校验、超时清理、回执与错误提示；
- 欢迎状态 RPC 瞬时错误重试，以及 `startup.log`、`host-stderr.log`、`host-events.log`；
- 可选 Cordis bundle `/restart-dsh`，复用同一 `restart-app` IPC；
- README 第 1 节 AI 安装提示词，版本更新为 1.1.2。

### 2.4 文档与版本

- `VERSION`、README、INSTALL、架构/测试文档、NOTICE、DISCLAIMER 更新为 1.1.2；
- 兼容性说明改为锚点驱动，0.3.0-rc.3 为已验证参考版本；
- README 的 AI 提示词同步更新为下载 1.1.2，并拒绝用 1.1.1 或更早版本顶替；
- 应用与回滚脚本的用户可见提示改为中文；校验、备份与回滚逻辑不变。

## 3. 系统要求

| 项 | 要求 |
|---|---|
| 操作系统 | Windows 10/11 |
| DSH | DeepSeek Harness Desktop（已验证 0.3.0-rc.3；其它版本以锚点检查为准） |
| Node.js | 20+，`PATH` 中可执行 |
| PowerShell | 5.1 |
| 终端 | 应用步骤从 DSH 之外的 PowerShell / Windows Terminal 运行 |

## 4. 安装

最简方式：在 DSH 运行时从资源管理器中双击根目录的 `APPLY.cmd`；它会自动检查环境、生成
补丁并预检，等待你退出 DSH 后应用与重启。手动步骤如下：

1. 下载 `dsh-restart-toolkit-1.1.2.zip` 与 `.sha256.txt`；
2. 解压到固定目录；
3. 运行 `doctor.ps1`，确认锚点匹配、ASAR integrity disabled；
4. 从本机 DSH 的 `resources\app.asar` 生成补丁；
5. dry-run；
6. 应用并重启；
7. 验证托盘项与 `/restart-dsh`。

希望由 AI 逐步检查并将外部脚本路径交给你确认时，可复制 [README](README.md) 第 1 节的
AI 提示词；AI 会先询问解压目录，并从 GitHub Releases 下载匹配版本。

完整命令、兼容性判断和回滚步骤见 [INSTALL.md](INSTALL.md)。

## 5. 验证

| 项 | 结果 |
|---|---|
| 自动化测试 | 17/17 通过（托盘 9、watchdog 4、命令 4） |
| 环境检查 | `doctor.ps1`：锚点匹配、ASAR integrity disabled、RunAsNode enabled |
| 字节一致性 | `git apply` 重建的 `lib/main.js` 与 `build-patch.mjs` 输出一致 |
| 构建回读 | `lib/main.js` 1,055,837 字节，哈希 `49c03b64…` |
| 归档哈希 | `5b9cfd9d3790ef40dc20f02ba7bbff4409793dc8fce474386aec5f6950d849e8` |
| 部署预检 | `apply-patched-asar.ps1` dry-run 通过（输入/输出哈希匹配） |
| 安装向导 | 自动检测、已打补丁拦截和 DSH 内运行拦截通过；隔离的模拟安装完成环境检查、补丁生成和预检（应用步骤使用测试桩） |
| 锚点兼容 | 模拟未验证 DSH 版本（锚点匹配）时显示提示并继续；版本号不再作为硬门槛 |
| 实机验收 | 0.3.0-rc.3 上 T1/T2 通过：托盘菜单正常；重启后新实例启动、无残留，`last-result.json` 为 `status=ok` |

详细测试与证据见 [docs/03-test-plan.md](docs/03-test-plan.md)。

## 6. 兼容性与限制

- 非官方，不隶属 DeepSeek；使用风险自负；
- 支持 Windows Desktop；兼容性以 `doctor.ps1` 的锚点检查为准，1.1.2 已在 0.3.0-rc.3 上验证；
  其它版本通过检查可尝试使用，但不保证；
- 锚点不匹配或 ASAR integrity 开启时不得强行应用；
- ASAR 完整性、代码签名、企业策略、杀毒或更新可能阻止/覆盖补丁；
- 应用脚本会生成新的 `app.asar.bak-<timestamp>`；应用无法启动时用它回滚；
- DSH 更新会替换 `app.asar` 并删除 watchdog/备份，升级后必须重新生成并应用补丁；
- 重启会中断正在运行的轮次、工具、终端和任务；会话日志持久化，进行中的工作不会保留；
- 不得分发 `app.asar`、备份或 DeepSeek 二进制。

## 7. 校验和

ZIP 的 SHA-256 见附件：

```text
dsh-restart-toolkit-1.1.2.zip.sha256.txt
```

下载后校验：

```powershell
Get-FileHash .\dsh-restart-toolkit-1.1.2.zip -Algorithm SHA256
Get-Content .\dsh-restart-toolkit-1.1.2.zip.sha256.txt
```

## 8. 许可证与声明

工具包采用 MIT 许可证。DeepSeek Harness 采用 MIT 许可证，Copyright (c) 2026 DeepSeek；
Electron/Chromium 组件带有各自许可证。详见 [LICENSE](LICENSE)、[NOTICE.md](NOTICE.md)、
[DISCLAIMER.md](DISCLAIMER.md)。
