; Shared selection handling for Explorer and Everything.
IsEverythingActive() {
    try
        return StrLower(WinGetProcessName("A")) = "everything.exe"
    catch
        return false
}

GetEverythingSelectedPaths() {
    ; Everything's default Copy Full Path shortcut must be Ctrl+Shift+C.
    saved := ClipboardAll()
    paths := []
    try {
        A_Clipboard := ""
        Send("^+c")
        if !ClipWait(1)
            return []
        for line in StrSplit(A_Clipboard, "`n", "`r") {
            path := Trim(line, ' "')
            if (path = "")
                continue
            ; Reject text from the search box or other controls.
            if !(SubStr(path, 2, 2) = ":\" || SubStr(path, 1, 2) = "\\")
                return []
            paths.Push(path)
        }
    } finally {
        A_Clipboard := saved
    }
    return paths
}

GetActiveSelectedPaths() {
    if IsEverythingActive()
        return GetEverythingSelectedPaths()
    return GetExplorerSelectedItems()
}

ShowSelectionTip(message) {
    ToolTip(message)
    SetTimer(() => ToolTip(), -1800)
}

OpenSelectedPaths(openParents := false) {
    paths := GetActiveSelectedPaths()
    if (paths.Length = 0) {
        ShowSelectionTip("请先在资源管理器或 Everything 结果列表中选中项目")
        return
    }
    if (paths.Length > 10) {
        ShowSelectionTip("选中项目超过 10 个，已取消操作")
        return
    }

    targets := Map()
    targets.CaseSense := false
    for path in paths {
        if !FileExist(path) {
            ShowSelectionTip("项目不存在，已取消操作")
            return
        }
        if openParents {
            SplitPath(path, , &parent)
            if (parent = "")
                parent := path
            targets[parent] := true
        } else
            targets[path] := true
    }
    failures := 0
    for path in targets {
        try {
            if DirExist(path)
                Run('explorer.exe "' path '"')
            else
                Run('"' path '"')
        } catch {
            failures += 1
        }
    }
    if failures
        ShowSelectionTip("有 " failures " 个项目打开失败")
}

^!o::OpenSelectedPaths()
^!l::OpenSelectedPaths(true)
