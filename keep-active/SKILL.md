---
name: keep-active
description: Install and manage the keep-active scripts on a Windows laptop (awake, terminal activity, pointer hover, watchdog). Use when asked to keep a remote Windows laptop active.
---
Follow GUIDE.md. Install with install.ps1 as the normal user in the interactive desktop session (never as a hidden/background process: hidden windows cannot move the pointer). Control via control.json (run|pause|stop). Verify with probe.ps1 output: one typer, one hover, heartbeats fresh. Never type or click outside the Activity tab.
