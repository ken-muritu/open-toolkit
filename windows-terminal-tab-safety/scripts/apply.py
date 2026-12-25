"""Apply Windows Terminal tab-safety settings (idempotent).

Usage:  python apply.py            # apply (backs up settings.json first)
        python apply.py --check    # show what is set, change nothing
"""
import json, os, shutil, sys, time

SETTINGS = os.path.expandvars(
    r"%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json")
THEME = "No tab close"
ACTIONS = [
    {"id": "User.RenameTab", "command": "openTabRenamer"},
    {"id": "User.ColorTab", "command": "openTabColorPicker"},
    {"id": "User.RestoreClosed", "command": "restoreLastClosed"},
]
BIND = {"alt+shift+r": "User.RenameTab", "alt+shift+c": "User.ColorTab",
        "ctrl+shift+t": "User.RestoreClosed",
        "ctrl+shift+w": None, "ctrl+f4": None}  # None = unbind (close tab/pane)


def main():
    d = json.load(open(SETTINGS, encoding="utf-8"))
    if "--check" in sys.argv:
        print("theme:", d.get("theme"), "| firstWindowPreference:", d.get("firstWindowPreference"),
              "| confirmCloseAllTabs:", d.get("warning.confirmCloseAllTabs"))
        print("keys:", {k.get("keys"): k.get("id") for k in d.get("keybindings", [])})
        return
    shutil.copy(SETTINGS, SETTINGS + time.strftime(".bak-%Y%m%d-%H%M%S"))
    d["themes"] = [t for t in d.get("themes", []) if t.get("name") != THEME] + [
        {"name": THEME, "window": {"applicationTheme": "dark"}, "tab": {"showCloseButton": "never"}}]
    d["theme"] = THEME
    d["warning.confirmCloseAllTabs"] = True
    d["firstWindowPreference"] = "persistedLayoutAndContent"
    ids = {a["id"] for a in ACTIONS}
    d["actions"] = [a for a in d.get("actions", []) if a.get("id") not in ids] + ACTIONS
    kb = [k for k in d.get("keybindings", []) if k.get("keys") not in BIND]
    d["keybindings"] = kb + [{"id": v, "keys": k} for k, v in BIND.items()]
    json.dump(d, open(SETTINGS, "w", encoding="utf-8"), indent=4)
    print("applied; Windows Terminal reloads settings automatically")


if __name__ == "__main__":
    main()
