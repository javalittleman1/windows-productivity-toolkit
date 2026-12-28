#Requires AutoHotkey v2.0
#SingleInstance Force

; Windows Productivity Toolkit
; AutoHotkey v2 - modular launcher
OnExit(RestoreExpansionClipboard)
InitExplorerQuickSwitch()
TraySetIcon(A_ScriptDir "\assets\toolkit.ico")
A_TrayMenu.Delete()
A_TrayMenu.Add(T("生产力工具箱", "Productivity Toolkit"), (*) => ShowAbout())
A_TrayMenu.Add(T("模块管理", "Module management"), ShowModuleManager)
hintMenuLabel := ExpansionHintMenuLabel()
A_TrayMenu.Add(hintMenuLabel, ToggleExpansionHints)
if ModuleEnabled("ExpansionHints")
    A_TrayMenu.Check(hintMenuLabel)
A_TrayMenu.Add(StartupMenuLabel(), ToggleToolkitStartup)
RefreshStartupMenu()
if ModuleEnabled("WindowTransfer")
    InitTransferMenu()
A_TrayMenu.Add()
A_TrayMenu.Add(T("重新加载", "Reload"), (*) => Reload())
A_TrayMenu.Add(T("退出", "Exit"), (*) => ExitApp())
A_TrayMenu.Default := T("生产力工具箱", "Productivity Toolkit")
A_TrayMenu.ClickCount := 2

ShowAbout() {
    chinese := "Ctrl + Alt + Shift + A   窗口置顶/取消置顶`n"
        . "Ctrl + Alt + T   当前目录打开 PowerShell`n"
        . "Ctrl + Alt + C/F/P   复制路径/名称/所在目录`n"
        . "Ctrl + Alt + O/L   打开选中项目/所在目录（最多 10 项）`n"
        . "Ctrl + G   快速切换目录`n"
        . "`n文本展开：输入分号和缩写，例如 " Chr(59) "date"
        . "`nCtrl + Alt + Space   搜索文本展开"
        . "`nCtrl + Alt + 1/2/3/4/0   绑定、传送窗口文字和解绑"
    english := "Ctrl + Alt + Shift + A   Toggle always on top`n"
        . "Ctrl + Alt + T   Open PowerShell in Explorer directory`n"
        . "Ctrl + Alt + C/F/P   Copy path/name/parent directory`n"
        . "Ctrl + Alt + O/L   Open selection/parent directory (up to 10)`n"
        . "Ctrl + G   Switch file dialog directory`n"
        . "`nText expansion example: " Chr(59) "date"
        . "`nCtrl + Alt + Space   Search text expansions"
        . "`nCtrl + Alt + 1/2/3/4/0   Bind, transfer text, or clear bindings"
    MsgBox("Windows Productivity Toolkit`nAutoHotkey v2`n`n" . T(chinese, english),
        T("生产力工具箱", "Productivity Toolkit"))
}

TrayTip(T("生产力工具箱已启动", "Productivity Toolkit started"), "AutoHotkey v2")
return

; Keep module hotkeys after the launcher initialization.
#Include modules\Common.ahk
#Include modules\Localization.ahk
#Include modules\ModuleManager.ahk
#Include modules\Startup.ahk
#Include modules\WindowManager.ahk
#Include modules\TerminalLauncher.ahk
#Include modules\TextExpander.ahk
#Include modules\ExpansionHints.ahk
#Include modules\WindowTransfer.ahk
#Include modules\PathHelper.ahk
#Include modules\SelectionOpener.ahk
#Include modules\ExplorerQuickSwitch.ahk
