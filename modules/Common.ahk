; Common.ahk - shared Explorer and clipboard helpers

GetActiveExplorer() {
    hwnd := WinGetID("A")
    className := WinGetClass("ahk_id " hwnd)

    if (className != "CabinetWClass" && className != "ExploreWClass")
        return false

    try {
        shell := ComObject("Shell.Application")
        for window in shell.Windows {
            if (window.HWND = hwnd)
                return window
        }
    } catch {
        return false
    }

    return false
}

GetExplorerPath() {
    window := GetActiveExplorer()
    if !window
        return ""

    try {
        return window.Document.Folder.Self.Path
    } catch {
        return ""
    }
}

CopyToClipboard(value) {
    if (value = "") {
        ToolTip(T("没有可复制的内容", "Nothing to copy"))
        SetTimer(() => ToolTip(), -1500)
        return
    }

    A_Clipboard := value
    if ClipWait(1)
        ToolTip(T("已复制到剪贴板", "Copied to clipboard"))
    else
        ToolTip(T("复制失败", "Copy failed"))

    SetTimer(() => ToolTip(), -1500)
}
