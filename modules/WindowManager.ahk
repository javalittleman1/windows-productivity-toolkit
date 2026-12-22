; WindowManager.ahk
; Ctrl + Alt + Shift + A toggles always-on-top for the active window.

#HotIf ModuleEnabled("WindowManager")
^!+a:: {
    hwnd := WinGetID("A")
    if !hwnd
        return

    exStyle := WinGetExStyle("ahk_id " hwnd)

    if (exStyle & 0x8) {
        WinSetAlwaysOnTop(false, "ahk_id " hwnd)
        ToolTip(T("已取消窗口置顶", "Always on top disabled"))
    } else {
        WinSetAlwaysOnTop(true, "ahk_id " hwnd)
        ToolTip(T("窗口已置顶", "Always on top enabled"))
    }

    SetTimer(() => ToolTip(), -1200)
}
#HotIf
