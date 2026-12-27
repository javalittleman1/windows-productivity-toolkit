; Manage a shortcut in the current user's Windows Startup folder.
StartupShortcutPath() {
    return A_Startup "\Windows Productivity Toolkit.lnk"
}

StartupShortcutState(path := "") {
    if (path = "")
        path := StartupShortcutPath()
    if !FileExist(path)
        return "missing"
    try {
        FileGetShortcut(path, , , , &description)
        return description = "Windows Productivity Toolkit startup" ? "owned" : "other"
    } catch {
        return "other"
    }
}

SetToolkitStartup(enabled, path := "") {
    if (path = "")
        path := StartupShortcutPath()
    state := StartupShortcutState(path)
    if (state = "other")
        throw Error(T("启动文件夹中已有同名文件，未修改。", "A different file already uses the startup shortcut name."))
    if enabled {
        if (state = "owned")
            return
        target := A_IsCompiled ? A_ScriptFullPath : A_AhkPath
        arguments := A_IsCompiled ? "" : '"' A_ScriptFullPath '"'
        FileCreateShortcut(target, path, A_ScriptDir, arguments,
            "Windows Productivity Toolkit startup", A_ScriptDir "\assets\toolkit.ico")
    } else if (state = "owned") {
        FileDelete(path)
    }
}

StartupMenuLabel() {
    return T("登录 Windows 时自动启动", "Start when signing in to Windows")
}

RefreshStartupMenu() {
    if (StartupShortcutState() = "owned")
        A_TrayMenu.Check(StartupMenuLabel())
    else
        A_TrayMenu.Uncheck(StartupMenuLabel())
}

ToggleToolkitStartup(*) {
    try {
        SetToolkitStartup(StartupShortcutState() != "owned")
    } catch as err {
        MsgBox(T("设置开机启动失败：", "Could not change startup setting: ") err.Message,
            T("生产力工具箱", "Productivity Toolkit"))
    }
    RefreshStartupMenu()
}
