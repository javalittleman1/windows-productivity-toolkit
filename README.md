# Windows Productivity Toolkit

[English README](README.en.md)

一个基于 AutoHotkey v2 的轻量 Windows 生产力工具箱。

## 环境要求

- Windows 10/11
- AutoHotkey v2

## 启动

双击 `main.ahk`，或运行：

```powershell
& "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" ".\main.ahk"
```

## 快捷键

| 快捷键 | 功能 |
|---|---|
| `Ctrl + Alt + Shift + A` | 当前窗口置顶/取消置顶 |
| `Ctrl + Alt + T` | 在当前活动资源管理器目录打开 PowerShell |
| `Ctrl + Alt + C` | 复制选中项目完整路径；未选中时复制当前目录 |
| `Ctrl + Alt + F` | 复制选中项目名称；未选中时复制当前目录名称 |
| `Ctrl + Alt + P` | 复制选中项目所在目录；选中目录时复制该目录 |
| `Ctrl + G` | 在活动文件选择对话框中跳转到最近记录的资源管理器目录 |
| `Ctrl + Alt + O` | 打开选中的文件或文件夹，最多 10 项 |
| `Ctrl + Alt + L` | 打开选中项目的父目录，最多 10 项，重复目录只打开一次 |

资源管理器中选中多个项目时，复制结果每行一项。复制快捷键在没有选中项目时使用当前资源管理器目录。复制和打开也支持 Everything 结果列表。打开操作未选中项目、超过 10 项或项目不存在时会取消。

Everything 集成通过发送其“复制完整路径”快捷键 `Ctrl + Shift + C` 获取选中项，并恢复原剪贴板。请保持该快捷键的默认设置，在结果列表中操作。修改过快捷键的用户需同步调整 `SelectionOpener.ahk`。

## 文本展开

| 输入 | 展开结果 |
|---|---|
| `;date` | 当前日期 |
| `;time` | 当前时间 |
| `;dt` | 当前日期时间 |
| `;sout` | `System.out.println();` |
| `;loginfo` | `log.info("");` |
| `;dockerps` | `docker ps` |
| `;dockerall` | `docker ps -a` |
| `;gitstatus` | `git status` |
| `;mvnskip` | `mvn clean package -DskipTests` |
| `;springport` | `server.port=8080` |
| `;mdcode` | 一对 Markdown 代码围栏，光标移到两者之间 |
| `;mddate` | Markdown 日期标题 |

## 模块结构

- `modules/Common.ahk`：公共方法
- `modules/WindowManager.ahk`：窗口置顶
- `modules/TerminalLauncher.ahk`：打开 PowerShell
- `modules/TextExpander.ahk`：文本展开
- `modules/PathHelper.ahk`：文件路径操作
- `modules/ExplorerQuickSwitch.ahk`：每 300 毫秒检查活动资源管理器，记录有效目录，供文件选择对话框快速跳转使用
- `modules/SelectionOpener.ahk`：获取 Everything 选中路径并打开选中项目或父目录

## 注意事项

1. 窗口置顶使用 `Ctrl + Alt + Shift + A`，以避开 Windows 11 的 `Win + A` 快速设置快捷键。
2. 文件路径快捷键主要针对当前活动的 Windows 资源管理器窗口。
3. 文本展开使用分号前缀，某些输入法或应用可能会影响热字符串行为。
4. 当前目录打开 PowerShell 需要在资源管理器窗口处于活动状态时按快捷键。
5. 如快捷键与其他软件冲突，可在对应模块中修改热键声明。
6. `Ctrl + G` 仅在活动的 `#32770` 对话框中生效。脚本通过 `Alt + N` 聚焦文件名框，输入记录的目录并回车；部分应用的对话框可能不支持此操作。尚未记录目录或目录不存在时会提示。
