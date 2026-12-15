---
name: remote-control
description: Set up and use safe remote control of a Windows laptop from a Linux laptop over Tailscale + SSH + Remote Desktop. Use when asked to set up, check or fix remote access to a Windows machine.
---
Follow GUIDE.md. Scripts: windows/setup.ps1 (run as admin on the Windows machine, never print the key's private half), linux/remote (add, key, ssh, desktop, put, get, doctor).
Rules: never open ports to the public internet; keep SSH key-only; always run `remote doctor <name>` before and after changes and report its output; ask before running anything with -Undo.
