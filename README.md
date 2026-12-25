# open-toolkit

Small, self-contained tools, guides and Claude Code skills. Each folder is one of them.

| Tool | What it gives you | Start here |
|---|---|---|
| **remote-control** | Use a Windows laptop from your Linux laptop (terminal and full desktop), safely, from anywhere, over a private Tailscale link. | [remote-control/GUIDE.md](remote-control/GUIDE.md) |
| **keep-active** | Keep a Windows laptop awake and visibly active (typing in a terminal tab, pointer hover) while you use it remotely. | [keep-active/GUIDE.md](keep-active/GUIDE.md) |

## Skills for Claude Code
Copy a folder into `~/.claude/skills/`. Each has a `SKILL.md`; the clipping one also has a `GUIDE.md` you can follow without any AI.

| Skill | What it does |
|---|---|
| [clipping](clipping/GUIDE.md) | Turn a long video into a captioned, credited short |
| [android-phone-control](android-phone-control/SKILL.md) | Mirror and control an Android phone from Windows |
| [android-home-screen-organizer](android-home-screen-organizer/SKILL.md) | Sort a Samsung home screen into folders over adb |
| [slow-charge-fix](slow-charge-fix/SKILL.md) | Work out why a Linux laptop charges slowly |
| [windows-terminal-tab-safety](windows-terminal-tab-safety/SKILL.md) | Stop closing terminal tabs by mistake |
| [x-post-raw-collection](x-post-raw-collection/SKILL.md) | Save X posts, media and links for study |
| [token-economy](token-economy/SKILL.md) | Full-quality work with fewer tokens |

More tools will be added here. Phone and laptop linking app: [Daelink](https://github.com/ken-muritu/daelink).

## Principles
- The remote tools open nothing to the public internet. They run over [Tailscale](https://tailscale.com) (free for personal use).
- Key-based SSH only. No passwords stored anywhere in these scripts.
- Read a script before you run it; some change your system.

## Status
Early. The remote-control steps are in daily use by the author. The Windows setup script is syntax-checked and awaiting a clean-machine test. Please open an issue if a step fails.

MIT licensed.
