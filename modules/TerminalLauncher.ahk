 ; TerminalLauncher.ahk
; Ctrl + Alt + T opens PowerShell in the active Explorer directory.

^!t:: {
    path := GetExplorerPath()

    if (path = "") {
        ToolTip("请先激活一个资源管理器窗口")
        SetTimer(() => ToolTip(), -1500)
        return
    }

    if !DirExist(path) {
        ToolTip("目录不存在")
        SetTimer(() => ToolTip(), -1500)
        return
    }

    safePath := StrReplace(path, "'", "''")
    command := "powershell.exe -NoExit -Command " Chr(34)
        . "Set-Location -LiteralPath '" safePath "'" Chr(34)

    try {
        Run(command)
    } catch as e {
        MsgBox("启动 PowerShell 失败：`n" e.Message, "生产力工具箱")
    }
}
