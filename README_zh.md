# Claude Code Notify for Windows

让 Claude Code 在需要权限确认或任务完成时，给你的 Windows 桌面弹出通知。再也不用死盯终端了。

![](https://img.shields.io/badge/平台-Windows%2010%2F11-blue)
![](https://img.shields.io/badge/claude--code-%3E%3D%202.0-green)

---

## ⚡ 一键安装

```powershell
git clone https://github.com/Nnyyyyy/claude-code-notify-win.git
cd claude-code-notify-win
powershell -ExecutionPolicy Bypass -File install.ps1
```

重启 Claude Code 即生效。

---

## 🎯 效果

| 事件 | 通知内容 | 触发时机 |
|-------|-------------|------|
| 🔔 权限申请 | "Claude needs your approval in the terminal" | Claude 需要你的工具授权 |
| ✅ 任务完成 | "Task finished, check the terminal" | Claude 完成回复 |
| ❌ 任务出错 | "Task failed, check the terminal" | 任务执行出错 |

---

## 🧪 测试

```powershell
echo '{"title":"Test","message":"It works!"}' | powershell -File $env:USERPROFILE\.claude\notify.ps1
```

右下角会弹一个气泡通知。

---

## 📦 手动安装

如果不想跑安装脚本：

1. 把 `notify.ps1` 复制到 `%USERPROFILE%\.claude\notify.ps1`
2. 把 `hooks-config.json` 里的 `hooks` 部分合并到 `%USERPROFILE%\.claude\settings.json`
3. 重启 Claude Code

---

## 🧹 卸载

```powershell
Remove-Item $env:USERPROFILE\.claude\notify.ps1
# 然后编辑 settings.json，删除 "hooks" 那一整段
```

---

## 🔧 原理

利用 Claude Code 内置的 [hooks 系统](https://docs.anthropic.com/en/docs/claude-code/hooks)：

- **`PermissionRequest`** — 工具授权弹窗前触发
- **`Notification`**（`permission_prompt|elicitation_dialog`）— 更广的通知匹配
- **`Stop`** / **`StopFailure`** — 任务结束/出错时触发

每个 hook 调用 `notify.ps1`，脚本用 Windows Forms 的 `NotifyIcon` 在系统托盘弹出气泡。

---

## 🪶 零依赖

纯 PowerShell + Windows 自带的 Forms 组件。不需要 Python、npm 或任何外部库。

---

## 📄 许可

MIT
