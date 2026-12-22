# Windows Productivity Toolkit

[简体中文](README.md)

A lightweight Windows productivity toolkit built with AutoHotkey v2.

## Requirements

- Windows 10/11
- AutoHotkey v2

## Start

Double-click `main.ahk`, or run

```powershell
& "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" ".\main.ahk"
```

## Shortcuts

| Shortcut | Action |
|---|---|
| `Ctrl + Alt + Shift + A` | Toggle always-on-top for the active window |
| `Ctrl + Alt + T` | Open PowerShell in the active Explorer directory |
| `Ctrl + Alt + C` | Copy full paths of selected items |
| `Ctrl + Alt + F` | Copy names of selected items |
| `Ctrl + Alt + P` | Copy parent directories of selected files or selected directories themselves |
| `Ctrl + G` | Navigate a file selection dialog to the last recorded Explorer directory |
| `Ctrl + Alt + O` | Open selected files or folders, up to 10 items |
| `Ctrl + Alt + L` | Open parent directories of selected items, up to 10 items, deduplicated |

Copy shortcuts use the current Explorer directory when nothing is selected. Multiple results are separated by newlines. Copying and opening also support Everything results. Opening is canceled for empty selections, selections over 10 items, or missing items.

Everything integration sends its Copy Full Path shortcut `Ctrl + Shift + C` and restores the previous clipboard. Keep this shortcut at its default and use it in the results list. If you changed it, update `SelectionOpener.ahk` accordingly.

## Text expansion

| Trigger | Expansion |
|---|---|
| `;date` | Current date |
| `;time` | Current time |
| `;dt` | Current date and time |
| `;sout` | `System.out.println();` |
| `;loginfo` | `log.info("");` |
| `;dockerps` | `docker ps` |
| `;dockerall` | `docker ps -a` |
| `;gitstatus` | `git status` |
| `;mvnskip` | `mvn clean package -DskipTests` |
| `;springport` | `server.port=8080` |
| `;mdcode` | Paired Markdown fences with the cursor between them |
| `;mddate` | Markdown date heading |

## Modules

- `modules/Common.ahk` — shared Explorer and clipboard helpers
- `modules/WindowManager.ahk` — window always-on-top toggle
- `modules/TerminalLauncher.ahk` — PowerShell launcher
- `modules/TextExpander.ahk` — text expansion
- `modules/PathHelper.ahk` — path copying
- `modules/ExplorerQuickSwitch.ahk` — records the active Explorer directory every 300 ms for dialog navigation
- `modules/SelectionOpener.ahk` — retrieves Everything selections and opens selected items or their parent directories

## Notes

- The always-on-top shortcut avoids the Windows 11 `Win + A` Quick Settings shortcut.
- Explorer shortcuts require an active Explorer window.
- `Ctrl + G` works in active `#32770` dialogs. It uses `Alt + N` to focus the filename field, enters the recorded directory and presses Enter. Some applications may use incompatible dialogs. A tooltip appears if no valid directory has been recorded.
- Input methods and applications may affect text expansion. Shortcut declarations can be changed in their respective modules.
