# Windows Productivity Toolkit

<img src="assets/toolkit.png" width="64" alt="Toolkit icon showing a person typing">

[简体中文](README.md) | [English](README.en.md)

A lightweight Windows productivity toolkit built with AutoHotkey v2.

## Requirements

- Windows 10/11
- AutoHotkey v2

## Start

Double-click `main.ahk`, or run

```powershell
& "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" ".\main.ahk"
```

Right-click the tray icon and check Start when signing in to Windows to enable startup. Unchecking removes the toolkit shortcut from the current user's Startup folder. If you move the script directory, turn the option off and on again to update the shortcut.

## Module management

Right-click the tray icon and select Module management. Check or uncheck features and select Save and reload. Preferences are stored in `modules.ini` beside the script. All features are enabled by default. Shared helpers always load.

Text expansion chooses a paste shortcut by the active process. Xshell, Git Bash through mintty, and PuTTY use `Shift + Insert`. Windows Terminal and SecureCRT use `Ctrl + Shift + V`. Other applications default to `Ctrl + V`. Terminal mode adds time for backspaces and paste to be processed.

To override a customized shortcut, add a local section to `modules.ini`, for example

```ini
[TerminalPaste]
mintty.exe=shift-insert
MobaXterm.exe=shift-insert
```

Supported values are `shift-insert`, `ctrl-shift-v`, and `ctrl-v`. Reload after editing. Integrated terminals such as VS Code share a process with the editor, so a process override affects the entire app. Windows Terminal shortcuts can also be customized in its settings.

The interface follows the Windows system language by default. Select Simplified Chinese or English in Module management and save to override it.

## Screenshots

### Toolkit overview

![English toolkit overview](docs/images/about-en.jpg)

### Module management

![English module management](docs/images/modules-en.jpg)

### Floating text hints

![Floating hints while typing a trigger](docs/images/expansion-hint-en.jpg)

### Text expansion guide

![English text expansion guide](docs/images/expansion-guide-en.jpg)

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

## Window text transfer

Use Window text transfer in the tray menu to inspect or clear bindings and change options. The module can be disabled in Module management. Bindings last for the current session.

| Shortcut | Action |
|---|---|
| Ctrl + Alt + 1 | Bind the active source window |
| Ctrl + Alt + 2 | Bind the active target window and focused control |
| Ctrl + Alt + 3 | Transfer the active window's selected text, or read the bound source |
| Ctrl + Alt + 4 | Transfer text from the source control under the pointer |
| Ctrl + Alt + 0 | Clear bindings |

Click the target input field before binding it. By default, text is pasted at the end. The tray menu also offers replacement, preview, persistent markers, and Press Enter after transfer. Enter is off by default. In a terminal, enabling it may immediately run a command. Blue marks the source and green marks the target. Markers briefly appear by default. The previous clipboard is restored unless the user copies something new during transfer.

The reader uses standard edit controls and Windows UI Automation. If text is unavailable, select a screen region for Windows OCR when prompted. OCR requires the corresponding Windows language support. Some applications, terminals, and elevated windows may not support reading or pasting. The reader requires Windows PowerShell to allow local scripts.

## Text expansion

Typing a semicolon shows floating hints. Continue typing to filter triggers and preview their expansions. Use the arrow keys to select, Enter to insert, and Esc to dismiss. Press `Ctrl + Alt + Space` to open the searchable guide and insert into the previously active window. Automatic hints are disabled in recognized terminals. The guide remains available there.

Toggle Enable text expansion hints immediately from the tray menu, or disable it in Module management. Text expansion continues to work when hints are off. To add an expansion, update `ExpansionCatalog` and the hotstring declarations in `TextExpander.ahk`.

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
- `modules/WindowTransfer.ahk` and `modules/WindowTextReader.ps1` — window text binding, reading, and transfer
- `modules/PathHelper.ahk` — path copying
- `modules/ExplorerQuickSwitch.ahk` — records the active Explorer directory every 300 ms for dialog navigation
- `modules/SelectionOpener.ahk` — retrieves Everything selections and opens selected items or their parent directories

## Releases

GitHub Actions and GitLab CI check the project, package a ZIP, and create a release when a `vX.Y.Z` tag is pushed. Release notes come from `docs/releases/vX.Y.Z.md` when present, or from commits since the previous version.

After committing to the target repository, create and push a tag, for example

```powershell
git tag v0.1.0
git push origin v0.1.0
```

Push the tag to GitLab and let the mirror sync GitHub. GitLab jobs require a runner tagged `gitlab-runner-93` that can use the configured container images. The ZIP contains the scripts, modules, and documentation and requires AutoHotkey v2.

## Notes

- The always-on-top shortcut avoids the Windows 11 `Win + A` Quick Settings shortcut.
- Explorer shortcuts require an active Explorer window.
- `Ctrl + G` works in active `#32770` dialogs. It uses `Alt + N` to focus the filename field, enters the recorded directory and presses Enter. Some applications may use incompatible dialogs. A tooltip appears if no valid directory has been recorded.
- Input methods and applications may affect text expansion. Shortcut declarations can be changed in their respective modules.
