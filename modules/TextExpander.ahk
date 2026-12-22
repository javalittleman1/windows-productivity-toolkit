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

IsPasteTerminalActive() {
    hwnd := WinExist("A")
    return hwnd && GetPasteProfile(hwnd).terminal
}

ExpandText(trigger, value, moveLeft := 0) {
    target := WinExist("A")
    if !target
        return
    profile := GetPasteProfile(target)
    generation := TerminalExpansionGeneration()
    KeyWait(SubStr(trigger, StrLen(trigger), 1))
    Sleep(profile.terminal ? 100 : 50)
    if (!WinActive("ahk_id " target) || (profile.terminal && generation != TerminalExpansionGeneration()))
        return
    SetKeyDelay(profile.terminal ? 35 : 15, profile.terminal ? 15 : 10)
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

; Let Ctrl+C reach the terminal and cancel any expansion still waiting to paste.
#HotIf ModuleEnabled("TextExpander") && IsPasteTerminalActive()
~^c::TerminalExpansionGeneration(true)
#HotIf

#HotIf ModuleEnabled("TextExpander")
:*B0:;date::{
    ExpandText(";date", FormatTime(, "yyyy-MM-dd"))
}

:*B0:;time::{
    ExpandText(";time", FormatTime(, "HH:mm:ss"))
}

:*B0:;dt::{
    ExpandText(";dt", FormatTime(, "yyyy-MM-dd HH:mm:ss"))
}

:*B0:;sout::{
    ExpandText(";sout", "System.out.println();", 2)
}

:*B0:;loginfo::{
    ExpandText(";loginfo", 'log.info("");', 3)
}

:*B0:;dockerps::{
    ExpandText(";dockerps", "docker ps")
}

:*B0:;dockerall::{
    ExpandText(";dockerall", "docker ps -a")
}

:*B0:;gitstatus::{
    ExpandText(";gitstatus", "git status")
}

:*B0:;mvnskip::{
    ExpandText(";mvnskip", "mvn clean package -DskipTests")
}

:*B0:;springport::{
    ExpandText(";springport", "server.port=8080")
}

:*B0:;mdcode::{
    fence := Chr(96) . Chr(96) . Chr(96)
    ExpandText(";mdcode", fence . fence, 3)
}

:*B0:;mddate::{
    ExpandText(";mddate", "## " FormatTime(, "yyyy-MM-dd"))
}
#HotIf
