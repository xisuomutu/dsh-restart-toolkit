# 变更记录

本文件记录 DSH Restart Toolkit 的所有重要变更。格式基于
[Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，版本号遵循 SemVer。

## [1.1.3] - 2026-12-18

DSH Desktop 0.3.0-rc.4 兼容性验证发布。补丁载荷、托盘逻辑、重启编排和 watchdog 均未改变。

### Changed

- 已验证 DSH 版本从 0.3.0-rc.3 扩展到 0.3.0-rc.4；APPLY 向导的已验证列表同步加入 rc.4。
- 版本号与文档更新到 1.1.3；README AI 提示词改为通用版本，默认读取最新正式 Release，并以
  `VERSION` 和 doctor/锚点检查为准。

### Verification

- 自动化：17/17 通过（托盘 9、watchdog 4、命令 4）。
- 锚点：对 0.3.0-rc.4 原始备份 `app.asar.bak-20261218-145158` 检查通过：11 处锚点匹配、
  ASAR integrity disabled、RunAsNode enabled。
- 构建：`lib/main.js` 1,050,174 → 1,055,837 字节；原始哈希
  `51e29e769a85d4ff5181d9e9d838d981b98f292844ba690da335a8a1733c7b10`，补丁后哈希
  `8d30e14b27331eb702cbc1c430611ad926e8ec305c05795c6fed1988d7633678`。
- 归档：原始 `app.asar` 244,857,701 字节；补丁后归档
  `76d0ede8e013f894394817ee4c2f4ff0571d9b1674733797a55987a9e5499066`。
- 实机：使用 1.1.2 的 `APPLY.cmd` 更新成功并验证；`last-result.json` 为 `status=ok`、
  `residualKilled=[]`。

## [1.1.2] - 2026-12-17

适配 DSH Desktop 0.3.0-rc.3，并改为锚点驱动兼容。rc.3 的 `lib/main.js` 哈希与 rc.2 不同但
锚点未变；本次不修改托盘、重启编排或 watchdog 逻辑。

### Added

- 新增通用安装入口 `APPLY.cmd`（调用 `desktop-shell/patch/apply-wizard.ps1`）：自动查找 DSH
  安装目录，检查 Node.js、补丁锚点和 ASAR 完整性，生成补丁副本并预检，等待退出后应用和重启。
- 向导在 DSH 内置终端中运行时会拒绝执行；已打补丁的安装会停止并提示无需重复安装。

### Changed

- 兼容版本更新为 0.3.0-rc.3；11 处锚点在 rc.3 上重新校验通过。
- 取消 DSH 版本号硬拦截：以 `doctor.ps1` READY、锚点匹配和 ASAR 完整性为门槛；未验证版本
  显示提示后继续，不再要求每个 DSH 版本单独发布工具包。
- 重新生成 `desktop-shell/patch/main.js.patch`；`build-patch.mjs` 逻辑不变。
- `VERSION`、文档和 README AI 提示词更新为 1.1.2；提示词拒绝用 1.1.1 或更早版本顶替。
- 应用与回滚脚本（`apply-after-exit.ps1`、`apply-patched-asar.ps1`）的用户可见提示中文化；
  校验、备份与回滚逻辑不变。

### Verification

- 自动化：17/17 通过（托盘 9、watchdog 4、命令 4）。
- 环境：`doctor.ps1` 在 0.3.0-rc.3 上 `READY`；锚点匹配；ASAR integrity disabled；
  RunAsNode enabled。
- 构建：`lib/main.js` 1,050,174 → 1,055,837 字节；
  `mainPatchedSha256=49c03b64f827f2289d06322d43dfbbf76158f7b95f29e91779a5020628a71323`；
  archive `5b9cfd9d3790ef40dc20f02ba7bbff4409793dc8fce474386aec5f6950d849e8`。
- `git apply` 重建结果与 `build-patch.mjs` 输出字节一致；ASAR 回读与 dry-run 通过。
- 安装向导：自动检测、已打补丁拦截和 DSH 内运行拦截通过；隔离的模拟安装完成环境检查、
  补丁生成和预检（应用步骤使用测试桩）。
- 锚点兼容：模拟未验证 DSH 版本（锚点匹配）时显示提示并继续。
- 实机 T1/T2 通过：托盘菜单正常；重启后新实例启动、无旧进程残留，
  `last-result.json` 为 `status=ok`、`residualKilled=[]`。

## [1.1.1] - 2026-12-15

适配 DSH Desktop 0.3.0-rc.2。rc.2 未改变补丁锚点；本次是兼容性发布，不修改托盘、重启
编排或 watchdog 逻辑。

### Changed

- 兼容版本更新为 0.3.0-rc.2；11 处锚点在 rc.2 上重新校验通过。
- 重新生成 `desktop-shell/patch/main.js.patch`；`build-patch.mjs` 逻辑不变。
- `VERSION`、文档和 README AI 提示词更新为 1.1.1；提示词拒绝用 1.0.0 或 1.1.0 顶替。

### Verification

- 自动化：17/17 通过（托盘 9、watchdog 4、命令 4）。
- 环境：`doctor.ps1` 在 0.3.0-rc.2 上 `READY`；锚点匹配；ASAR integrity disabled；
  RunAsNode enabled。
- 构建：`lib/main.js` 1,050,174 → 1,055,837 字节；
  `mainPatchedSha256=3fe55e5402ff47645bbddcf8edf15d6e625c83e79614ce66796a53f63e24a0df`；
  archive `b24e7a7ca982dda84ad238f42885390d33c77c4b9474a671096a550215453d62`。
- `git apply` 重建结果与 `build-patch.mjs` 输出字节一致；ASAR 回读与 dry-run 通过。
- 实机 T1/T2 通过：托盘菜单正常；重启后新实例启动、无旧进程残留，
  `last-result.json` 为 `status=ok`、`residualKilled=[]`。

## [1.1.0] - 2026-12-14

适配 DSH Desktop 0.3.0-rc.1。1.0.0 的补丁针对 0.2.2-rc.5；0.3.0 将
`DesktopHostProcess` 的构造参数改为 options 对象，旧字段/构造器锚点不再匹配。

### Added

- 0.3.0-rc.1 的 11 处严格锚点：托盘菜单、`restartFromTray()`、Host 消息入口、环境注入、
  Host stderr、启动重试与 close 日志。
- 通过 `options.onRestartRequest` 挂接 `restart-app`，不改变上游构造器签名。
- README 新增“让 AI 帮你安装”提示词：AI 先询问用户指定的解压目录，再从 GitHub Releases
  下载并校验匹配版本的工具包，最后执行安装与验收。

### Changed

- `DSH_DESKTOP_RESTART_IPC=1` 改为写入 Host 的 `environment` options。
- 文档、兼容版本和参考构建值更新到 0.3.0-rc.1 / v4。

### Removed

- 移除 1.0.0 的 `DesktopHostProcess` 字段、构造器参数和构造器赋值三处锚点。

### Verification

- 自动化：17/17 通过（托盘 9、watchdog 4、命令 4）。
- 环境：`doctor.ps1` 在 0.3.0-rc.1 原始包上 `READY`；锚点匹配；ASAR integrity disabled；
  RunAsNode enabled。
- 构建：`lib/main.js` 1,042,548 → 1,048,211 字节；
  `mainPatchedSha256=42776a6fdd70459155a973aedc0cac7d842288946c3f6ffa3a6020fc16cfedde`；
  archive `b6f6063f12ea2c7abc55927a9015434078bd3ba66832ba0ec18b1013e447c3fb`。
- `git apply` 重建结果与 `build-patch.mjs` 输出字节一致；ASAR 回读与 dry-run 通过。
- 实机 T1/T2 通过：托盘菜单正常；点击重启后新实例启动、无旧进程残留，
  `last-result.json` 为 `status=ok`、`residualKilled=[]`。

## [1.0.0] - 2026-11-20

首个公开版本，适用于 DSH Desktop 0.2.2-rc.5（Windows）。

### Added

- 托盘项“重启 DeepSeek Harness” / “Restart DeepSeek Harness”，保留原有打开/退出项。
- `restartFromTray()`：单飞、快照、`app.relaunch()`、`quitWithoutConfirmation()`。
- 独立 watchdog：旧进程退出/新实例启动观测、稳定期校验、超时清理、回执与错误提示。
- 启动加固：欢迎状态 RPC 重试、`startup.log`、`host-stderr.log`、`host-events.log`。
- `doctor.ps1`、`check-compat.mjs`：版本/ASAR/fuse/锚点检查。
- 附加式 `repack-asar.mjs`：不完整重打包，保留其余条目偏移和字节。
- `apply-patched-asar.ps1`：report/source 校验、暂存替换、备份、回滚。
- `apply-after-exit.ps1`：等待 DSH 退出、应用、重启。
- `package-release.ps1`：生成不含 `app.asar` 的发布 ZIP。
- 可选 Cordis bundle：`/restart-dsh`。

### Changed

- 托盘文案从“重启 DSH”改为“重启 DeepSeek Harness”。
- 文档统一为生产级结构：架构、生命周期、测试计划、发布说明；历史事件不再保留独立记录文档。
- 新增文档索引与文档约定。

### Removed

- 删除 `RELEASE.md`：发布流程已由 README、INSTALL、CHANGELOG 覆盖。
- 删除 `docs/04-field-notes.md` 与 `docs/04-troubleshooting.md`：故障排查入口合并到
  INSTALL 与测试计划。

### Fixed

- 修复重启后新实例启动阶段的瞬时 `ECONNRESET` 导致恢复框：增加 3 次重试与 Host 日志。
- 修复 watchdog 强制清理时可能误杀自身/conhost 的问题：按 PID 逐级清理，不使用 `/T`，排除控制台宿主。
- 修复旧进程树残留清理范围：只清理启动前捕获的旧主进程后代，不误杀其他 DSH 实例。

### Security

- 快照不落盘环境变量；日志不记录凭据。
- 不自动提权；权限不足时提示用户手动处理。
- 不修改认证协议、Host 启动参数或插件 Loader。

### Verification

- 自动化：17/17 通过。
- 环境：`doctor.ps1` 在原始 0.2.2-rc.5 包上 `READY`；锚点匹配；ASAR integrity disabled；
  RunAsNode enabled。
- 构建：v3 `lib/main.js` 854,312 字节；
  `mainPatchedSha256=677adcf6047b1842b0684f95175e008fdee02c2d084a9112b08c7df98cbbc1d2`；
  archive `592987efc8e2162b2383f2b09462f1d70b03e217a9014737cf4933f243dce568`。
- 实机验证：v2 启动重试捕获 `ECONNRESET` 后恢复；无新增 crash report；Host `close code=0`。

[1.0.0]: https://github.com/xisuomutu/dsh-restart-toolkit/releases/tag/v1.0.0
[1.1.0]: https://github.com/xisuomutu/dsh-restart-toolkit/releases/tag/v1.1.0
[1.1.1]: https://github.com/xisuomutu/dsh-restart-toolkit/releases/tag/v1.1.1
[1.1.2]: https://github.com/xisuomutu/dsh-restart-toolkit/releases/tag/v1.1.2
[1.1.3]: https://github.com/xisuomutu/dsh-restart-toolkit/releases/tag/v1.1.3
