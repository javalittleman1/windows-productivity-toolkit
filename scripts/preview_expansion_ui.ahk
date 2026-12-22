#Requires AutoHotkey v2.0
#SingleInstance Off

; Launch with --language=zh or --language=en and --view=hint or --view=guide.
ShowPreview()

#Include ..\modules\Localization.ahk
#Include ..\modules\ModuleManager.ahk
#Include ..\modules\TextExpander.ahk
#Include ..\modules\ExpansionHints.ahk

ShowPreview() {
    global previewWindow, previewEdit
    previewWindow := Gui(, T("文本展开示例", "Text expansion example"))
    previewWindow.SetFont("s11", "Microsoft YaHei UI")
    previewWindow.MarginX := 20
    previewWindow.MarginY := 16
    previewWindow.AddText("w540", T("编辑器", "Editor"))
    previewEdit := previewWindow.AddEdit("xm w540 r8", T("输入缩写后查看提示", "Type a trigger to see hints") "`n`n;do")
    previewWindow.AddButton("xm", T("打开速查", "Open guide")).OnEvent("Click", ShowExpansionGuide)
    previewWindow.OnEvent("Close", (*) => ExitApp())
    previewWindow.Show()
    if HasArg("--view=guide")
        SetTimer(ShowExpansionGuide, -500)
    else
        SetTimer(ShowPreviewHint, -500)
}

HasArg(value) {
    for argument in A_Args
        if (argument = value)
            return true
    return false
}

ShowPreviewHint() {
    global previewEdit
    SendMessage(0x00B1, -1, -1, previewEdit.Hwnd)
    StartExpansionHint()
    state := ExpansionHintState()
    if IsObject(state.hook) {
        state.prefix := ";do"
        RefreshExpansionHint()
        SetTimer(KeepPreviewHint, 2000)
    }
}

KeepPreviewHint() {
    state := ExpansionHintState()
    if IsObject(state.hook)
        state.updated := A_TickCount
    else
        SetTimer(KeepPreviewHint, 0)
}
