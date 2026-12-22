#Requires AutoHotkey v2.0
#SingleInstance Force

; Windows Productivity Toolkit
; AutoHotkey v2 - modular launcher

#Include modules\Common.ahk
#Include modules\WindowManager.ahk
#Include modules\TerminalLauncher.ahk
#Include modules\TextExpander.ahk
#Include modules\PathHelper.ahk
#Include modules\SelectionOpener.ahk
#Include modules\ExplorerQuickSwitch.ahk

A_TrayMenu.Delete()
A_TrayMenu.Add("生产力工具箱", (*) => ShowAbout())
A_TrayMenu.Add()
A_TrayMenu.Add("重新加载", (*) => Reload())
A_TrayMenu.Add("退出", (*) => ExitApp())
A_TrayMenu.Default := "生产力工具箱"
A_TrayMenu.ClickCount := 2

ShowAbout() {
    MsgBox(
        "Windows Productivity Toolkit`n`n"
        "AutoHotkey v2`n`n"
        "Ctrl + Alt + Shift + A   窗口置顶/取消置顶`n"
        "Ctrl + Alt + T   当前目录打开 PowerShell`n"
        "Ctrl + Alt + C   复制完整路径`n"
        "Ctrl + Alt + F   复制文件名`n"
        "Ctrl + Alt + P   复制所在目录`n"
        "Ctrl + Alt + O   打开选中项目（最多 10 项）`n"
        "Ctrl + Alt + L   打开所在目录（最多 10 项）`n"
		"Ctrl + G		  快速切换目录`n"
        "`n文本展开：;date、;time、;dt、;sout 等",
        "生产力工具箱"
    )
}

TrayTip("生产力工具箱已启动", "AutoHotkey v2")
