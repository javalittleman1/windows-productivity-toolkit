#Requires AutoHotkey v2.0
#SingleInstance Off

; The test uses the paste profile without the floating hint UI.
StopExpansionHint() {
}

try {
    RunTransferTest()
    FileAppend("Window transfer checks passed." Chr(10), "*")
    ExitApp(0)
} catch as err {
    FileAppend("Window transfer test failed: " err.Message " at line " err.Line Chr(10), "*")
    ExitApp(1)
}

RunTransferTest() {
    source := Gui(, "Toolkit transfer test")
    edit := source.AddEdit("w380 r3", "Toolkit example 123")
    source.Show()
    edit.Focus()
    Sleep(250)
    SendMessage(0x00B1, 0, 7, edit.Hwnd)
    selected := TransferEditSelection(edit.Hwnd)
    if (selected != "Toolkit")
        throw Error("Selection mismatch: [" selected "]")
    BindTransferWindow("source", source.Hwnd)
    WindowTransferState().sourceControl := edit.Hwnd
    full := TransferBoundWindowText(WindowTransferState())
    if !InStr(full, "Toolkit example 123")
        throw Error("Window text mismatch: [" full "]")
    WinGetPos(&x, &y, &w, &h, "ahk_id " source.Hwnd)
    try {
        ocr := TransferRead("Ocr", 0, x, y, w, h)
        FileAppend("OCR: " StrLen(ocr) " characters" Chr(10), "*")
    } catch as err {
        throw Error("OCR check failed: " err.Message)
    }
    target := Gui(, "Toolkit transfer destination")
    destination := target.AddEdit("w380 r3")
    target.Show()
    destination.Focus()
    Sleep(200)
    BindTransferWindow("target", target.Hwnd)
    SendTransferText(selected, source.Hwnd)
    Sleep(250)
    if (ControlGetText(destination.Hwnd) != "Toolkit")
        throw Error("Destination text mismatch")
    WindowTransferState().enter := true
    SendTransferText(" next", source.Hwnd)
    Sleep(250)
    result := ControlGetText(destination.Hwnd)
    if (result != "Toolkit next" Chr(13) Chr(10))
        throw Error("Enter after transfer mismatch: " StrLen(result))
    WindowTransferState().enter := false
    ClearTransferBindings()
    source.Destroy()
    target.Destroy()
}

#Include ..\modules\Localization.ahk
#Include ..\modules\ModuleManager.ahk
#Include ..\modules\TextExpander.ahk
#Include ..\modules\WindowTransfer.ahk
