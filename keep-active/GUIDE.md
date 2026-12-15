# keep-active: keep a Windows laptop awake and visibly busy while you use it remotely

Use it with [remote-control](../remote-control/GUIDE.md) when you leave a laptop at home or school and still want it awake, signed in and showing a working terminal. It is for your own machine.

## Install (on the Windows laptop, in a normal PowerShell, signed in to the desktop)
1. Install **Windows Terminal** from the Microsoft Store if you do not have it.
2. Download this repo (ZIP) onto the laptop, open PowerShell in the `keep-active` folder:
```
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
```
A terminal window titled `Activity-1` opens and starts typing read-only commands (`ls`, `git status`, `hostname`...) every few seconds. The pointer hovers over open windows. Every 30 minutes the tab is replaced with a fresh one.

## Control
Edit `%USERPROFILE%\keepalive\control.json`:
- `"mode":"pause"` stops activity (and lets the laptop sleep); `"run"` resumes within a minute; `"stop"` ends the scripts for good.
- `rotateMinutes` sets how often the tab is swapped.
Remove everything: `.\install.ps1 -Remove`.

## What it will and will not do
- Types only inside its own `Activity-N` tab, only read-only commands. Never clicks, never closes anything but its own old tab.
- Steps aside while you are using the keyboard or mouse.
- Cannot work while the screen is **locked** (Windows blocks all input then). Stay signed in; turn off "require sign-in after sleep" if you can.
- Needs a signed-in desktop session. After a reboot it starts again once you sign in.
- A watchdog (every 5 minutes) restarts anything that stops. Logs and heartbeats are in the same folder (`typer.log`, `hb-typer.json`).

## Optional: a watcher on your Linux laptop
`remote ssh win "powershell -File %USERPROFILE%\keepalive\probe.ps1"` prints one line of JSON health (processes, last heartbeat, shell count). Run it from a cron/systemd timer and alert on anything unexpected.
