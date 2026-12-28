; Explicit, on-demand text transfer between bound windows.
WindowTransferState() {
    static state := {
        source: 0, sourceControl: 0, target: 0, targetControl: 0,
        markers: Map(), flashUntil: 0,
        persistent: IniRead(A_ScriptDir "\modules.ini", "WindowTransfer", "ShowMarkers", "0") = "1",
        replace: IniRead(A_ScriptDir "\modules.ini", "WindowTransfer", "Replace", "0") = "1",
        preview: IniRead(A_ScriptDir "\modules.ini", "WindowTransfer", "Preview", "0") = "1",
        enter: IniRead(A_ScriptDir "\modules.ini", "WindowTransfer", "PressEnter", "0") = "1",
        busy: false
    }
    return state
}

TransferNotice(message) {
    ToolTip(message, , , 3)
    SetTimer(ClearTransferNotice, -2200)
}

ClearTransferNotice() {
    ToolTip(, , , 3)
}

TransferRoot(hwnd) {
    return hwnd ? DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr") : 0
}

TransferWindowName(hwnd) {
    try
        return WinGetTitle("ahk_id " hwnd)
    catch
        return ""
}

BindTransferWindow(role, hwnd := 0) {
    state := WindowTransferState()
    if !hwnd
        hwnd := WinExist("A")
    hwnd := TransferRoot(hwnd)
    if (!hwnd || !WinExist("ahk_id " hwnd)) {
        TransferNotice(T("未找到窗口", "Window not found"))
        return
    }
    focus := 0
    try {
        control := ControlGetFocus("ahk_id " hwnd)
        if (control != "")
            focus := ControlGetHwnd(control, "ahk_id " hwnd)
    }
    if (role = "source") {
        if (hwnd = state.target) {
            TransferNotice(T("源窗口和目标窗口必须不同", "Source and target must differ"))
            return
        }
        state.source := hwnd
        state.sourceControl := focus
    } else {
        if (hwnd = state.source) {
            TransferNotice(T("源窗口和目标窗口必须不同", "Source and target must differ"))
            return
        }
        state.target := hwnd
        state.targetControl := focus
    }
    FlashTransferMarkers()
    TransferNotice((role = "source" ? T("已绑定源窗口：", "Source bound: ")
        : T("已绑定目标窗口：", "Target bound: ")) TransferWindowName(hwnd))
}

BindTransferByClick(role, *) {
    TransferNotice(T("请点击要绑定的窗口", "Click the window to bind"))
    if !KeyWait("LButton", "D T10")
        return
    MouseGetPos(, , &hwnd)
    KeyWait("LButton")
    BindTransferWindow(role, hwnd)
}

ClearTransferBindings(*) {
    state := WindowTransferState()
    state.source := 0
    state.sourceControl := 0
    state.target := 0
    state.targetControl := 0
    UpdateTransferMarkers()
    TransferNotice(T("已取消窗口绑定", "Window bindings cleared"))
}

TransferRead(mode, hwnd := 0, x := 0, y := 0, width := 0, height := 0) {
    ; Run the reader only on an explicit transfer request.
    SplitPath(A_LineFile, , &moduleDir)
    quote := Chr(34)
    file := A_Temp "\ToolkitText-" DllCall("GetCurrentProcessId", "UInt") "-" A_TickCount "-" Random(100000, 999999) ".txt"
    exe := A_WinDir "\System32\WindowsPowerShell\v1.0\powershell.exe"
    command := quote exe quote " -NoProfile -NonInteractive -File " quote moduleDir "\WindowTextReader.ps1" quote
        . " -Mode " mode " -Hwnd " hwnd " -X " x " -Y " y " -Width " width " -Height " height
        . " -OutputFile " quote file quote
    pid := 0
    try {
        Run(command, , "Hide", &pid)
        deadline := A_TickCount + 12000
        while ProcessExist(pid) && A_TickCount < deadline
            Sleep(25)
        if ProcessExist(pid) {
            ProcessClose(pid)
            throw Error(T("文字读取超时", "Text reader timed out"))
        }
        if FileExist(file ".err")
            throw Error(FileRead(file ".err", "UTF-8"))
        if !FileExist(file)
            throw Error(T("文字读取助手未能运行，请检查 PowerShell 是否允许运行本地脚本。",
                "The text reader could not run. Check whether local PowerShell scripts are allowed."))
        return FileRead(file, "UTF-8")
    } finally {
        if FileExist(file)
            FileDelete(file)
        if FileExist(file ".err")
            FileDelete(file ".err")
    }
}

TransferBoundWindowText(state) {
    if (!state.source || !WinExist("ahk_id " state.source))
        return ""
    if (state.sourceControl && WinExist("ahk_id " state.sourceControl)) {
        try {
            className := WinGetClass("ahk_id " state.sourceControl)
            if (RegExMatch(className, "i)^(Edit|RichEdit.*)$") && !(ControlGetStyle(state.sourceControl) & 0x20)) {
                text := ControlGetText(state.sourceControl)
                if (Trim(text) != "")
                    return text
            }
        }
    }
    try
        return TransferRead("Window", state.source)
    catch
        return ""
}

TransferEditSelection(control) {
    try {
        className := WinGetClass("ahk_id " control)
        if (RegExMatch(className, "i)^Edit$") && !(ControlGetStyle(control) & 0x20)) {
            range := SendMessage(0xB0, 0, 0, control)
            start := range & 0xFFFF
            finish := (range >> 16) & 0xFFFF
            if (finish > start)
                return SubStr(ControlGetText(control), start + 1, finish - start)
        }
    }
    return ""
}

TransferSelectedText() {
    active := WinExist("A")
    if (!active || active = WindowTransferState().target)
        return ""
    ; Standard edit controls can expose a selection even without UIA TextPattern.
    try {
        focused := ControlGetFocus("ahk_id " active)
        if (focused != "") {
            text := TransferEditSelection(ControlGetHwnd(focused, "ahk_id " active))
            if (text != "")
                return text
        }
    }
    try {
        text := TransferRead("Selection", active)
        return WinActive("ahk_id " active) ? text : ""
    } catch {
        return ""
    }
}

SendTransferText(text, source := 0) {
    state := WindowTransferState()
    if (Trim(text) = "")
        return false
    if (!state.target || !WinExist("ahk_id " state.target)) {
        TransferNotice(T("目标窗口已失效，请重新绑定", "Target is unavailable. Bind it again."))
        return false
    }
    if state.preview {
        answer := MsgBox(SubStr(text, 1, 4000), T("确认传送文字", "Confirm text transfer"), "YesNo Iconi")
        if (answer != "Yes")
            return false
    }
    WinActivate("ahk_id " state.target)
    if !WinWaitActive("ahk_id " state.target, , 2)
        throw Error(T("无法激活目标窗口", "Could not activate target window"))
    if (state.targetControl && WinExist("ahk_id " state.targetControl) && TransferRoot(state.targetControl) = state.target)
        ControlFocus(state.targetControl)
    profile := GetPasteProfile(state.target)
    saved := ClipboardAll()
    sequence := 0
    enterSkipped := false
    try {
        A_Clipboard := text
        if !ClipWait(1)
            throw Error(T("无法设置剪贴板", "Could not set clipboard"))
        sequence := DllCall("GetClipboardSequenceNumber", "UInt")
        if !WinActive("ahk_id " state.target)
            throw Error(T("目标窗口已切换", "Target window changed"))
        if state.replace
            SendEvent("^a")
        else
            SendEvent("^{End}")
        SendEvent(profile.keys)
        Sleep(profile.terminal ? 1800 : 600)
        if state.enter {
            sameFocus := WinActive("ahk_id " state.target) != 0
            if (sameFocus && state.targetControl) {
                try {
                    focused := ControlGetFocus("ahk_id " state.target)
                    sameFocus := focused != "" && ControlGetHwnd(focused, "ahk_id " state.target) = state.targetControl
                } catch {
                    sameFocus := false
                }
            }
            if sameFocus
                SendEvent("{Enter}")
            else
                enterSkipped := true
        }
    } finally {
        if (sequence && DllCall("GetClipboardSequenceNumber", "UInt") = sequence)
            A_Clipboard := saved
    }
    FlashTransferMarkers(source)
    TransferNotice(enterSkipped
        ? T("文字已传送，目标焦点已变化，已跳过回车", "Text transferred. Enter skipped because focus changed.")
        : T("文字已传送", "Text transferred"))
    return true
}

TransferWindowText(hover := false) {
    state := WindowTransferState()
    if state.busy
        return
    state.busy := true
    try {
        if (!state.target || !WinExist("ahk_id " state.target)) {
            TransferNotice(T("请先绑定目标窗口", "Bind a target window first"))
            return
        }
        source := state.source
        if hover {
            CoordMode("Mouse", "Screen")
            MouseGetPos(&x, &y, &under)
            source := TransferRoot(under)
            if (!source || source = state.target || (state.source && source != state.source)) {
                TransferNotice(T("请将鼠标移到源窗口文字上", "Point at text in the source window"))
                return
            }
            try
                text := TransferRead("Hover", source, x, y)
            catch
                text := ""
        } else {
            source := WinExist("A")
            text := TransferSelectedText()
            if (Trim(text) = "") {
                source := state.source
                if (!source || !WinExist("ahk_id " source)) {
                    TransferNotice(T("请先绑定源窗口", "Bind a source window first"))
                    return
                }
                text := TransferBoundWindowText(state)
            }
        }
        if (Trim(text) = "") {
            if MsgBox(T("无法直接读取文字。是否框选屏幕区域进行 OCR？",
                "Text could not be read. Select a screen region for OCR?"),
                T("窗口文字传送", "Window text transfer"), "YesNo Icon?") != "Yes"
                return
            region := SelectTransferRegion()
            if !IsObject(region)
                return
            source := 0
            text := TransferRead("Ocr", 0, region.x, region.y, region.w, region.h)
            if (Trim(text) = "") {
                TransferNotice(T("OCR 未识别到文字", "OCR found no text"))
                return
            }
        }
        SendTransferText(text, source)
    } catch as err {
        MsgBox(T("传送失败：", "Transfer failed: ") err.Message, T("窗口文字传送", "Window text transfer"))
    } finally {
        state.busy := false
    }
}

SelectTransferRegion() {
    CoordMode("Mouse", "Screen")
    TransferNotice(T("按住鼠标左键框选区域，Esc 取消", "Drag to select a region. Esc cancels."))
    x := DllCall("GetSystemMetrics", "Int", 76, "Int")
    y := DllCall("GetSystemMetrics", "Int", 77, "Int")
    w := DllCall("GetSystemMetrics", "Int", 78, "Int")
    h := DllCall("GetSystemMetrics", "Int", 79, "Int")
    overlay := Gui("-Caption +AlwaysOnTop +ToolWindow -DPIScale +E0x08080000")
    overlay.BackColor := "000000"
    DllCall("SetLayeredWindowAttributes", "Ptr", overlay.Hwnd, "UInt", 0, "UChar", 1, "UInt", 2)
    overlay.Show("NA x" x " y" y " w" w " h" h)
    bars := CreateTransferBorder("E7AC36")
    try {
        KeyWait("LButton")
        while !GetKeyState("LButton", "P") {
            if GetKeyState("Escape", "P") {
                ClearTransferNotice()
                return 0
            }
            Sleep(15)
        }
        MouseGetPos(&x1, &y1)
        while GetKeyState("LButton", "P") {
            if GetKeyState("Escape", "P")
                return 0
            MouseGetPos(&x2, &y2)
            DrawTransferBorder(bars, Min(x1, x2), Min(y1, y2), Abs(x2 - x1), Abs(y2 - y1))
            Sleep(15)
        }
        MouseGetPos(&x2, &y2)
        w := Abs(x2 - x1)
        h := Abs(y2 - y1)
        return (w >= 10 && h >= 10) ? {x: Min(x1, x2), y: Min(y1, y2), w: w, h: h} : 0
    } finally {
        overlay.Destroy()
        for bar in bars
            bar.Destroy()
        ClearTransferNotice()
        Sleep(250)
    }
}

CreateTransferBorder(color) {
    bars := []
    Loop 4 {
        bar := Gui("-Caption +AlwaysOnTop +ToolWindow -DPIScale +E0x08000020")
        bar.BackColor := color
        bars.Push(bar)
    }
    return bars
}

DrawTransferBorder(bars, x, y, w, h) {
    if (w < 4 || h < 4) {
        for bar in bars
            bar.Hide()
        return
    }
    positions := [[x, y, w, 3], [x, y + h - 3, w, 3],
        [x, y, 3, h], [x + w - 3, y, 3, h]]
    for i, p in positions
        bars[i].Show("NA x" p[1] " y" p[2] " w" p[3] " h" p[4])
}

FlashTransferMarkers(source := 0) {
    state := WindowTransferState()
    state.flashUntil := A_TickCount + 2000
    if source && source != state.target
        state.flashSource := source
    else
        state.flashSource := 0
    UpdateTransferMarkers()
    SetTimer(UpdateTransferMarkers, 100)
}

UpdateTransferMarkers() {
    state := WindowTransferState()
    visible := state.persistent || A_TickCount < state.flashUntil
    if !visible {
        for role, bars in state.markers
            for bar in bars
                bar.Hide()
        SetTimer(UpdateTransferMarkers, 0)
        return
    }
    for role, color in Map("source", "388BFF", "target", "28B878") {
        hwnd := role = "source" ? state.source : state.target
        if (role = "source" && state.HasOwnProp("flashSource") && state.flashSource && !state.persistent)
            hwnd := state.flashSource
        if !state.markers.Has(role)
            state.markers[role] := CreateTransferBorder(color)
        bars := state.markers[role]
        try {
            if (!hwnd || !WinExist("ahk_id " hwnd) || WinGetMinMax("ahk_id " hwnd) = -1)
                throw Error("Window unavailable")
            WinGetPos(&x, &y, &w, &h, "ahk_id " hwnd)
            DrawTransferBorder(bars, x, y, w, h)
        } catch {
            for bar in bars
                bar.Hide()
        }
    }
    if state.persistent
        SetTimer(UpdateTransferMarkers, 100)
}

TransferOptionLabel(option) {
    switch option {
        case "persistent": return T("持续显示窗口标记", "Always show window markers")
        case "replace": return T("替换目标内容", "Replace target content")
        case "preview": return T("传送前预览", "Preview before transfer")
        case "enter": return T("传送后按回车", "Press Enter after transfer")
    }
}

ToggleTransferOption(option, *) {
    state := WindowTransferState()
    value := !state.%option%
    keys := Map("persistent", "ShowMarkers", "replace", "Replace", "preview", "Preview", "enter", "PressEnter")
    key := keys[option]
    try
        IniWrite(value ? 1 : 0, A_ScriptDir "\modules.ini", "WindowTransfer", key)
    catch as err {
        MsgBox(T("保存失败：", "Save failed: ") err.Message)
        return
    }
    state.%option% := value
    global transferMenu
    if value
        transferMenu.Check(TransferOptionLabel(option))
    else
        transferMenu.Uncheck(TransferOptionLabel(option))
    if (option = "persistent") {
        UpdateTransferMarkers()
        if value
            SetTimer(UpdateTransferMarkers, 100)
    }
}

ShowTransferBindings(*) {
    state := WindowTransferState()
    source := TransferWindowName(state.source)
    target := TransferWindowName(state.target)
    MsgBox(T("源窗口：", "Source: ") (source != "" ? source : T("未绑定", "Not bound"))
        . "`n" T("目标窗口：", "Target: ") (target != "" ? target : T("未绑定", "Not bound")),
        T("窗口文字传送", "Window text transfer"))
}

InitTransferMenu() {
    global transferMenu
    transferMenu := Menu()
    transferMenu.Add(T("点击绑定源窗口", "Click to bind source"), (*) => BindTransferByClick("source"))
    transferMenu.Add(T("点击绑定目标窗口", "Click to bind target"), (*) => BindTransferByClick("target"))
    transferMenu.Add(T("查看窗口绑定", "Show bindings"), ShowTransferBindings)
    transferMenu.Add(T("取消绑定", "Clear bindings"), ClearTransferBindings)
    transferMenu.Add()
    for option in ["persistent", "replace", "preview", "enter"] {
        transferMenu.Add(TransferOptionLabel(option), ToggleTransferOption.Bind(option))
        if WindowTransferState().%option%
            transferMenu.Check(TransferOptionLabel(option))
    }
    A_TrayMenu.Add(T("窗口文字传送", "Window text transfer"), transferMenu)
    if WindowTransferState().persistent
        SetTimer(UpdateTransferMarkers, 100)
}

#HotIf ModuleEnabled("WindowTransfer")
^!1:: BindTransferWindow("source")
^!2:: BindTransferWindow("target")
^!3:: TransferWindowText()
^!4:: TransferWindowText(true)
^!0:: ClearTransferBindings()
#HotIf
