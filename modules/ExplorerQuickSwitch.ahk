
#Requires AutoHotkey v2.0
#SingleInstance Force

; ==========================================
; Explorer Quick Switch
; 功能：记录当前活动资源管理器目录
; 快捷键：Ctrl + G（仅在文件选择窗口中生效）
; ==========================================

InitExplorerQuickSwitch() {
    global LastExplorerPath := ""
    ; 每 300ms 检查一次当前活动窗口
    if ModuleEnabled("ExplorerQuickSwitch")
        SetTimer TrackExplorer, 300
}


; ------------------------------------------
; 监听活动资源管理器
; ------------------------------------------
TrackExplorer() {
    global LastExplorerPath

    ; 只处理 Windows 资源管理器
    if !WinActive("ahk_class CabinetWClass")
        && !WinActive("ahk_class ExploreWClass")
        return

    hwnd := WinGetID("A")

    try {
        shell := ComObject("Shell.Application")

        for window in shell.Windows {
            if (window.HWND = hwnd) {
                path := window.Document.Folder.Self.Path

                if (path != "" && DirExist(path))
                    LastExplorerPath := path

                return
            }
        }
    }
    catch {
        ; 获取失败时保留上一次有效路径
    }
}


; ------------------------------------------
; 文件选择窗口中按 Ctrl + G
; ------------------------------------------
#HotIf ModuleEnabled("ExplorerQuickSwitch") && WinActive("ahk_class #32770")

^g:: {
    global LastExplorerPath

    if (LastExplorerPath = "") {
        ToolTip(T("尚未记录资源管理器目录", "No Explorer directory recorded"))
        SetTimer () => ToolTip(), -1500
        return
    }

    if !DirExist(LastExplorerPath) {
        ToolTip(T("目录不存在：", "Directory not found: ") LastExplorerPath)
        SetTimer () => ToolTip(), -2000
        return
    }

    ; 聚焦文件名输入框，输入目录并回车
    Send("!n")
    Sleep(100)
    SendText(LastExplorerPath)
    Send("{Enter}")
}

#HotIf
