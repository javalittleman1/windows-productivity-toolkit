; Floating hints and a searchable guide for text expansions.
ExpansionHintState() {
    static state := {hook: 0, target: 0, prefix: "", matches: [], index: 1, updated: 0}
    return state
}

ExpansionGuideState() {
    static state := {window: 0, search: 0, list: 0, target: 0}
    return state
}

ExpansionHintsEnabled() {
    return ModuleEnabled("TextExpander") && ModuleEnabled("ExpansionHints")
}

ExpansionHintMenuLabel() {
    return T("启用文本展开提示", "Enable text expansion hints")
}

ToggleExpansionHints(*) {
    hintMenuLabel := ExpansionHintMenuLabel()
    enabled := !ModuleEnabled("ExpansionHints")
    try
        IniWrite(enabled ? 1 : 0, A_ScriptDir "\modules.ini", "Modules", "ExpansionHints")
    catch as err {
        MsgBox(T("保存失败：", "Save failed: ") err.Message)
        return
    }
    ModuleEnabled("ExpansionHints", enabled)
    if enabled
        A_TrayMenu.Check(hintMenuLabel)
    else {
        A_TrayMenu.Uncheck(hintMenuLabel)
        StopExpansionHint()
        CloseExpansionGuide()
    }
}

StartExpansionHint() {
    if !ExpansionHintsEnabled()
        return
    target := WinExist("A")
    if (!target || GetPasteProfile(target).terminal)
        return
    guide := ExpansionGuideState()
    if (IsObject(guide.window) && target = guide.window.Hwnd)
        return
    StopExpansionHint()
    state := ExpansionHintState()
    state.target := target
    state.prefix := ";"
    state.index := 1
    state.updated := A_TickCount
    hook := InputHook("V L40")
    hook.KeyOpt("{Escape}{Tab}{Space}", "E")
    hook.KeyOpt("{Backspace}{Enter}", "N")
    hook.OnChar := ExpansionHintChar
    hook.OnKeyDown := ExpansionHintKey
    hook.OnEnd := ExpansionHintEnd
    state.hook := hook
    hook.Start()
    RefreshExpansionHint()
    SetTimer(CheckExpansionHint, 150)
}

ExpansionHintChar(hook, chars) {
    state := ExpansionHintState()
    if (state.hook != hook)
        return
    state.prefix .= chars
    state.updated := A_TickCount
    state.index := 1
    if !RegExMatch(state.prefix, "^;[a-z]*$")
        StopExpansionHint()
    else
        RefreshExpansionHint()
}

ExpansionHintKey(hook, vk, sc) {
    state := ExpansionHintState()
    if (state.hook != hook)
        return
    if (vk = 13 && !state.matches.Length) {
        StopExpansionHint()
        return
    }
    if (vk != 8)
        return
    state.prefix := SubStr(state.prefix, 1, -1)
    state.updated := A_TickCount
    state.index := 1
    if (state.prefix = "")
        StopExpansionHint()
    else
        RefreshExpansionHint()
}

ExpansionHintEnd(hook) {
    if (ExpansionHintState().hook = hook)
        StopExpansionHint()
}

CheckExpansionHint() {
    state := ExpansionHintState()
    if (!IsObject(state.hook) || !WinActive("ahk_id " state.target)
        || A_TickCount - state.updated > 10000)
        StopExpansionHint()
}

StopExpansionHint(*) {
    state := ExpansionHintState()
    hook := state.hook
    state.hook := 0
    if IsObject(hook)
        hook.Stop()
    state.matches := []
    ToolTip(,,, 2)
    SetTimer(CheckExpansionHint, 0)
}

RefreshExpansionHint() {
    state := ExpansionHintState()
    state.matches := []
    for trigger, entry in ExpansionCatalog() {
        if (InStr(trigger, state.prefix) = 1)
            state.matches.Push(trigger)
    }
    if !state.matches.Length {
        ToolTip(,,, 2)
        return
    }
    state.index := Min(state.index, state.matches.Length)
    message := T("文本展开提示", "Text expansion hints")
    for index, trigger in state.matches {
        if (index > 6)
            break
        entry := ExpansionCatalog()[trigger]
        render := entry.render
        message .= "`n" (index = state.index ? "▶ " : "   ") trigger "  →  " render.Call()
    }
    message .= "`n" T("↑↓ 选择 · Enter 插入 · Esc 关闭", "↑↓ Select · Enter Insert · Esc Close")
    CoordMode("ToolTip", "Screen")
    CoordMode("Caret", "Screen")
    if CaretGetPos(&x, &y)
        ToolTip(message, x, y + 24, 2)
    else
        ToolTip(message,,, 2)
}

ExpansionHintActive() {
    state := ExpansionHintState()
    return IsObject(state.hook) && WinActive("ahk_id " state.target)
}

ExpansionHintVisible() {
    state := ExpansionHintState()
    return ExpansionHintsEnabled() && IsObject(state.hook) && state.matches.Length > 0
        && WinActive("ahk_id " state.target)
}

MoveExpansionHint(delta) {
    state := ExpansionHintState()
    count := Min(state.matches.Length, 6)
    state.index := Mod(state.index - 1 + delta + count, count) + 1
    RefreshExpansionHint()
}

InsertExpansionHint() {
    state := ExpansionHintState()
    trigger := state.matches[state.index]
    prefix := state.prefix
    entry := ExpansionCatalog()[trigger]
    render := entry.render
    StopExpansionHint()
    ExpandText(prefix, render.Call(), entry.left)
}

ShowExpansionGuide(*) {
    if !ExpansionHintsEnabled()
        return
    StopExpansionHint()
    state := ExpansionGuideState()
    if IsObject(state.window) {
        state.window.Show()
        return
    }
    state.target := WinExist("A")
    window := Gui("+AlwaysOnTop +ToolWindow", T("文本展开速查", "Text expansion guide"))
    state.window := window
    window.SetFont("s10", "Microsoft YaHei UI")
    window.AddText("w550", T("搜索缩写或展开内容", "Search triggers or expansion text"))
    state.search := window.AddEdit("xm w550")
    state.search.OnEvent("Change", FilterExpansionGuide)
    state.list := window.AddListView("xm w550 r12 -Multi", [T("缩写", "Trigger"), T("展开内容", "Expansion")])
    state.list.OnEvent("DoubleClick", InsertExpansionGuide)
    window.AddButton("xm Default", T("插入", "Insert")).OnEvent("Click", InsertExpansionGuide)
    window.AddButton("x+8", T("关闭", "Close")).OnEvent("Click", CloseExpansionGuide)
    window.OnEvent("Close", CloseExpansionGuide)
    window.OnEvent("Escape", CloseExpansionGuide)
    FilterExpansionGuide()
    window.Show()
    state.search.Focus()
}

FilterExpansionGuide(*) {
    state := ExpansionGuideState()
    query := StrLower(Trim(state.search.Value))
    state.list.Delete()
    for trigger, entry in ExpansionCatalog() {
        render := entry.render
        value := render.Call()
        if (query = "" || InStr(StrLower(trigger), query) || InStr(StrLower(value), query))
            state.list.Add(, trigger, value)
    }
    state.list.ModifyCol(1, 130)
    state.list.ModifyCol(2, 410)
    if state.list.GetCount()
        state.list.Modify(1, "Select Focus Vis")
}

GuideSearchActive() {
    state := ExpansionGuideState()
    return IsObject(state.window) && WinActive("ahk_id " state.window.Hwnd)
        && DllCall("GetFocus", "Ptr") = state.search.Hwnd
}

MoveGuideSelection(delta) {
    state := ExpansionGuideState()
    count := state.list.GetCount()
    if !count
        return
    row := state.list.GetNext(0, "Focused")
    next := Max(1, Min(count, row + delta))
    state.list.Modify(0, "-Select -Focus")
    state.list.Modify(next, "Select Focus Vis")
}

InsertExpansionGuide(*) {
    state := ExpansionGuideState()
    if !IsObject(state.window)
        return
    row := state.list.GetNext(0, "Focused")
    if !row
        return
    trigger := state.list.GetText(row, 1)
    entry := ExpansionCatalog()[trigger]
    target := state.target
    CloseExpansionGuide()
    if !WinExist("ahk_id " target)
        return
    WinActivate("ahk_id " target)
    if !WinWaitActive("ahk_id " target,, 2)
        return
    render := entry.render
    ExpandText("", render.Call(), entry.left)
}

CloseExpansionGuide(*) {
    state := ExpansionGuideState()
    if IsObject(state.window) {
        state.window.Destroy()
        state.window := 0
        state.search := 0
        state.list := 0
    }
}

#HotIf ExpansionHintsEnabled()
~vkBA:: StartExpansionHint()
^!Space:: ShowExpansionGuide()
#HotIf

#HotIf ExpansionHintVisible()
Up:: MoveExpansionHint(-1)
Down:: MoveExpansionHint(1)
Enter:: InsertExpansionHint()
#HotIf

#HotIf ExpansionHintActive()
~Left:: StopExpansionHint()
~Right:: StopExpansionHint()
~Home:: StopExpansionHint()
~End:: StopExpansionHint()
~Delete:: StopExpansionHint()
~LButton:: StopExpansionHint()
#HotIf

#HotIf GuideSearchActive()
Up:: MoveGuideSelection(-1)
Down:: MoveGuideSelection(1)
#HotIf
