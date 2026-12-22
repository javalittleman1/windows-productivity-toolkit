; TextExpander.ahk
; Type the trigger text to expand it. Triggers begin with semicolon.

; Paste Unicode text through the clipboard to avoid character-by-character
; injection into editors and input methods.
ExpandText(trigger, value, moveLeft := 0, erase := true) {
    Critical("On")
    saved := ClipboardAll()
    try {
        if erase {
            KeyWait(SubStr(trigger, StrLen(trigger), 1))
            Sleep(50)
            SetKeyDelay(15, 10)
            SendEvent("{Backspace " StrLen(trigger) "}")
        }
        A_Clipboard := value
        if !ClipWait(1)
            return
        SendInput("^v")
        Sleep(200)
        if moveLeft
            SendInput("{Left " moveLeft "}")
        Sleep(80)
    } finally {
        A_Clipboard := saved
        Critical("Off")
    }
}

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
