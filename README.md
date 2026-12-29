# claude-code-win-notify

零依赖的 Claude Code Windows 原生系统弹窗（Toast）提醒 Hook。当 Claude Code 完成任务（`Stop`）或需要你的输入与确认（`Notification`）时，自动弹出 Windows 右下角原生通知。

- **零依赖**：纯 Windows 内置 PowerShell + WinRT Toast API，无需安装 BurntToast、Node 包或第三方软件。
- **静默运行**：`-WindowStyle Hidden` 后台触发，不闪黑框、不打断当前窗口。
- **安全合并**：安装脚本只追加 Hook，不覆盖你现有的 `~/.claude/settings.json` 配置。

## 方式一：发给 Claude Code 自动安装（推荐）

直接复制下面这段话发给 Claude Code，它会自动帮你下载并配置好：

```text
请帮我安装 https://github.com/funnyjacy/claude-code-win-notify 这个 Windows 弹窗提醒 Hook：把 win-notify.ps1 下载到 ~/.claude/hooks/win-notify.ps1，并在 ~/.claude/settings.json 中安全合并 Stop（任务已完成）和 Notification（需要你的输入或确认）两个 hooks（不要覆盖我原有的其他配置），装完发一条测试通知验证。
```

## 方式二：PowerShell 一键安装

在 Windows PowerShell 或终端中运行：

```powershell
irm https://raw.githubusercontent.com/funnyjacy/claude-code-win-notify/main/install.ps1 | iex
```

## 方式三：手动配置

1. 将 [win-notify.ps1](./win-notify.ps1) 保存到 `%USERPROFILE%\.claude\hooks\win-notify.ps1`。
2. 在 `%USERPROFILE%\.claude\settings.json` 中加入 `hooks` 配置（将 `<你的用户名>` 替换为实际用户名）：

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"C:\\Users\\<你的用户名>\\.claude\\hooks\\win-notify.ps1\" -Title \"Claude Code\" -Message \"任务已完成\"",
            "timeout": 10
          }
        ]
      }
    ],
    "Notification": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"C:\\Users\\<你的用户名>\\.claude\\hooks\\win-notify.ps1\" -Title \"Claude Code\" -Message \"需要你的输入或确认\"",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
```

## 手动测试

```powershell
powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\hooks\win-notify.ps1" -Title "Claude Code" -Message "测试通知"
```

## 常见问题

- **没有弹窗？** 请检查 Windows 设置 → 系统 → 通知，确认已开启系统通知且未处于「专注助手 / 勿扰模式」。
- **如何自定义提示语？** 修改 `~/.claude/settings.json` 中命令行的 `-Title` 和 `-Message` 参数即可。

## License

[MIT](./LICENSE)
