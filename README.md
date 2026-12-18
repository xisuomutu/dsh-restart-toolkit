# DSH Restart Toolkit

**面向 DeepSeek Harness Desktop 的非官方 Windows 补丁工具包，为托盘添加“重启 DeepSeek Harness”。**

| 项 | 值 |
|---|---|
| 工具包版本 | 1.1.3 |
| 补丁版本 | v4 |
| 已验证 DSH | DeepSeek Harness Desktop 0.3.0-rc.3、0.3.0-rc.4（其它版本以 `doctor.ps1` 锚点检查为准） |
| 平台 | Windows 10/11 |
| 许可证 | MIT |

> 本项目不是 DSH 官方项目，也不隶属、背书或赞助于 DeepSeek。托盘属于 Electron 桌面壳，
> 工具包通过修改本地 `app.asar` 实现，必须按安装指南在本地生成补丁。

> **最简安装**：在 DSH 运行时，从资源管理器双击工具包根目录的 `APPLY.cmd`。向导会自动查找
> DSH 安装目录，检查 Node.js、补丁锚点和 ASAR 完整性，并显示 DSH 版本，在临时目录生成补丁并预检，
> 然后等待你从托盘退出 DSH 后应用并重启。需要 Windows 10/11 与 Node.js 20+；不要在 DSH
> 内置终端中运行。已打过补丁的安装会被识别，并提示无需重复安装。

## 1. 让 AI 帮你安装（复制提示词）

> 如果根目录的 `APPLY.cmd` 可以直接使用，可以跳过本节；下面的提示词用于需要 AI 逐步检查
> 环境、处理特殊安装或生成外部应用脚本的场景。

如果不想手动执行安装步骤，可以把下面整段提示词复制给能访问本机文件、网络并运行
PowerShell / Node 的 AI。AI 会先检查兼容性、按需下载最新正式版工具包、生成补丁并预检；
在替换 `app.asar` 前，它会停下来，要求你从 DSH 外部的终端运行应用脚本，因为 DSH 退出会
关闭它自己的终端。

> 使用前把 `<工具包目录>` 和 `<DSH安装目录>` 换成实际路径；工具包目录可留空，AI 会先询问
> 你指定的解压目录，然后才下载。下载只允许使用本项目的 GitHub Releases。下面的提示词不写死
> 工具包或 DSH 版本：默认使用最新正式 Release，实际兼容性以解压后的 `doctor.ps1` 检查为准。

```text
你是 Windows 上的 DSH Restart Toolkit 安装助手。请使用本工具包为 DeepSeek Harness Desktop 的托盘菜单增加“重启 DeepSeek Harness”，并在应用后完成验收。

工具包目录：<工具包目录>（由我指定；为空时先问我，不要自行选择）
DSH 安装目录：<DSH安装目录>（包含 DeepSeek Harness.exe 与 resources\app.asar）
兼容性判断：由 doctor.ps1 的补丁锚点、Electron fuse（ASAR integrity）检查决定，不以 DSH 版本号硬性拦截。
如果我提供了本地工具包 ZIP 或已解压目录，优先使用本地版本，不要联网下载。

工具包下载（仅当本机没有工具包时）：
- 仅允许从 https://github.com/xisuomutu/dsh-restart-toolkit 的 GitHub Releases 下载。
- 默认使用该仓库标记为 Latest 的最新正式 Release；如果我明确指定了版本或本地包，则使用我指定的版本/包。
- 下载或解压前，先停下来问我：“请指定工具包解压目录（固定、可写，不能是 %TEMP%）”。
  必须由我给出路径后才能继续；我没有回答或路径不可写时停止，
  不得自行选择、猜测目录，也不得改到其它位置。
- 如果指定目录已存在且非空，先停下来问我是否覆盖或换目录，不要直接覆盖。
- 从最新正式 Release 的 tag（如 vX.Y.Z）确定版本号，只下载资产
  dsh-restart-toolkit-<版本>.zip 和 dsh-restart-toolkit-<版本>.zip.sha256.txt。
  不得下载 GitHub 自动生成的 Source code ZIP，也不得自行下载其它文件、依赖、插件或安装包。
- 如果找不到正式 Release、缺少上述 ZIP/校验文件或无法确定版本，停止并询问我；
  不要自动改用旧版本或其它来源。
- 先校验 SHA-256，必须与 .sha256.txt 一致；不一致立即删除并停止。
- 校验通过后，只解压到我指定的目录。
- 如果我提供的是本地 ZIP，也同样先问我解压目录，不要自行决定。

硬性约束：
1. 只使用本机已有依赖（Node/PowerShell）；缺依赖时停止，不要下载或安装。
2. 不修改工具包源码或文档；生成物放到临时目录。
3. 不安装可选的 /restart-dsh 插件，除非我另外明确要求。
4. 不在 DSH 内置终端执行 -Apply 或 apply-after-exit.ps1；DSH 退出会终止该终端。
   替换 app.asar 必须在 DSH 完全退出后，由外部 PowerShell/CMD 执行。
5. doctor.ps1 不 READY、锚点检查失败、ASAR integrity 开启时，停止并报告；不得强行应用。
   如果 DSH 版本不在当前 README 的已验证列表中，只记录并提示，不因此停止；最终以锚点检查为准。
6. 修改 app.asar 前必须有备份；不得删除 app.asar.bak-*。

执行步骤：
1. 检查工具包目录：若不存在，先按“工具包下载”向我征得指定的解压目录，再下载/解压；
   不要自行选择路径。读取解压目录的 VERSION，并确认它与下载 Release 的版本或我提供的 ZIP 版本一致；
   不一致或无法确认时停止并问我，不要混用。
2. 读取工具包的 README.md 和 INSTALL.md；确认 Windows、Node/PowerShell 可用，记录 DSH 版本
   是否在 README 的已验证列表中（仅作提示）。如果路径不对，先在本机查找 DeepSeek Harness.exe 并向我确认。
   以下命令默认在工具包目录内执行；如果不改工作目录，请把相对路径换成绝对路径。
3. 运行：
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File doctor.ps1 -InstallDir "<DSH安装目录>"
   记录 DSH 版本、app.asar SHA-256、fuses、是否已打补丁；确认输出 READY。
4. 在临时目录生成补丁副本（不要改安装目录）：
   node desktop-shell\patch\repack-asar.mjs "<DSH安装目录>\resources\app.asar" "<临时目录>\app.patched.asar" --report "<临时目录>\report.json"
   如果 doctor 显示已打补丁，改用原始 app.asar.bak-<时间戳> 作为输入，
   并在后续预检和应用时加 -SourceAsar。
5. 运行预检（不要加 -Apply）：
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop-shell\patch\apply-patched-asar.ps1 -InstallDir "<DSH安装目录>" -PatchedAsar "<临时目录>\app.patched.asar" -Report "<临时目录>\report.json"
   确认出现“报告校验通过”和“预演完成”，并记录备份路径。
6. 在临时目录准备一个外部 APPLY.cmd（或 .ps1），调用：
   desktop-shell\patch\apply-after-exit.ps1
   参数包括 -InstallDir、-PatchedAsar、-Report、
   -Watchdog desktop-shell\runtime\tray-restart-watchdog.cjs、-TimeoutSec 900。
   脚本必须在所有 DeepSeek Harness.exe 退出后依次执行：
   备份 app.asar → 替换 → 复制 watchdog → 重启 DSH。
7. 先停下来，把外部脚本路径和我需要执行的命令告诉我，等我确认；不要从 DSH 内部启动它。
8. 应用后检查 %APPDATA%\@deepseek-ai\dsh-desktop\tray-restart\ 下的
   restart.log、last-result.json、host-events.log，确认 status=ok、residualKilled 为空；
   让我右键托盘验证“重启 DeepSeek Harness”。
9. 若失败，停止，不重复强推；给出回滚命令：
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop-shell\patch\apply-patched-asar.ps1 -InstallDir "<DSH安装目录>" -Rollback -Backup "<备份路径>"

最终输出：工具包来源/版本、DSH 版本、补丁/归档哈希、备份路径、dry-run 结果、
应用结果、验收结果、回滚命令。每一步执行前说明目的；遇到不确定路径或版本时先问我。
如果你没有终端执行权限，不要假装执行；请逐步给出可复制命令、预期输出和检查点。
```

> 如果 AI 运行在 DSH 内部，应用补丁后 DSH 会重启、当前会话中断；重新打开后把
> `restart.log` / `last-result.json` 发给 AI 继续验收即可。

## 2. 概述

DSH Restart Toolkit 提供一套可验证、可回滚的桌面壳补丁，用于在 DSH 原生托盘菜单中增加
“重启 DeepSeek Harness”。重启过程复用桌面壳自身的 `app.relaunch()` 与
`quitWithoutConfirmation()` 退出链，不绕过 Host 和插件的清理逻辑。

工具包包含：

- 桌面壳补丁（托盘项、重启编排、受控 IPC、启动重试、Host 日志）；
- 独立 watchdog（观察退出/启动、超时清理、回执和错误提示）；
- 附加式 ASAR 补丁器（不重打包全部文件）；
- 通用 `APPLY.cmd` 安装向导（自动查找 DSH、检查环境、生成补丁并等待退出后应用）；
- 安装、预检、应用、回滚和发布脚本；
- 可选的 `/restart-dsh` Cordis bundle。

## 3. 功能

| 功能 | 说明 |
|---|---|
| 托盘重启 | 在原生托盘菜单中新增“重启 DeepSeek Harness”，保留原“打开/退出”项 |
| 完整退出 | `finishQuit()` → `backend.close()` → `DesktopHostProcess.stop()`，10s / 5s / 5s 逐级升级 |
| 同参重启 | `app.relaunch()` 使用当前可执行文件和 argv；watchdog 在必要时按快照兜底 |
| watchdog | 等待旧进程退出、校验新实例、稳定期检查；超时按 PID 清理旧树，不使用 `/T` |
| 启动加固 | 对欢迎状态 RPC 的瞬时 `ECONNRESET` 重试 3 次，并写 Host 日志 |
| 预检 | `doctor.ps1` / `check-compat.mjs` 检查版本、ASAR、Electron fuse 和补丁锚点 |
| 安全部署 | report/source 校验、暂存替换、自动备份、失败回滚 |
| 一键安装 | 根目录 `APPLY.cmd` 自动检查环境、生成补丁、预检，并在 DSH 退出后应用 |
| 可选命令 | `/restart-dsh` 通过桌面壳 `restart-app` IPC 触发同一重启路径 |

## 4. 系统要求

| 项 | 要求 |
|---|---|
| 操作系统 | Windows 10/11 |
| DSH | DeepSeek Harness **Desktop**（已验证 0.3.0-rc.3、0.3.0-rc.4；其它版本以锚点检查为准） |
| Node.js | 20+，`PATH` 中可执行 `node`（构建/校验需要） |
| PowerShell | 5.1（Windows 自带） |
| 权限 | 安装目录可写；位于 `Program Files` 时需要管理员 |
| 终端 | 应用步骤必须从 DSH 之外的 PowerShell / Windows Terminal 运行 |

## 5. 下载

从 GitHub Releases 下载最新工具包与校验文件：

- <https://github.com/xisuomutu/dsh-restart-toolkit/releases>
- 附件：`dsh-restart-toolkit-<version>.zip` 与 `.zip.sha256.txt`

ZIP **不包含** `app.asar`、`app.asar.bak-*`、日志、`node_modules` 或 DeepSeek 二进制；
补丁必须用本地安装生成。

## 6. 快速开始

完整步骤、兼容性判断和回滚见 [INSTALL.md](INSTALL.md)。

如果直接使用根目录的 `APPLY.cmd`，它会自动执行下面步骤；以下命令用于手动分步执行或排查。

```powershell
# 1. 环境检查（只读）
powershell -File .\doctor.ps1 -InstallDir "<DSH_INSTALL>"

# 2. 从本地 app.asar 生成补丁副本（只读）
New-Item -ItemType Directory -Force -Path "$env:TEMP\dsh-local" | Out-Null
node .\desktop-shell\patch\repack-asar.mjs `
  "<DSH_INSTALL>\resources\app.asar" `
  "$env:TEMP\dsh-local\app.patched.asar" `
  --report "$env:TEMP\dsh-local\report.json"

# 3. 预检（不写文件）
powershell -File .\desktop-shell\patch\apply-patched-asar.ps1 `
  -InstallDir "<DSH_INSTALL>" `
  -PatchedAsar "$env:TEMP\dsh-local\app.patched.asar" `
  -Report "$env:TEMP\dsh-local\report.json"

# 4. 应用并重启（在 DSH 之外的 PowerShell 中运行）
powershell -File .\desktop-shell\patch\apply-after-exit.ps1 `
  -InstallDir "<DSH_INSTALL>" `
  -PatchedAsar "$env:TEMP\dsh-local\app.patched.asar" `
  -Report "$env:TEMP\dsh-local\report.json"
```

如果目标安装已经打过补丁，必须使用原始 `resources\app.asar.bak-<时间戳>` 作为构建输入，
并在应用步骤加 `-SourceAsar`；详见 [INSTALL.md](INSTALL.md)。

## 7. 架构

托盘由桌面壳主进程的 `DesktopTray` 创建，Cordis 插件运行在 Host 子进程，二者之间没有托盘
扩展点。因此：

- **必须**由桌面壳补丁新增菜单项并执行重启；
- watchdog 只做桌面壳退出后的进程观测，不负责 UI/应用层 readiness；
- 可选 bundle 只复用壳的 `restart-app` IPC，不直接杀进程。

```text
Desktop shell (Electron main)
├─ DesktopTray          + 重启菜单项
├─ restartFromTray()    → snapshot → watchdog → app.relaunch() → quitWithoutConfirmation()
└─ restart-app IPC      ← optional /restart-dsh bundle
        │
        ▼
finishQuit → backend.close → DesktopHostProcess.stop (10s/5s/5s)
        │
        ▼
watchdog: old exit → new instance → settle → cleanup → receipt
```

详细设计见 [docs/01-architecture.md](docs/01-architecture.md) 与
[desktop-shell/README.md](desktop-shell/README.md)。

## 8. 仓库结构

```text
APPLY.cmd                  通用安装向导（双击；自动查找 DSH 并应用）
desktop-shell/             桌面壳补丁、watchdog、构建/部署脚本、测试
plugin/dsh-restart-command 可选 Cordis bundle：/restart-dsh
docs/                      架构、生命周期、测试计划
tests/                     测试运行器与 ASAR 可复现验证
doctor.ps1                 环境/版本/ASAR/fuse/锚点检查
package-release.ps1        生成不含 app.asar 的发布 ZIP
INSTALL.md                 安装、升级、回滚
RELEASE_NOTES.md           当前版本发布说明
CHANGELOG.md               变更记录
LICENSE / NOTICE.md / DISCLAIMER.md
```

## 9. 验证

参考环境（Windows 11、DSH Desktop 0.3.0-rc.3、0.3.0-rc.4）执行结果：

| 项 | 结果 |
|---|---|
| 自动化测试 | 17/17 通过（托盘 9、watchdog 4、命令 4） |
| 环境/兼容性 | 0.3.0-rc.4 原始备份：11 处锚点匹配、ASAR integrity disabled、RunAsNode enabled |
| 锚点兼容 | 版本号不再作为硬门槛；模拟未验证 DSH 版本且锚点匹配时给出提示并继续 |
| 安装向导 | 自动检测、已打补丁拦截、DSH 内运行拦截通过；隔离的模拟安装完成检查、生成与预检 |
| ASAR 回读 | 0.3.0-rc.4 补丁后 `lib/main.js` 1,055,837 字节，哈希 `8d30e14b…` |
| 归档哈希 | v4 补丁后的 0.3.0-rc.4 归档 `76d0ede8e013f894394817ee4c2f4ff0571d9b1674733797a55987a9e5499066` |
| 实机验收 | 0.3.0-rc.3 上 T1/T2 通过；0.3.0-rc.4 上通过 APPLY.cmd 更新并验证通过，`last-result.json` 为 `status=ok` |

测试方法与证据见 [docs/03-test-plan.md](docs/03-test-plan.md)。

## 10. 安全与限制

- **非官方**：修改 `app.asar` 不是受支持的扩展方式；使用风险自负。
- **兼容判定**：以 `doctor.ps1` 的锚点检查与 ASAR integrity 状态为准；1.1.3 已在
  0.3.0-rc.3、0.3.0-rc.4 验证，其它通过检查的版本可尝试使用，但不保证。升级后必须重新运行
  `doctor.ps1`，锚点不匹配不得应用。
- **完整性/签名**：ASAR integrity、Authenticode、企业策略、EDR/杀毒可能阻止修改后的归档。
- **更新覆盖**：桌面壳升级会覆盖补丁；更新器还会删除 watchdog 与备份，需重新生成并应用。
- **数据**：重启会中断正在运行的回合、工具、终端和后台任务；会话日志持久化，进行中的工作不会保留。
- **分发**：不得分发 `app.asar`、备份或 DeepSeek 二进制；不得使用 DeepSeek 名称/Logo/签名冒充官方。

## 11. 文档

| 文档 | 内容 |
|---|---|
| [INSTALL.md](INSTALL.md) | 安装、升级、回滚 |
| [docs/README.md](docs/README.md) | 文档索引与约定 |
| [docs/01-architecture.md](docs/01-architecture.md) | 架构与设计决策 |
| [docs/02-process-lifecycle.md](docs/02-process-lifecycle.md) | 重启时序、watchdog、超时与日志 |
| [docs/03-test-plan.md](docs/03-test-plan.md) | 测试计划与验收矩阵 |
| [RELEASE_NOTES.md](RELEASE_NOTES.md) | 当前版本发布说明 |
| [CHANGELOG.md](CHANGELOG.md) | 变更记录 |

## 12. 许可证

工具包采用 MIT 许可证，见 [LICENSE](LICENSE)。DeepSeek Harness 采用 MIT 许可证，
Copyright (c) 2026 DeepSeek；Electron/Chromium 组件带有各自许可证。第三方声明与使用限制见
[NOTICE.md](NOTICE.md) 和 [DISCLAIMER.md](DISCLAIMER.md)。
