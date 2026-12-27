#Requires AutoHotkey v2.0
#SingleInstance Off

path := A_Temp "\ToolkitStartupTest-" DllCall("GetCurrentProcessId", "UInt") ".lnk"
if FileExist(path) {
    FileAppend("Test shortcut already exists.", "**")
    ExitApp(1)
}
exitCode := 0
try {
    SetToolkitStartup(true, path)
    if (StartupShortcutState(path) != "owned")
        throw Error("Shortcut was not created")
    FileGetShortcut(path, &target, &directory, &arguments)
    if (target != A_AhkPath || arguments != '"' A_ScriptFullPath '"')
        throw Error("Shortcut target or arguments are incorrect")
    SetToolkitStartup(false, path)
    if FileExist(path)
        throw Error("Shortcut was not removed")
    FileAppend("Startup shortcut test passed.", "*")
} catch as err {
    FileAppend("Startup shortcut test failed: " err.Message, "**")
    exitCode := 1
} finally {
    if (StartupShortcutState(path) = "owned")
        FileDelete(path)
}
ExitApp(exitCode)

#Include ..\modules\Localization.ahk
#Include ..\modules\Startup.ahk
