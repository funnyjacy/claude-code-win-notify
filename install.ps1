$ErrorActionPreference = 'Stop'

$ClaudeDir = Join-Path $env:USERPROFILE '.claude'
$HooksDir = Join-Path $ClaudeDir 'hooks'
$TargetScript = Join-Path $HooksDir 'win-notify.ps1'
$SettingsPath = Join-Path $ClaudeDir 'settings.json'
$RawScriptUrl = 'https://raw.githubusercontent.com/funnyjacy/claude-code-win-notify/main/win-notify.ps1'

New-Item -ItemType Directory -Force -Path $HooksDir | Out-Null

$LocalScript = if ($PSScriptRoot) { Join-Path $PSScriptRoot 'win-notify.ps1' } else { '' }
if ($LocalScript -and (Test-Path $LocalScript)) {
    Copy-Item -Path $LocalScript -Destination $TargetScript -Force
} else {
    Invoke-WebRequest -Uri $RawScriptUrl -OutFile $TargetScript
}

if (Test-Path $SettingsPath) {
    $RawSettings = Get-Content -Path $SettingsPath -Raw -Encoding UTF8
    if (-not [string]::IsNullOrWhiteSpace($RawSettings)) {
        $Settings = $RawSettings | ConvertFrom-Json
    } else {
        $Settings = [PSCustomObject]@{}
    }
} else {
    $Settings = [PSCustomObject]@{}
}

if (-not ($Settings.PSObject.Properties.Name -contains 'hooks') -or $null -eq $Settings.hooks) {
    $Settings | Add-Member -MemberType NoteProperty -Name 'hooks' -Value ([PSCustomObject]@{}) -Force
}

function Add-NotifyHook {
    param(
        [string]$EventName,
        [string]$Message
    )

    $Command = "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$TargetScript`" -Title `"Claude Code`" -Message `"$Message`""
    $NewEntry = [PSCustomObject]@{
        hooks = @(
            [PSCustomObject]@{
                type    = 'command'
                command = $Command
                timeout = 10
            }
        )
    }

    if (-not ($Settings.hooks.PSObject.Properties.Name -contains $EventName) -or $null -eq $Settings.hooks.$EventName) {
        $Settings.hooks | Add-Member -MemberType NoteProperty -Name $EventName -Value @($NewEntry) -Force
        return
    }

    $Existing = @($Settings.hooks.$EventName)
    $AlreadyConfigured = $false
    foreach ($Group in $Existing) {
        if ($Group.hooks) {
            foreach ($H in $Group.hooks) {
                if ($H.command -and $H.command -like '*win-notify.ps1*') {
                    $AlreadyConfigured = $true
                }
            }
        }
    }

    if (-not $AlreadyConfigured) {
        $Settings.hooks.$EventName = @($Existing + $NewEntry)
    }
}

Add-NotifyHook -EventName 'Stop' -Message '任务已完成'
Add-NotifyHook -EventName 'Notification' -Message '需要你的输入或确认'

$Json = $Settings | ConvertTo-Json -Depth 16
[System.IO.File]::WriteAllText($SettingsPath, $Json + "`n", [System.Text.UTF8Encoding]::new($false))

Write-Host "已安装 Claude Code Windows 弹窗提醒：" -ForegroundColor Green
Write-Host "  脚本路径: $TargetScript"
Write-Host "  配置文件: $SettingsPath"
Write-Host "正在发送测试通知..."
& powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File $TargetScript -Title "Claude Code" -Message "Windows 弹窗提醒安装成功"
