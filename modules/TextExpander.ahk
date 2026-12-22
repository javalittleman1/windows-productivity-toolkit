; TextExpander.ahk
; Type the trigger text to expand it. Triggers begin with semicolon.

:*:;date::{
    SendText(FormatTime(, "yyyy-MM-dd"))
}

:*:;time::{
    SendText(FormatTime(, "HH:mm:ss"))
}

:*:;dt::{
    SendText(FormatTime(, "yyyy-MM-dd HH:mm:ss"))
}

:*:;sout::{
    SendText("System.out.println();")
    Send("{Left 2}")
}

:*:;loginfo::{
    SendText('log.info("");')
    Send("{Left 3}")
}

:*:;dockerps::{
    SendText("docker ps")
}

:*:;dockerpsa::{
    SendText("docker ps -a")
}

:*:;gitstatus::{
    SendText("git status")
}

:*:;mvnskip::{
    SendText("mvn clean package -DskipTests")
}

:*:;springport::{
    SendText("server.port=8080")
}

:*:;mdcode::{
    SendText("``````")
    Send("{Left 3}")
}

:*:;mddate::{
    SendText("## " FormatTime(, "yyyy-MM-dd"))
}
