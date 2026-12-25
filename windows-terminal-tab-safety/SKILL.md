---
name: windows-terminal-tab-safety
description: Stop accidentally closing Windows Terminal tabs (PowerShell, CMD, WSL) that hold running Claude sessions. Hides the tab close button, unbinds close-tab shortcuts, confirms window close, restores tabs on reopen, and adds rename/colour/reopen-closed-tab shortcuts as a stand-in for pinning. Use for "remove the X on terminal tabs", "I keep closing sessions by mistake", "pin a terminal tab", or after a Windows reinstall.
---

# Windows Terminal tab safety

Set up 2026-11-26 on Windows Terminal 1.25.3131, after tabs holding live Claude sessions kept getting closed.
Settings file: `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json`
(Terminal hot-reloads it, so running sessions are not touched.)

## Apply
```bash
python windows-terminal-tab-safety/scripts/apply.py          # backs up settings.json, then applies
python windows-terminal-tab-safety/scripts/apply.py --check  # show current state only
```

## What it sets (all names verified against https://aka.ms/terminal-profiles-schema)
| Setting | Value | Effect |
|---|---|---|
| theme `No tab close` → `tab.showCloseButton` | `never` (enum: always, hover, never, activeOnly) | no ✕ on any tab |
| `warning.confirmCloseAllTabs` | `true` | window ✕ asks before closing all tabs |
| `firstWindowPreference` | `persistedLayoutAndContent` | window reopens with same tabs, folders and text |
| keys `ctrl+shift+w`, `ctrl+f4` | `id: null` | close-tab/pane shortcuts unbound |
| `alt+shift+r` | `openTabRenamer` | rename tab (a renamed tab keeps its name) |
| `alt+shift+c` | `openTabColorPicker` | colour tab |
| `ctrl+shift+t` | `restoreLastClosed` | reopen last closed tab (replaces default new-tab; use + or Ctrl+Shift+1/2) |

## Limits (be honest with the user)
- **No real pinning**: the schema has no pin option. Rename and colour are the stand-in.
- Tabs can still close via right-click → Close tab, typing `exit`, or possibly middle-click (no setting found for that).
- A restored tab restores the shell, not the Claude process: run `claude --resume` in it.

## Rollback
Copy back the newest `settings.json.bak-*` next to settings.json.
