# Apply a verified app.asar.patched to the installed DSH desktop shell.
#
# The script NEVER runs by accident: without -Apply it only prints the plan.
# DSH must be fully closed before -Apply; the script aborts if it finds a
# DeepSeek Harness process. It always keeps a timestamped app.asar backup.
#
# Examples:
#   # 1. build a patched copy (does not modify the install)
#   node desktop-shell/patch/repack-asar.mjs "$InstallDir\resources\app.asar" `
#        "$env:TEMP\app.patched.asar" --report "$env:TEMP\report.json"
#
#   # 2. preview
#   powershell -File desktop-shell/patch/apply-patched-asar.ps1 `
#        -InstallDir "D:\Soft\DSH" `
#        -PatchedAsar "$env:TEMP\app.patched.asar" `
#        -Report "$env:TEMP\report.json"
#
#   # 3. apply after closing DSH
#   powershell -File desktop-shell/patch/apply-patched-asar.ps1 ... -Apply
#
#   # 4. roll back
#   powershell -File desktop-shell/patch/apply-patched-asar.ps1 `
#        -InstallDir "D:\Soft\DSH" -Rollback -Backup "...\app.asar.bak-..."
param(
  [Parameter(Mandatory = $true)][string]$InstallDir,
  [string]$PatchedAsar = "",
  [string]$Report = "",
  [string]$SourceAsar = "",
  [string]$Watchdog = "",
  [switch]$Apply,
  [switch]$Rollback,
  [string]$Backup = ""
)

$ErrorActionPreference = "Stop"

function Get-Sha256([string]$Path) {
  return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Assert-File([string]$Path, [string]$What) {
  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    throw "未找到 $What：$Path"
  }
}

$resources = Join-Path $InstallDir "resources"
$liveAsar = Join-Path $resources "app.asar"
Assert-File -Path (Join-Path $InstallDir "DeepSeek Harness.exe") -What "DeepSeek Harness.exe"
Assert-File -Path $liveAsar -What "app.asar"

if ($Rollback) {
  if ([string]::IsNullOrWhiteSpace($Backup)) { throw "-Rollback 需要 -Backup <app.asar.bak-...>" }
  Assert-File -Path $Backup -What "备份归档"
  if (Get-Process -Name "DeepSeek Harness" -ErrorAction SilentlyContinue) {
    throw "DeepSeek Harness 正在运行；回滚前请先完全退出。"
  }
  $staged = "$liveAsar.restore"
  Copy-Item -LiteralPath $Backup -Destination $staged -Force
  $backupHash = Get-Sha256 $Backup
  if ((Get-Sha256 $staged) -ne $backupHash) {
    Remove-Item -LiteralPath $staged -Force -ErrorAction SilentlyContinue
    throw "恢复副本哈希不匹配；未改动当前 app.asar。"
  }
  Move-Item -LiteralPath $staged -Destination $liveAsar -Force
  Write-Host "已从以下备份回滚 app.asar：$Backup" -ForegroundColor Green
  Write-Host "watchdog 文件保留在原位：$(Join-Path $resources 'tray-restart-watchdog.cjs')"
  return
}

Assert-File -Path $PatchedAsar -What "补丁归档"
if (-not $PatchedAsar.EndsWith(".asar", [StringComparison]::OrdinalIgnoreCase)) {
  throw "补丁归档必须以 .asar 结尾：$PatchedAsar"
}
if ($Watchdog -eq "") {
  $Watchdog = Join-Path $PSScriptRoot "..\runtime\tray-restart-watchdog.cjs"
}
Assert-File -Path $Watchdog -What "watchdog 脚本"

$running = @(Get-CimInstance Win32_Process -Filter "Name='DeepSeek Harness.exe'" -ErrorAction SilentlyContinue)
$liveHash = Get-Sha256 $liveAsar
$patchedHash = Get-Sha256 $PatchedAsar

if ($Report -ne "") {
  Assert-File -Path $Report -What "repack 报告"
  $r = Get-Content -LiteralPath $Report -Raw | ConvertFrom-Json
  $sourceHash = $liveHash
  $sourceLabel = $liveAsar
  if ($SourceAsar -ne "") {
    Assert-File -Path $SourceAsar -What "源归档"
    $sourceHash = Get-Sha256 $SourceAsar
    $sourceLabel = $SourceAsar
  }
  if ($r.inputSha256 -ne $sourceHash) {
    throw "repack 报告与源归档不匹配（源 $sourceLabel 哈希 $sourceHash，报告 $($r.inputSha256)）。请从此源重新生成补丁。"
  }
  if ($r.outputSha256 -ne $patchedHash) {
    throw "补丁归档与 repack 报告不匹配（补丁 $patchedHash，报告 $($r.outputSha256)）。"
  }
  Write-Host "报告校验通过：补丁归档由 $sourceLabel 构建。" -ForegroundColor Green
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupPath = Join-Path $resources "app.asar.bak-$stamp"
$watchdogTarget = Join-Path $resources "tray-restart-watchdog.cjs"

Write-Host ""
Write-Host "安装目录    ：$InstallDir"
Write-Host "当前归档    ：$liveAsar"
Write-Host "  SHA-256   ：$liveHash"
Write-Host "补丁归档    ：$PatchedAsar"
Write-Host "  SHA-256   ：$patchedHash"
if ($SourceAsar -ne "") {
  Write-Host "源归档      ：$SourceAsar"
  Write-Host "  SHA-256   ：$(Get-Sha256 $SourceAsar)"
}
Write-Host "watchdog 脚本：$Watchdog"
Write-Host "备份路径    ：$backupPath"
$runningText = if ($running.Count -eq 0) { '否' } else { "是（$($running.Count) 个进程）" }
Write-Host "DSH 运行状态：$runningText"
Write-Host ""

if (-not $Apply) {
  Write-Host "预演完成：未修改任何文件。关闭 DSH 后加 -Apply 重新运行。" -ForegroundColor Yellow
  return
}

if ($running.Count -gt 0) {
  throw "DeepSeek Harness 正在运行；应用前请完全退出（包括托盘图标）。"
}

Copy-Item -LiteralPath $liveAsar -Destination $backupPath -Force
$stagedAsar = "$liveAsar.new"
try {
  # Stage next to the target, verify it, then replace in one move. If the copy
  # is interrupted, the live archive is still the untouched original.
  Copy-Item -LiteralPath $PatchedAsar -Destination $stagedAsar -Force
  $stagedHash = Get-Sha256 $stagedAsar
  if ($stagedHash -ne $patchedHash) {
    throw "暂存副本哈希不匹配（$stagedHash != $patchedHash）"
  }
  Move-Item -LiteralPath $stagedAsar -Destination $liveAsar -Force

  if (Test-Path -LiteralPath $watchdogTarget) {
    Copy-Item -LiteralPath $watchdogTarget -Destination "$watchdogTarget.bak-$stamp" -Force
  }
  Copy-Item -LiteralPath $Watchdog -Destination $watchdogTarget -Force

  $afterHash = Get-Sha256 $liveAsar
  if ($afterHash -ne $patchedHash) {
    throw "复制后哈希不匹配（$afterHash != $patchedHash）"
  }
} catch {
  Remove-Item -LiteralPath $stagedAsar -Force -ErrorAction SilentlyContinue
  Copy-Item -LiteralPath $backupPath -Destination $liveAsar -Force
  throw "应用失败，app.asar 已从 $backupPath 恢复：$_"
}

Write-Host "已应用。" -ForegroundColor Green
Write-Host "  app.asar 备份：$backupPath"
Write-Host "  watchdog 脚本：$watchdogTarget"
Write-Host ""
Write-Host "启动 DeepSeek Harness 后，右键托盘图标，验证「重启 DeepSeek Harness」。"
Write-Host "回滚命令："
Write-Host "  powershell -File `"$PSCommandPath`" -InstallDir `"$InstallDir`" -Rollback -Backup `"$backupPath`""
