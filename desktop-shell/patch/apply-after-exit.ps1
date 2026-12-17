# Wait for DSH to exit, apply the patched app.asar, then optionally relaunch DSH.
#
# Run this from an EXTERNAL PowerShell / Windows Terminal, NOT from a DSH
# terminal: quitting DSH would kill a DSH terminal and interrupt the script.
#
# The script preflights the report/patched archive (dry-run), waits for every
# DeepSeek Harness process to exit, applies with the existing apply script, and
# relaunches DSH unless -NoRelaunch is passed.
param(
  [Parameter(Mandatory = $true)][string]$InstallDir,
  [Parameter(Mandatory = $true)][string]$PatchedAsar,
  [string]$Report = "",
  [string]$SourceAsar = "",
  [string]$Watchdog = "",
  [int]$TimeoutSec = 300,
  [switch]$NoRelaunch
)

$ErrorActionPreference = "Stop"
$apply = Join-Path $PSScriptRoot "apply-patched-asar.ps1"
$exe = Join-Path $InstallDir "DeepSeek Harness.exe"

function Get-DshProcessCount {
  return @(Get-CimInstance Win32_Process -Filter "Name='DeepSeek Harness.exe'" -ErrorAction SilentlyContinue).Count
}

if (-not (Test-Path -LiteralPath $apply -PathType Leaf)) { throw "未找到应用脚本：$apply" }
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { throw "未找到 DeepSeek Harness.exe：$exe" }

$common = @(
  "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $apply,
  "-InstallDir", $InstallDir,
  "-PatchedAsar", $PatchedAsar
)
if ($Report -ne "") { $common += @("-Report", $Report) }
if ($SourceAsar -ne "") { $common += @("-SourceAsar", $SourceAsar) }
if ($Watchdog -ne "") { $common += @("-Watchdog", $Watchdog) }

Write-Host "=== 预检（只读预演）===" -ForegroundColor Cyan
& powershell.exe @common
if ($LASTEXITCODE -ne 0) { throw "预检失败，未修改任何文件（退出码 $LASTEXITCODE）" }

$initial = Get-DshProcessCount
Write-Host ""
Write-Host "正在等待 DeepSeek Harness 退出（当前 $initial 个进程）..." -ForegroundColor Yellow
Write-Host "请现在退出 DSH（托盘 → 退出，或关闭所有窗口）。超时：${TimeoutSec} 秒。"
Write-Host "在本脚本提示完成前，请不要再次启动 DSH。"

$deadline = (Get-Date).AddSeconds($TimeoutSec)
while ($true) {
  $running = Get-DshProcessCount
  if ($running -eq 0) { break }
  if ((Get-Date) -gt $deadline) {
    throw "等待 DeepSeek Harness 退出超时；未修改任何文件"
  }
  Start-Sleep -Milliseconds 1000
}

# Let file handles and the single-instance lock settle.
Start-Sleep -Milliseconds 1500
if ((Get-DshProcessCount) -gt 0) {
  throw "等待期间 DeepSeek Harness 被重新启动；未修改任何文件"
}

Write-Host ""
Write-Host "=== 正在应用补丁 ===" -ForegroundColor Cyan
$applyArgs = @($common) + @("-Apply")
& powershell.exe @applyArgs
if ($LASTEXITCODE -ne 0) {
  throw "应用失败（退出码 $LASTEXITCODE）。DSH 已关闭；请手动启动，或使用上方显示的备份路径回滚。"
}

if (-not $NoRelaunch) {
  Write-Host ""
  Write-Host "=== 正在重新启动 DSH ===" -ForegroundColor Cyan
  Start-Process -FilePath $exe -WorkingDirectory $InstallDir
  Write-Host "已启动：$exe" -ForegroundColor Green
}

Write-Host ""
Write-Host "完成。DSH 打开后，右键托盘图标，应能看到「重启 DeepSeek Harness」。" -ForegroundColor Green
Write-Host "回滚用的备份路径见上方应用步骤的输出（app.asar.bak-<时间戳>）。"
