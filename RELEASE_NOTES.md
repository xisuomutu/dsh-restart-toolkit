# DSH Restart Toolkit 1.1.3

> 发布日期：2026-12-18  
> 适用平台：Windows 10/11  
> 已验证 DSH：DeepSeek Harness Desktop 0.3.0-rc.3、0.3.0-rc.4（其它版本以锚点检查为准）  
> 许可：MIT

## 1. 概述

**非官方 Windows 补丁工具包**，为 DSH Desktop 的原生托盘菜单添加“重启 DeepSeek Harness”，
并执行一次完整、可验证的桌面重启。

1.1.3 是 DSH Desktop 0.3.0-rc.4 的兼容性验证发布，不修改补丁逻辑。1.1.2 引入的锚点兼容策略
已在 0.3.0-rc.4 上实际更新并验证通过；本版把 rc.4 加入已验证列表，并同步更新文档和 APPLY
向导的已验证版本提示。

已经使用 1.1.2 的 `APPLY.cmd` 成功更新到 0.3.0-rc.4 的安装不需要重新打补丁；1.1.3 的补丁
载荷与 1.1.2 相同。托盘、重启编排、watchdog 和补丁锚点均未改变。

1.1.2 继续是首个采用锚点驱动兼容策略的版本；1.1.1 及更早版本仍按各自验证过的 DSH 版本使用。

## 2. 主要变更

### 2.1 0.3.0-rc.4 验证

- 11 处锚点在 0.3.0-rc.4 上全部匹配；`check-compat.mjs` / `check-patch.mjs` 通过；
- 0.3.0-rc.4 原始 `lib/main.js`：1,050,174 字节，SHA-256
  `51e29e769a85d4ff5181d9e9d838d981b98f292844ba690da335a8a1733c7b10`；
- 补丁后 `lib/main.js`：1,055,837 字节，SHA-256
  `8d30e14b27331eb702cbc1c430611ad926e8ec305c05795c6fed1988d7633678`；
- 原始 `app.asar`：244,857,701 字节，SHA-256
  `715c9f5238f0a22f374506f3c529efb6f5085119703e8a7acc47e1982f58f80e`；
- 补丁后 `app.asar`：245,913,538 字节，SHA-256
  `76d0ede8e013f894394817ee4c2f4ff0571d9b1674733797a55987a9e5499066`；
- ASAR integrity disabled，RunAsNode enabled。

### 2.2 已验证列表与锚点兼容

- APPLY 向导的已验证版本列表更新为 `0.3.0-rc.3`、`0.3.0-rc.4`；
- 兼容性仍由 `doctor.ps1` 的锚点检查、ASAR integrity 状态等决定；版本号不在列表时只显示
  未验证提示，锚点匹配仍可继续；
- 继续适用于 Windows 桌面版 DSH；其它版本/构建通过锚点检查可尝试使用，但不保证。

### 2.3 保留能力

- 通用 `APPLY.cmd` 安装向导：单入口完成环境检查、补丁生成、预检、等待退出后应用和重启；
- 锚点驱动兼容：不再按 DSH 版本号硬拦截；
- 托盘项 `重启 DeepSeek Harness` / `Restart DeepSeek Harness`，复用完整退出和 `app.relaunch()`；
- watchdog、启动重试、Host 日志、备份与回滚；
- 可选 Cordis bundle `/restart-dsh`；
- 用户可见的应用/回滚提示为中文。

### 2.4 文档与版本

- `VERSION`、README、INSTALL、架构/测试文档、NOTICE、DISCLAIMER 更新为 1.1.3；
- README 的 AI 安装提示词改为通用版本：不写死工具包或 DSH 版本，默认读取最新正式 Release，
  以 `VERSION` 和 doctor/锚点检查为准，并记录 0.3.0-rc.4 验证结果；
- CHANGELOG 增加 1.1.3 条目，历史 1.1.2 说明保留。

## 3. 系统要求

| 项 | 要求 |
|---|---|
| 操作系统 | Windows 10/11 |
| DSH | DeepSeek Harness Desktop（已验证 0.3.0-rc.3、0.3.0-rc.4；其它版本以锚点检查为准） |
| Node.js | 20+，`PATH` 中可执行 |
| PowerShell | 5.1 |
| 终端 | 应用步骤从 DSH 之外的 PowerShell / Windows Terminal 运行 |

## 4. 安装

最简方式：在 DSH 运行时从资源管理器中双击根目录的 `APPLY.cmd`；它会自动检查环境、生成
补丁并预检，等待你退出 DSH 后应用与重启。手动步骤如下：

1. 下载 `dsh-restart-toolkit-1.1.3.zip` 与 `.sha256.txt`；
2. 解压到固定目录；
3. 运行 `doctor.ps1`，确认锚点匹配、ASAR integrity disabled；
4. 从本机 DSH 的 `resources\app.asar` 生成补丁；
5. dry-run；
6. 应用并重启；
7. 验证托盘项与 `/restart-dsh`。

如果本机已经使用 1.1.2 成功应用补丁，重新运行 `APPLY.cmd` 会检测到“已打补丁”并停止，不会
重复覆盖。

希望由 AI 逐步检查并将外部脚本路径交给你确认时，可复制 [README](README.md) 第 1 节的
AI 提示词；AI 会先询问解压目录，并从 GitHub Releases 下载最新正式版本。

完整命令、兼容性判断和回滚步骤见 [INSTALL.md](INSTALL.md)。

## 5. 验证

| 项 | 结果 |
|---|---|
| 自动化测试 | 17/17 通过（托盘 9、watchdog 4、命令 4） |
| 0.3.0-rc.4 锚点 | 11 处锚点匹配；ASAR integrity disabled；RunAsNode enabled |
| 0.3.0-rc.4 构建 | `lib/main.js` 1,055,837 字节，哈希 `8d30e14b…` |
| 0.3.0-rc.4 归档哈希 | `76d0ede8e013f894394817ee4c2f4ff0571d9b1674733797a55987a9e5499066` |
| 0.3.0-rc.4 实机更新 | 使用 1.1.2 的 `APPLY.cmd` 更新成功并验证通过 |
| 0.3.0-rc.4 重启日志 | `last-result.json` 为 `status=ok`、`residualKilled=[]` |
| 0.3.0-rc.3 历史实机 | 1.1.2 上 T1/T2 通过；托盘菜单与重启正常 |

详细测试与证据见 [docs/03-test-plan.md](docs/03-test-plan.md)。

## 6. 兼容性与限制

- 非官方，不隶属 DeepSeek；使用风险自负；
- 支持 Windows Desktop；兼容性以 `doctor.ps1` 的锚点检查为准，1.1.3 已在 0.3.0-rc.3 和
  0.3.0-rc.4 上验证；其它版本通过检查可尝试使用，但不保证；
- 锚点匹配只保证补丁插入位置与结构；不能证明相邻行为没有变化；
- 锚点不匹配或 ASAR integrity 开启时不得强行应用；
- ASAR 完整性、代码签名、企业策略、杀毒或更新可能阻止/覆盖补丁；
- DSH 更新会替换 `app.asar` 并删除 watchdog/备份，升级后必须重新生成并应用补丁；
- 重启会中断正在运行的轮次、工具、终端和任务；会话日志持久化，进行中的工作不会保留；
- 不得分发 `app.asar`、备份或 DeepSeek 二进制。

## 7. 校验和

ZIP 的 SHA-256 见附件：

```text
dsh-restart-toolkit-1.1.3.zip.sha256.txt
```

下载后校验：

```powershell
Get-FileHash .\dsh-restart-toolkit-1.1.3.zip -Algorithm SHA256
Get-Content .\dsh-restart-toolkit-1.1.3.zip.sha256.txt
```

## 8. 许可证与声明

工具包采用 MIT 许可证。DeepSeek Harness 采用 MIT 许可证，Copyright (c) 2026 DeepSeek；
Electron/Chromium 组件带有各自许可证。详见 [LICENSE](LICENSE)、[NOTICE.md](NOTICE.md)、
[DISCLAIMER.md](DISCLAIMER.md)。
