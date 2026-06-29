# Claude Code Notify for Windows - One-click installer
# Usage: powershell -ExecutionPolicy Bypass -File install.ps1

$ErrorActionPreference = "Stop"
$configDir = "$env:USERPROFILE\.claude"
$settingsFile = "$configDir\settings.json"
$scriptTarget = "$configDir\notify.ps1"
$scriptSource = "$PSScriptRoot\notify.ps1"

Write-Host "=== Claude Code Notify Installer ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Create .claude directory if needed
if (-not (Test-Path $configDir)) {
    New-Item -ItemType Directory -Path $configDir -Force | Out-Null
    Write-Host "[OK] Created $configDir"
}

# Step 2: Copy notify.ps1
Copy-Item -Path $scriptSource -Destination $scriptTarget -Force
Write-Host "[OK] notify.ps1 -> $scriptTarget"

# Step 3: Load existing settings.json or create new one
if (Test-Path $settingsFile) {
    Write-Host "[OK] Found existing settings.json"
    $settings = Get-Content $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
} else {
    Write-Host "[NEW] Creating settings.json"
    $settings = [PSCustomObject]@{}
}

# Step 4: Define new hooks
$newHooks = @{
    "PermissionRequest" = @(
        @{
            hooks = @(
                @{
                    type = "command"
                    command = "powershell -ExecutionPolicy Bypass -File `"$env:USERPROFILE\.claude\notify.ps1`" -eventType `"permission_prompt`""
                }
            )
        }
    )
    "Notification" = @(
        @{
            matcher = "permission_prompt|elicitation_dialog"
            hooks = @(
                @{
                    type = "command"
                    command = "powershell -ExecutionPolicy Bypass -File `"$env:USERPROFILE\.claude\notify.ps1`" -eventType `"permission_prompt`""
                }
            )
        }
    )
    "Stop" = @(
        @{
            hooks = @(
                @{
                    type = "command"
                    command = "powershell -ExecutionPolicy Bypass -File `"$env:USERPROFILE\.claude\notify.ps1`" -eventType `"stop`""
                }
            )
        }
    )
    "StopFailure" = @(
        @{
            hooks = @(
                @{
                    type = "command"
                    command = "powershell -ExecutionPolicy Bypass -File `"$env:USERPROFILE\.claude\notify.ps1`" -eventType `"error`""
                }
            )
        }
    )
}

# Step 5: Merge hooks (preserve existing hooks if any)
if (-not (Get-Member -InputObject $settings -Name "hooks" -MemberType NoteProperty)) {
    $settings | Add-Member -MemberType NoteProperty -Name "hooks" -Value $newHooks
    Write-Host "[OK] Added hooks to settings.json"
} else {
    Write-Host "[SKIP] Hooks already exist in settings.json — not overwriting"
    Write-Host "       Check hooks-config.json for the latest configuration."
}

# Step 6: Save
$settings | ConvertTo-Json -Depth 10 | Set-Content $settingsFile -Encoding UTF8
Write-Host "[OK] settings.json updated"

# Step 7: Test
Write-Host ""
Write-Host "Testing notification..." -ForegroundColor Cyan
$testJson = '{"title":"Claude Code Notify","message":"Installation successful!"}'
$testJson | powershell -ExecutionPolicy Bypass -File $scriptTarget 2>&1 | Out-Null

Write-Host ""
Write-Host "=== Install Complete! ===" -ForegroundColor Green
Write-Host ""
Write-Host "Next: Restart Claude Code for hooks to take effect."
Write-Host "Test: echo '{\"title\":\"Test\",\"message\":\"It works!\"}' | powershell -File $env:USERPROFILE\.claude\notify.ps1"
Write-Host ""
Write-Host "You can delete this installer folder after verifying it works."
