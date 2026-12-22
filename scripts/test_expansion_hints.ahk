#Requires AutoHotkey v2.0
#SingleInstance Off

try {
    TestExpansionCatalog()
    TestExpansionGuideFilter()
    InputHook("V L40")
    TraySetIcon(A_ScriptDir "\..\assets\toolkit.ico")
    if !FileExist(A_IconFile)
        throw Error("Tray icon could not be loaded")
    FileAppend("Expansion catalog and guide tests passed.`n", "*")
} catch as err {
    FileAppend("Expansion test failed: " err.Message "`n" err.Stack "`n", "**")
    ExitApp(1)
}
ExitApp()

#Include ..\modules\Localization.ahk
#Include ..\modules\ModuleManager.ahk
#Include ..\modules\TextExpander.ahk
#Include ..\modules\ExpansionHints.ahk

TestExpansionCatalog() {
    catalog := ExpansionCatalog()
    if !catalog.Count
        throw Error("Empty catalog")
    for trigger, entry in catalog {
        render := entry.render
        if (!RegExMatch(trigger, "^;[a-z]+$") || render.Call() = "" || entry.left < 0)
            throw Error("Invalid catalog entry: " trigger)
    }
}

TestExpansionGuideFilter() {
    state := ExpansionGuideState()
    window := Gui()
    state.window := window
    state.search := window.AddEdit()
    state.list := window.AddListView(, ["Trigger", "Expansion"])
    FilterExpansionGuide()
    if (state.list.GetCount() != ExpansionCatalog().Count)
        throw Error("Unfiltered guide is missing entries")
    state.search.Value := "docker"
    FilterExpansionGuide()
    if (state.list.GetCount() != 2)
        throw Error("Search did not find both Docker entries")
    state.search.Value := "System.out"
    FilterExpansionGuide()
    if (state.list.GetCount() != 1 || state.list.GetText(1, 1) != ";sout")
        throw Error("Search did not match expansion text")
    CloseExpansionGuide()
}
