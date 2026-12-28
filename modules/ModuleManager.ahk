; Module preferences are stored locally beside the launcher.
ModuleDefinitions() {
    return Map(
        "WindowManager", T("窗口置顶", "Always on top"),
        "TerminalLauncher", T("打开 PowerShell", "Open PowerShell"),
        "TextExpander", T("文本展开", "Text expansion"),
        "ExpansionHints", T("文本展开提示", "Text expansion hints"),
        "WindowTransfer", T("窗口文字传送", "Window text transfer"),
        "PathHelper", T("复制文件路径", "Copy paths"),
        "SelectionOpener", T("打开选中项目", "Open selection"),
        "ExplorerQuickSwitch", T("文件对话框快速切换", "File dialog quick switch")
    )
}

ModuleEnabled(name, value := unset) {
    static states := Map()
    if IsSet(value)
        states[name] := value
    if !states.Has(name)
        states[name] := IniRead(A_ScriptDir "\modules.ini", "Modules", name, "1") != "0"
    return states[name]
}

ShowModuleManager(*) {
    static manager := 0
    if IsObject(manager) {
        manager.Show()
        return
    }
    manager := Gui(, T("模块管理", "Module management"))
    manager.SetFont("s10", "Microsoft YaHei UI")
    manager.MarginX := 20
    manager.MarginY := 16
    manager.SetFont("s15 Bold")
    manager.AddText("w410", T("生产力工具箱", "Productivity Toolkit"))
    manager.SetFont("s10 Norm")
    manager.AddText("xm w410", T("勾选需要启用的模块。保存后将重新加载脚本。", "Select modules to enable. Saving reloads the script."))
    manager.AddText("xm", T("界面语言", "Interface language"))
    languages := ["system", "zh", "en"]
    languageChoice := manager.AddDropDownList("xm w250", [T("跟随系统", "Follow system"), "简体中文", "English"])
    preference := IniRead(A_ScriptDir "\modules.ini", "Interface", "Language", "system")
    languageChoice.Choose(preference = "zh" ? 2 : preference = "en" ? 3 : 1)
    boxes := Map()
    for name, label in ModuleDefinitions()
        boxes[name] := manager.AddCheckbox("Checked" (ModuleEnabled(name) ? "1" : "0") " xm y+9", label)
    manager.AddButton("xm Default", T("保存并重载", "Save and reload")).OnEvent("Click", SaveModules)
    manager.AddButton("x+8", T("全部启用", "Enable all")).OnEvent("Click", EnableAll)
    manager.AddButton("x+8", T("关闭", "Close")).OnEvent("Click", CloseManager)
    manager.OnEvent("Close", CloseManager)
    manager.OnEvent("Escape", CloseManager)
    manager.Show()

    SaveModules(*) {
        try {
            for name, box in boxes
                IniWrite(box.Value, A_ScriptDir "\modules.ini", "Modules", name)
            IniWrite(languages[languageChoice.Value], A_ScriptDir "\modules.ini", "Interface", "Language")
        } catch as err {
            MsgBox(T("保存失败：", "Save failed: ") err.Message, T("模块管理", "Module management"))
            return
        }
        Reload()
    }
    EnableAll(*) {
        for name, box in boxes
            box.Value := 1
    }
    CloseManager(*) {
        manager.Destroy()
        manager := 0
    }
}
