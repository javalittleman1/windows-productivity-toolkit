; TextExpander.ahk
; Type the trigger text to expand it. Triggers begin with semicolon.

; Return the paste shortcut for the foreground executable.
; Optional overrides live in the [TerminalPaste] section of modules.ini.
GetPasteProfile(hwnd) {
    try
        process := StrLower(WinGetProcessName("ahk_id " hwnd))
    catch
        return {keys: "^v", terminal: false}

    defaults := Map(
        "xshell.exe", "shift-insert",
        "mintty.exe", "shift-insert",
        "putty.exe", "shift-insert",
        "windowsterminal.exe", "ctrl-shift-v",
        "securecrt.exe", "ctrl-shift-v"
    )
    method := IniRead(A_ScriptDir "\modules.ini", "TerminalPaste", process, defaults.Get(process, ""))
    switch StrLower(method) {
        case "shift-insert": return {keys: "+{Insert}", terminal: true}
        case "ctrl-shift-v": return {keys: "^+v", terminal: true}
        case "ctrl-v": return {keys: "^v", terminal: true}
        default: return {keys: "^v", terminal: false}
    }
}

; Keep clipboard restoration off the hotstring thread so the next expansion
; can run immediately. Preserve a newer clipboard copied by the user.
ExpansionClipboardState() {
    static state := {saved: 0, sequence: 0}
    return state
}

SetExpansionClipboard(value, terminal) {
    Critical("On")
    try {
        state := ExpansionClipboardState()
        sequence := DllCall("GetClipboardSequenceNumber", "UInt")
        if (!state.sequence || sequence != state.sequence)
            state.saved := ClipboardAll()
        A_Clipboard := value
        state.sequence := DllCall("GetClipboardSequenceNumber", "UInt")
        SetTimer(RestoreExpansionClipboard, terminal ? -1800 : -500)
    } finally {
        Critical("Off")
    }
}

RestoreExpansionClipboard(*) {
    Critical("On")
    try {
        state := ExpansionClipboardState()
        if (state.sequence && DllCall("GetClipboardSequenceNumber", "UInt") = state.sequence)
            A_Clipboard := state.saved
        state.saved := 0
        state.sequence := 0
    } finally {
        Critical("Off")
    }
}

TerminalExpansionGeneration(advance := false) {
    static generation := 0
    if advance
        generation += 1
    return generation
}

ExpandText(trigger, value, moveLeft := 0) {
    target := WinExist("A")
    if !target
        return
    profile := GetPasteProfile(target)
    generation := TerminalExpansionGeneration()
    if (trigger != "")
        KeyWait(trigger = ";" ? "vkBA" : SubStr(trigger, StrLen(trigger), 1))
    Sleep(profile.terminal ? 100 : 50)
    if (!WinActive("ahk_id " target) || (profile.terminal && generation != TerminalExpansionGeneration()))
        return
    SetKeyDelay(profile.terminal ? 35 : 15, profile.terminal ? 15 : 10)
    if (trigger != "")
        SendEvent("{Backspace " StrLen(trigger) "}")
    if profile.terminal
        Sleep(250)
    if (!WinActive("ahk_id " target) || (profile.terminal && generation != TerminalExpansionGeneration()))
        return
    SetExpansionClipboard(value, profile.terminal)
    if !ClipWait(1)
        return
    if profile.terminal
        SendEvent(profile.keys)
    else
        SendInput(profile.keys)
    if moveLeft {
        Sleep(profile.terminal ? 100 : 80)
        if WinActive("ahk_id " target)
            SendInput("{Left " moveLeft "}")
    }
}

OnExit(RestoreExpansionClipboard)

; Shared by hotstrings and the search guide. Dynamic entries are evaluated on use.
ExpansionCatalog() {
    static entries := Map(
        ";date", {render: () => FormatTime(, "yyyy-MM-dd"), left: 0},
        ";time", {render: () => FormatTime(, "HH:mm:ss"), left: 0},
        ";dt", {render: () => FormatTime(, "yyyy-MM-dd HH:mm:ss"), left: 0},
        ";sout", {render: () => "System.out.println();", left: 2},
        ";loginfo", {render: () => 'log.info("");', left: 3},
        ";dockerps", {render: () => "docker ps", left: 0},
        ";dockerall", {render: () => "docker ps -a", left: 0},
        ";gitstatus", {render: () => "git status", left: 0},
        ";mvnskip", {render: () => "mvn clean package -DskipTests", left: 0},
        ";springport", {render: () => "server.port=8080", left: 0},
        ";mdcode", {render: () => Chr(96) Chr(96) Chr(96) Chr(96) Chr(96) Chr(96), left: 3},
        ";mddate", {render: () => "## " FormatTime(, "yyyy-MM-dd"), left: 0}
    )
    return entries
}

ExpandCatalogText(trigger) {
    StopExpansionHint()
    entry := ExpansionCatalog()[trigger]
    render := entry.render
    ExpandText(trigger, render.Call(), entry.left)
}

; Ctrl+C can start a new terminal prompt without clearing the hotstring buffer.
; Pass it through while resetting recognition and canceling pending expansion.
#HotIf ModuleEnabled("TextExpander")
~^c:: {
    Hotstring("Reset")
    TerminalExpansionGeneration(true)
}
#HotIf

#HotIf ModuleEnabled("TextExpander")
:*?B0:;date::{
    ExpandCatalogText(";date")
}

:*?B0:;time::{
    ExpandCatalogText(";time")
}

:*?B0:;dt::{
    ExpandCatalogText(";dt")
}

:*?B0:;sout::{
    ExpandCatalogText(";sout")
}

:*?B0:;loginfo::{
    ExpandCatalogText(";loginfo")
}

:*?B0:;dockerps::{
    ExpandCatalogText(";dockerps")
}

:*?B0:;dockerall::{
    ExpandCatalogText(";dockerall")
}

:*?B0:;gitstatus::{
    ExpandCatalogText(";gitstatus")
}

:*?B0:;mvnskip::{
    ExpandCatalogText(";mvnskip")
}

:*?B0:;springport::{
    ExpandCatalogText(";springport")
}

:*?B0:;mdcode::{
    ExpandCatalogText(";mdcode")
}

:*?B0:;mddate::{
    ExpandCatalogText(";mddate")
}

#HotIf
