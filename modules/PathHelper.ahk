; PathHelper.ahk
; Explorer selection shortcuts:
; Ctrl+Alt+C = full path(s)
; Ctrl+Alt+F = file/folder name(s)
; Ctrl+Alt+P = parent folder(s), or the selected folder itself

GetExplorerSelectedItems() {
    window := GetActiveExplorer()
    if !window
        return []

    try {
        items := []
        for item in window.Document.SelectedItems
            items.Push(item.Path)
        return items
    } catch {
        return []
    }
}

GetPathInfo() {
    items := GetExplorerSelectedItems()

    if (items.Length = 0) {
        path := GetExplorerPath()
        if (path = "")
            return []
        return [path]
    }

    return items
}

^!c:: {
    paths := GetPathInfo()
    if (paths.Length = 0) {
        ToolTip("无法获取文件路径")
        SetTimer(() => ToolTip(), -1500)
        return
    }

    result := ""
    for path in paths
        result .= path "`r`n"

    CopyToClipboard(RTrim(result, "`r`n"))
}

^!f:: {
    paths := GetPathInfo()
    if (paths.Length = 0)
        return

    result := ""
    for path in paths {
        SplitPath(path, &name)
        result .= name "`r`n"
    }

    CopyToClipboard(RTrim(result, "`r`n"))
}

^!p:: {
    paths := GetPathInfo()
    if (paths.Length = 0)
        return

    result := ""
    for path in paths {
        if DirExist(path)
            folder := path
        else
            SplitPath(path, , &folder)

        result .= folder "`r`n"
    }

    CopyToClipboard(RTrim(result, "`r`n"))
}
