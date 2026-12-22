; WindowManager.ahk
; Ctrl + Alt + Shift + A toggles always-on-top for the active window.

^!+a:: {
    hwnd := WinGetID("A")
    if !hwnd
        return

    exStyle := WinGetExStyle("ahk_id " hwnd)

    if (exStyle & 0x8) {
        WinSetAlwaysOnTop(false, "ahk_id " hwnd)
        ToolTip("已取消窗口置顶")
    } else {
        WinSetAlwaysOnTop(true, "ahk_id " hwnd)
        ToolTip("窗口已置顶")
    }

    SetTimer(() => ToolTip(), -1200)
}
