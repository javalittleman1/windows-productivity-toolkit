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

ExpandText(trigger, value, moveLeft := 0) {
    Critical("On")
    target := WinExist("A")
    if !target {
        Critical("Off")
        return
    }
    profile := GetPasteProfile(target)
    saved := ClipboardAll()
    clipboardSequence := 0
    try {
        KeyWait(SubStr(trigger, StrLen(trigger), 1))
        Sleep(profile.terminal ? 100 : 50)
        if !WinActive("ahk_id " target)
            return
        A_Clipboard := value
        clipboardSequence := DllCall("GetClipboardSequenceNumber", "UInt")
        if !ClipWait(1)
            return
        if !WinActive("ahk_id " target)
            return
        SetKeyDelay(profile.terminal ? 35 : 15, profile.terminal ? 15 : 10)
        SendEvent("{Backspace " StrLen(trigger) "}")
        if profile.terminal {
            ; Remote shells may process backspaces after the local window does.
            Sleep(350)
            if !WinActive("ahk_id " target)
                return
            SendEvent(profile.keys)
            Sleep(1000)
        } else {
            if !WinActive("ahk_id " target)
                return
            SendInput(profile.keys)
            Sleep(200)
        }
        if (moveLeft && WinActive("ahk_id " target))
            SendInput("{Left " moveLeft "}")
        Sleep(80)
    } finally {
        ; Leave a clipboard change made by the user or another app intact.
        if (clipboardSequence && DllCall("GetClipboardSequenceNumber", "UInt") = clipboardSequence)
            A_Clipboard := saved
        Critical("Off")
    }
}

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
