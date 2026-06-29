# Claude Code Notification Script for Windows
# Reads JSON from stdin (hook convention) or -eventType fallback
#
# Usage:
#   Direct: powershell -File notify.ps1 -eventType "permission_prompt"
#   Hook:   echo '{"title":"Claude Code","message":"Needs approval"}' | powershell -File notify.ps1

param(
    [string]$eventType = ""
)

$title = "Claude Code"
$message = ""

# Try to read JSON from stdin (Claude Code hook convention)
try {
    $inputJson = $input | Out-String
    if ($inputJson -match '\{') {
        $data = $inputJson | ConvertFrom-Json
        $title = if ($data.title) { $data.title } else { "Claude Code" }
        $message = if ($data.message) { $data.message } else { "Needs your input" }
    }
} catch { }

# Fallback to -eventType if no stdin input
if (-not $message -and $eventType) {
    switch -Wildcard ($eventType) {
        "*permission*" {
            $title = "Claude Permission Required"
            $message = "Claude needs your approval in the terminal"
        }
        "*stop*" {
            $title = "Claude Task Complete"
            $message = "Task finished, check the terminal"
        }
        "*error*" {
            $title = "Claude Error"
            $message = "Task failed, check the terminal"
        }
        default {
            $message = "Claude status: $eventType"
        }
    }
}

if (-not $message) {
    $message = "Claude needs your attention"
}

Add-Type -AssemblyName System.Windows.Forms
$notify = New-Object System.Windows.Forms.NotifyIcon
$notify.Icon = [System.Drawing.SystemIcons]::Information
$notify.BalloonTipTitle = $title
$notify.BalloonTipText = $message
$notify.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Info
$notify.Visible = $true
$notify.ShowBalloonTip(8000)

Start-Sleep -Seconds 3
$notify.Dispose()
