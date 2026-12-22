# Windows Productivity Toolkit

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
| `Win + A` | 当前窗口置顶/取消置顶 |
| `Ctrl + Alt + T` | 在当前活动资源管理器目录打开 PowerShell |
| `Ctrl + Alt + C` | 复制选中项目完整路径；未选中时复制当前目录 |
| `Ctrl + Alt + F` | 复制选中项目名称；未选中时复制当前目录名称 |
| `Ctrl + Alt + P` | 复制选中项目所在目录；选中目录时复制该目录 |

## 文本展开

| 输入 | 展开结果 |
|---|---|
| `;date` | 当前日期 |
| `;time` | 当前时间 |
| `;dt` | 当前日期时间 |
| `;sout` | `System.out.println();` |
| `;loginfo` | `log.info("");` |
| `;dockerps` | `docker ps` |
| `;dockerpsa` | `docker ps -a` |
| `;gitstatus` | `git status` |
| `;mvnskip` | `mvn clean package -DskipTests` |
| `;springport` | `server.port=8080` |
| `;mdcode` | Markdown 代码围栏 |
| `;mddate` | Markdown 日期标题 |

## 模块结构

- `modules/Common.ahk`：公共方法
- `modules/WindowManager.ahk`：窗口置顶
- `modules/TerminalLauncher.ahk`：打开 PowerShell
- `modules/TextExpander.ahk`：文本展开
- `modules/PathHelper.ahk`：文件路径操作

## 注意事项

1. `Win + A` 会接管 Windows 11 默认的快速设置快捷键；退出脚本后恢复。
2. 文件路径快捷键主要针对当前活动的 Windows 资源管理器窗口。
3. 文本展开使用分号前缀，某些输入法或应用可能会影响热字符串行为。
4. 当前目录打开 PowerShell 需要在资源管理器窗口处于活动状态时按快捷键。
5. 如快捷键与其他软件冲突，可在对应模块中修改热键声明。
