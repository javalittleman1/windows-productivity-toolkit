# Windows Productivity Toolkit

<img src="assets/toolkit.png" width="64" alt="人物敲键盘的工具箱图标">

[简体中文](README.md) | [English](README.en.md)

一个基于 AutoHotkey v2 的轻量 Windows 生产力工具箱。

## 环境要求

- Windows 10/11
- AutoHotkey v2

## 启动

双击 `main.ahk`，或运行：

```powershell
& "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" ".\main.ahk"
```

右键点击托盘图标，勾选「登录 Windows 时自动启动」即可启用。取消勾选会移除当前用户启动文件夹中的工具箱快捷方式。移动脚本目录后，请关闭再重新启用此选项，以更新快捷方式路径。

## 模块管理

右键点击托盘图标，选择「模块管理」，勾选或取消勾选功能，点击「保存并重载」生效。设置保存在脚本目录的 `modules.ini`，默认启用全部功能。公共辅助方法始终加载。

文本展开会按活动窗口的进程选择粘贴方式。Xshell、Git Bash 的 mintty 和 PuTTY 使用 `Shift + Insert`，Windows Terminal 和 SecureCRT 使用 `Ctrl + Shift + V`，其他应用默认使用 `Ctrl + V`。终端模式会为退格和粘贴留出额外等待时间。

如终端快捷键经过自定义，可在本地 `modules.ini` 中覆盖，例如

```ini
[TerminalPaste]
mintty.exe=shift-insert
MobaXterm.exe=shift-insert
```

支持 `shift-insert`、`ctrl-shift-v`、`ctrl-v`。修改后重载脚本。VS Code 等集成终端与编辑器共用进程，按进程覆盖会影响整个应用。Windows Terminal 的快捷键也可在其设置中修改。

界面默认跟随 Windows 系统语言。可在模块管理中选择简体中文或 English，保存并重载后生效。

## 界面截图

### 工具介绍

![中文工具介绍](docs/images/about-zh.jpg)

### 模块管理

![简体中文模块管理界面](docs/images/modules-zh.jpg)

### 文本展开提示

![输入缩写时显示的浮动提示](docs/images/expansion-hint-zh.jpg)

### 文本展开速查

![中文文本展开速查界面](docs/images/expansion-guide-zh.jpg)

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

## 窗口文字传送

右键托盘菜单中的「窗口文字传送」可查看绑定、解绑及设置，也可在模块管理中关闭。绑定只在本次运行期间有效。

| 快捷键 | 操作 |
|---|---|
| Ctrl + Alt + 1 | 绑定活动源窗口 |
| Ctrl + Alt + 2 | 绑定活动目标窗口及当前焦点控件 |
| Ctrl + Alt + 3 | 优先传送活动窗口选中的文字；没有选中时读取绑定的源窗口 |
| Ctrl + Alt + 4 | 传送鼠标指向的源控件文字 |
| Ctrl + Alt + 0 | 清除绑定 |

先点击目标输入框，再绑定目标。默认将光标移到目标末尾并粘贴。菜单中可启用替换、传送前预览、持续显示边框或「传送后按回车」。回车默认关闭，开启后终端可能立即执行输入的命令。蓝色表示源窗口，绿色表示目标窗口，默认仅短暂显示。传送后恢复原剪贴板，期间用户复制的新内容会保留。

读取优先使用标准编辑控件和 Windows UI Automation。软件未提供可读取文字时，可按提示拖选屏幕区域进行 Windows OCR。OCR 需要系统已安装对应语言的识别支持。部分应用、终端和以管理员身份运行的窗口可能无法读取或粘贴。文字读取助手需要 Windows PowerShell 允许运行本地脚本。

## 文本展开

输入分号会显示浮动提示，继续输入可筛选缩写和预览展开内容。使用上下方向键选择，按 Enter 插入，Esc 关闭提示。按 `Ctrl + Alt + Space` 可打开速查窗口，搜索缩写或内容，选择后插入到原活动窗口。已识别的终端默认不显示自动提示，仍可使用速查窗口。

可在托盘菜单即时开关「启用文本展开提示」，也可在模块管理中关闭。关闭提示后，原有文本展开仍可使用。新增展开项请在 `TextExpander.ahk` 的 `ExpansionCatalog` 和热字符串声明中添加。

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
- `modules/WindowTransfer.ahk` 和 `modules/WindowTextReader.ps1`：窗口文字绑定、读取及传送
- `modules/PathHelper.ahk`：文件路径操作
- `modules/ExplorerQuickSwitch.ahk`：每 300 毫秒检查活动资源管理器，记录有效目录，供文件选择对话框快速跳转使用
- `modules/SelectionOpener.ahk`：获取 Everything 选中路径并打开选中项目或父目录

## 发布

GitHub Actions 和 GitLab CI 都会在推送 `vX.Y.Z` 标签时检查项目、打包 ZIP 并创建 Release。发布说明优先读取 `docs/releases/vX.Y.Z.md`，没有对应文件时使用上个版本以来的提交记录。

在目标仓库提交代码后创建并推送标签，例如

```powershell
git tag v0.1.0
git push origin v0.1.0
```

将标签推送到 GitLab，GitHub 由镜像同步。GitLab 作业要求 Runner 带有 `gitlab-runner-93` 标签，并能运行配置中的容器镜像。ZIP 内包含脚本、模块和文档，运行时需要 AutoHotkey v2。

## 注意事项

1. 窗口置顶使用 `Ctrl + Alt + Shift + A`，以避开 Windows 11 的 `Win + A` 快速设置快捷键。
2. 文件路径快捷键主要针对当前活动的 Windows 资源管理器窗口。
3. 文本展开使用分号前缀，某些输入法或应用可能会影响热字符串行为。
4. 当前目录打开 PowerShell 需要在资源管理器窗口处于活动状态时按快捷键。
5. 如快捷键与其他软件冲突，可在对应模块中修改热键声明。
6. `Ctrl + G` 仅在活动的 `#32770` 对话框中生效。脚本通过 `Alt + N` 聚焦文件名框，输入记录的目录并回车；部分应用的对话框可能不支持此操作。尚未记录目录或目录不存在时会提示。
