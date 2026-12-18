# DSH Restart Toolkit generic installation wizard.
#
# Launched by the root APPLY.cmd. It locates the installed DSH Desktop,
# validates compatibility, builds a patched app.asar copy in a temp directory,
# and hands off to apply-after-exit.ps1, which preflights and waits for DSH to
# exit before applying the patch and relaunching DSH.
#
# This wizard must run outside DSH: quitting DSH kills processes attached to a
# DSH terminal. The process-ancestry check below rejects that case when the
# ancestry is visible.

param(
  [Parameter(Position = 0)][string]$InstallDir = ""
)

$ErrorActionPreference = "Stop"
$script:Waited = $false
$toolkitRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$toolkitVersion = (Get-Content -LiteralPath (Join-Path $toolkitRoot "VERSION") -Raw).Trim()
# DSH versions validated when this toolkit release was prepared. Other
# versions are still accepted when doctor reports matching patch anchors.
$verifiedDshVersions = @("0.3.0-rc.3", "0.3.0-rc.4")

function Wait-Close {
  if ($script:Waited) { return }
  $script:Waited = $true
  Write-Host ""
  try { [void](Read-Host "按 Enter 键关闭窗口") } catch {}
}

function Stop-Wizard {
  param(
    [Parameter(Mandatory = $true)][string]$Message,
    [switch]$Success
  )
  Write-Host ""
  if ($Success) { Write-Host $Message -ForegroundColor Green }
  else { Write-Host $Message -ForegroundColor Red }
  Wait-Close
  if ($Success) { exit 0 } else { exit 1 }
}

function Normalize-Path {
  param([string]$Value)
  if ([string]::IsNullOrWhiteSpace($Value)) { return "" }
  $path = $Value.Trim().Trim('"')
  try { $path = [IO.Path]::GetFullPath($path) } catch {}
  if ($path.Length -gt 3) { $path = $path.TrimEnd('\') }
  return $path
}

function Test-InstallDir {
  param([string]$Dir)
  if ([string]::IsNullOrWhiteSpace($Dir)) { return $false }
  try {
    return ((Test-Path -LiteralPath (Join-Path $Dir "DeepSeek Harness.exe") -PathType Leaf) -and
            (Test-Path -LiteralPath (Join-Path $Dir "resources\app.asar") -PathType Leaf))
  } catch {
    return $false
  }
}

function Add-InstallCandidate {
  param(
    [System.Collections.Generic.List[string]]$List,
    [hashtable]$Seen,
    [string]$Dir
  )
  $normalized = Normalize-Path $Dir
  if (-not (Test-InstallDir $normalized)) { return }
  $key = $normalized.ToLowerInvariant()
  if (-not $Seen.ContainsKey($key)) {
    $Seen[$key] = $true
    [void]$List.Add($normalized)
  }
}

function Get-InstallCandidates {
  $list = New-Object System.Collections.Generic.List[string]
  $seen = @{}

  try {
    Get-CimInstance Win32_Process -Filter "Name='DeepSeek Harness.exe'" -ErrorAction SilentlyContinue |
      Where-Object { $_.ExecutablePath } |
      ForEach-Object { Add-InstallCandidate -List $list -Seen $seen -Dir (Split-Path -Parent $_.ExecutablePath) }
  } catch {}

  $registryRoots = @(
    "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*"
  )
  foreach ($registryRoot in $registryRoots) {
    try {
      Get-ItemProperty -Path $registryRoot -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -eq "DeepSeek Harness" -or $_.DisplayName -like "DeepSeek Harness*" } |
        ForEach-Object {
          if ($_.InstallLocation) {
            Add-InstallCandidate -List $list -Seen $seen -Dir $_.InstallLocation
          }
          if ($_.DisplayIcon) {
            $icon = $_.DisplayIcon -replace ',\d+$', ''
            $icon = $icon.Trim().Trim('"')
            if ($icon -like '*.exe') {
              Add-InstallCandidate -List $list -Seen $seen -Dir (Split-Path -Parent $icon)
            }
          }
        }
    } catch {}
  }

  $commonPaths = @()
  if ($env:ProgramFiles) { $commonPaths += (Join-Path $env:ProgramFiles "DeepSeek Harness") }
  if (${env:ProgramFiles(x86)}) { $commonPaths += (Join-Path ${env:ProgramFiles(x86)} "DeepSeek Harness") }
  if ($env:LOCALAPPDATA) { $commonPaths += (Join-Path $env:LOCALAPPDATA "Programs\DeepSeek Harness") }
  foreach ($common in $commonPaths) {
    Add-InstallCandidate -List $list -Seen $seen -Dir $common
  }

  return $list
}

function Select-InstallDir {
  param([string]$Requested)

  if (-not [string]::IsNullOrWhiteSpace($Requested)) {
    $requestedPath = Normalize-Path $Requested
    if (-not (Test-InstallDir $requestedPath)) {
      Stop-Wizard "指定的目录不是有效的 DSH 安装目录：$requestedPath`n该目录必须包含 DeepSeek Harness.exe 和 resources\app.asar。"
    }
    Write-Host "使用指定的 DSH 安装目录：$requestedPath"
    return $requestedPath
  }

  $candidates = @(Get-InstallCandidates)
  if ($candidates.Count -eq 1) {
    Write-Host "已自动检测到 DSH 安装目录：$($candidates[0])"
    return $candidates[0]
  }

  if ($candidates.Count -gt 1) {
    Write-Host "检测到多个 DSH 安装目录："
    for ($i = 0; $i -lt $candidates.Count; $i++) {
      Write-Host "  [$($i + 1)] $($candidates[$i])"
    }
    while ($true) {
      $raw = Read-Host "请输入序号（1-$($candidates.Count)）或完整安装目录"
      if ($null -eq $raw) { Stop-Wizard "未收到输入，已取消。" }
      $answer = $raw.Trim()
      if ([string]::IsNullOrWhiteSpace($answer)) { continue }
      $number = 0
      if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $candidates.Count) {
        return $candidates[$number - 1]
      }
      $path = Normalize-Path $answer
      if (Test-InstallDir $path) { return $path }
      Write-Host "路径无效，请重试。" -ForegroundColor Red
    }
  }

  while ($true) {
    Write-Host ""
    Write-Host "未自动检测到 DSH 安装目录。" -ForegroundColor Yellow
    $raw = Read-Host "请输入 DSH 安装目录（包含 DeepSeek Harness.exe；可直接把文件夹拖入此窗口后按 Enter）"
    if ($null -eq $raw) { Stop-Wizard "未收到输入，已取消。" }
    $answer = $raw.Trim()
    if ([string]::IsNullOrWhiteSpace($answer)) { continue }
    $path = Normalize-Path $answer
    if (Test-InstallDir $path) { return $path }
    Write-Host "路径无效，请重试。" -ForegroundColor Red
  }
}

function Test-RunsInsideDsh {
  $currentPid = $PID
  for ($i = 0; $i -lt 16; $i++) {
    $process = Get-CimInstance Win32_Process -Filter "ProcessId=$currentPid" -ErrorAction SilentlyContinue
    if ($null -eq $process) { return $false }
    if ($process.Name -eq "DeepSeek Harness.exe") { return $true }
    if ($process.ParentProcessId -eq 0 -or $process.ParentProcessId -eq $currentPid) { return $false }
    $currentPid = [int]$process.ParentProcessId
  }
  return $false
}

function Invoke-DoctorJson {
  param([string]$DoctorPath, [string]$Dir)
  $previousPreference = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  try {
    $doctorText = (& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $DoctorPath -InstallDir $Dir -Json 2>$null | Out-String).Trim()
    $doctorExit = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $previousPreference
  }
  if ([string]::IsNullOrWhiteSpace($doctorText)) { return $null }
  $jsonStart = $doctorText.IndexOf("{")
  $jsonEnd = $doctorText.LastIndexOf("}")
  if ($jsonStart -lt 0 -or $jsonEnd -lt $jsonStart) { return $null }
  try {
    $doctorResult = $doctorText.Substring($jsonStart, $jsonEnd - $jsonStart + 1) | ConvertFrom-Json
  } catch {
    return $null
  }
  return [pscustomobject]@{ Data = $doctorResult; ExitCode = $doctorExit }
}

try {
  try { $Host.UI.RawUI.WindowTitle = "DSH Restart Toolkit $toolkitVersion 安装向导" } catch {}

  Write-Host "=== DSH Restart Toolkit $toolkitVersion 安装向导 ===" -ForegroundColor Cyan
  Write-Host "本向导会为 DSH Desktop 添加托盘菜单项「重启 DeepSeek Harness」。"
  Write-Host "需要 Windows 10/11、Node.js 20+ 和已安装的 DSH Desktop。"
  Write-Host "应用过程中需要你从托盘退出 DSH，脚本会自动应用补丁并重新启动 DSH。"
  Write-Host "退出 DSH 会中断正在运行的回合、终端和后台任务；请先保存好工作。"
  Write-Host "请保持本窗口打开；本向导不会下载任何内容。"
  Write-Host ""

  if ($env:OS -ne "Windows_NT") {
    Stop-Wizard "本工具包只支持 Windows 10/11。"
  }
  if (Test-RunsInsideDsh) {
    Stop-Wizard "检测到本窗口运行在 DSH 内部的终端里。`nDSH 退出会同时结束安装进程，因此不能在这里完成安装。`n`n请关闭此窗口，在资源管理器中打开工具包目录并双击 APPLY.cmd。"
  }

  $installDir = Select-InstallDir -Requested $InstallDir
  $resources = Join-Path $installDir "resources"
  $asar = Join-Path $resources "app.asar"
  $exe = Join-Path $installDir "DeepSeek Harness.exe"

  $doctor = Join-Path $toolkitRoot "doctor.ps1"
  $repack = Join-Path $PSScriptRoot "repack-asar.mjs"
  $applyAfterExit = Join-Path $PSScriptRoot "apply-after-exit.ps1"
  $watchdog = Join-Path (Split-Path -Parent $PSScriptRoot) "runtime\tray-restart-watchdog.cjs"
  foreach ($required in @($doctor, $repack, $applyAfterExit, $watchdog)) {
    if (-not (Test-Path -LiteralPath $required -PathType Leaf)) {
      Stop-Wizard "工具包不完整：缺少 $required。请重新完整解压发布包。"
    }
  }

  $nodeCommand = Get-Command node -ErrorAction SilentlyContinue
  if ($null -eq $nodeCommand) {
    Stop-Wizard "未找到 Node.js。请先安装 Node.js 20 或更高版本，并确保 node 命令在 PATH 中。"
  }
  $previousPreference = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  try {
    $nodeVersionText = (& node --version 2>$null | Out-String).Trim()
    $nodeVersionExit = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $previousPreference
  }
  if ($nodeVersionExit -ne 0 -or [string]::IsNullOrWhiteSpace($nodeVersionText)) {
    Stop-Wizard "无法读取 Node.js 版本。请检查 node 命令是否可以正常运行。"
  }
  $nodeVersion = $nodeVersionText
  $nodeMajor = 0
  if ($nodeVersion -match '^v?(\d+)\.') { $nodeMajor = [int]$Matches[1] }
  if ($nodeMajor -lt 20) {
    Stop-Wizard "需要 Node.js 20 或更高版本，当前为 $nodeVersion。"
  }

  Write-Host "正在检查环境兼容性..."
  $doctorInfo = Invoke-DoctorJson -DoctorPath $doctor -Dir $installDir
  if ($null -eq $doctorInfo) {
    Stop-Wizard "环境检查没有返回可解析的结果。请运行 doctor.ps1 查看原因。"
  }
  $doctorResult = $doctorInfo.Data
  $doctorExit = $doctorInfo.ExitCode
  $compat = $doctorResult.compatibility
  if ($null -eq $compat) {
    Stop-Wizard "无法检查当前 DSH 的补丁兼容性（环境检查退出码 $doctorExit）。请运行 doctor.ps1 查看原因。"
  }

  $dshVersion = [string]$compat.version
  $alreadyPatched = [bool]$compat.alreadyPatched
  if ($alreadyPatched) {
    Stop-Wizard "检测到 DSH $dshVersion 已经应用过本补丁，无需再次安装。"
  }

  $integrity = $null
  $runAsNode = $null
  if ($null -ne $compat.fuses) {
    $integrity = $compat.fuses.EnableEmbeddedAsarIntegrityValidation
    $runAsNode = $compat.fuses.RunAsNode
  }
  if ($integrity -eq "enabled") {
    Stop-Wizard "当前 DSH 启用了 ASAR 完整性校验，补丁版 app.asar 可能无法启动，已停止。"
  }
  if ($compat.compatible -ne $true) {
    Stop-Wizard "当前 DSH $dshVersion 的补丁锚点与工具包不匹配，不能安全应用。`n请下载匹配版本的工具包。"
  }
  $blockers = @($doctorResult.blockers)
  if ($blockers.Count -gt 0 -or $doctorExit -ne 0) {
    Stop-Wizard "环境检查未通过（退出码 $doctorExit）。请运行 doctor.ps1 查看具体原因。"
  }
  if ($integrity -ne "disabled") {
    Write-Host "警告：未能确认 ASAR 完整性校验状态，安装后的版本可能无法启动。" -ForegroundColor Yellow
  }
  if ($null -ne $runAsNode -and $runAsNode -ne "enabled") {
    Write-Host "警告：RunAsNode 未启用，watchdog 无法运行，启动失败观测会降级。" -ForegroundColor Yellow
  }
  if ($verifiedDshVersions -notcontains $dshVersion) {
    Write-Host "提示：DSH $dshVersion 不在本工具包发布时的已验证列表（$($verifiedDshVersions -join '、')）中；锚点检查已通过，将继续安装。如果启动异常，请使用备份回滚。" -ForegroundColor Yellow
  }

  Write-Host ""
  Write-Host "环境检查通过。" -ForegroundColor Green
  Write-Host "  工具包版本：$toolkitVersion"
  Write-Host "  DSH 版本：$dshVersion"
  Write-Host "  安装目录：$installDir"
  Write-Host "  Node.js：$nodeVersion"
  Write-Host "  补丁锚点：匹配"
  if ($integrity -eq "disabled") { Write-Host "  ASAR 完整性校验：已关闭" }

  $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
  $workDir = Join-Path $env:TEMP "dsh-restart-toolkit-$timestamp"
  New-Item -ItemType Directory -Force -Path $workDir | Out-Null
  $patched = Join-Path $workDir "app.patched.asar"
  $report = Join-Path $workDir "repack-report.json"

  Write-Host ""
  Write-Host "正在生成补丁副本（不修改安装目录）..."
  $previousPreference = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  try {
    $repackOutput = (& node $repack $asar $patched --report $report 2>&1 | Out-String)
    $repackExit = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $previousPreference
  }
  if ($repackExit -ne 0) {
    Write-Host "生成补丁失败（退出码 $repackExit）。" -ForegroundColor Red
    if (-not [string]::IsNullOrWhiteSpace($repackOutput)) { Write-Host $repackOutput.Trim() }
    Stop-Wizard "已停止，安装目录没有被修改。"
  }
  Write-Host "补丁副本已生成：$patched"
  try {
    $reportInfo = Get-Content -LiteralPath $report -Raw | ConvertFrom-Json
    Write-Host "  补丁归档 SHA-256：$($reportInfo.outputSha256)"
  } catch {}

  Write-Host ""
  Write-Host "下一步：脚本会先做最终预检，然后等待你完全退出 DSH。" -ForegroundColor Yellow
  Write-Host "请保持本窗口打开；看到等待提示后，从托盘选择「退出 DeepSeek Harness」。"
  Write-Host "不要在 DSH 内置终端中运行本窗口。"
  $previousPreference = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  try {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $applyAfterExit -InstallDir $installDir -PatchedAsar $patched -Report $report -Watchdog $watchdog -TimeoutSec 900
    $applyExit = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $previousPreference
  }
  if ($applyExit -ne 0) {
    Stop-Wizard "安装未完成（退出码 $applyExit）。请查看上方提示。"
  }

  Stop-Wizard "安装完成：DSH 已重新启动。请右键托盘图标验证「重启 DeepSeek Harness」。" -Success
} catch {
  Stop-Wizard "发生错误：$($_.Exception.Message)"
}
