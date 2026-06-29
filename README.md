# Claude Code Notify for Windows

Desktop toast notifications for Claude Code — get alerted when Claude needs your permission or finishes a task. No more babysitting the terminal.

![](https://img.shields.io/badge/platform-Windows%2010%2F11-blue)
![](https://img.shields.io/badge/claude--code-%3E%3D%202.0-green)

---

## ⚡ One-Click Install

```powershell
git clone https://github.com/Nnyyyyy/claude-code-notify-win.git
cd claude-code-notify-win
powershell -ExecutionPolicy Bypass -File install.ps1
```

Restart Claude Code. Done.

---

## 🎯 What It Does

| Event | Notification | When |
|-------|-------------|------|
| 🔔 Permission | "Claude needs your approval in the terminal" | Claude asks for tool permission |
| ✅ Complete | "Task finished, check the terminal" | Claude finishes responding |
| ❌ Error | "Task failed, check the terminal" | Something went wrong |

---

## 🧪 Test

```powershell
echo '{"title":"Test","message":"It works!"}' | powershell -File $env:USERPROFILE\.claude\notify.ps1
```

---

## 📦 Manual Install

If you prefer not to run the installer script:

1. Copy `notify.ps1` to `%USERPROFILE%\.claude\notify.ps1`
2. Merge `hooks-config.json` into `%USERPROFILE%\.claude\settings.json` (add only the `hooks` section)
3. Restart Claude Code

---

## 🧹 Uninstall

```powershell
Remove-Item $env:USERPROFILE\.claude\notify.ps1
# Then edit settings.json and remove the "hooks" section
```

---

## 🔧 How It Works

Claude Code's built-in [hooks system](https://docs.anthropic.com/en/docs/claude-code/hooks) fires scripts at lifecycle events:

- **`PermissionRequest`** — before Claude shows an approval prompt
- **`Notification`** (`permission_prompt|elicitation_dialog`) — broad notification catch
- **`Stop`** / **`StopFailure`** — when Claude finishes or errors

Each hook calls `notify.ps1`, which uses Windows Forms `NotifyIcon` to show a system tray balloon.

---

## 🪶 Zero Dependencies

Pure PowerShell + built-in Windows Forms. No Python, npm, or external libraries.

---

## 📄 License

MIT
