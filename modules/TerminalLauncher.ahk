 ; TerminalLauncher.ahk
; Ctrl + Alt + T opens PowerShell in the active Explorer directory.

#HotIf ModuleEnabled("TerminalLauncher")
^!t:: {
    path := GetExplorerPath()

    if (path = "") {
        ToolTip(T("请先激活一个资源管理器窗口", "Activate an Explorer window first"))
        SetTimer(() => ToolTip(), -1500)
        return
    }

    if !DirExist(path) {
        ToolTip(T("目录不存在", "Directory does not exist"))
        SetTimer(() => ToolTip(), -1500)
        return
    }

    safePath := StrReplace(path, "'", "''")
    command := "powershell.exe -NoExit -Command " Chr(34)
        . "Set-Location -LiteralPath '" safePath "'" Chr(34)

    try {
        Run(command)
    } catch as e {
        MsgBox(T("启动 PowerShell 失败：", "Failed to launch PowerShell: ") "`n" e.Message, T("生产力工具箱", "Productivity Toolkit"))
    }
}
#HotIf
