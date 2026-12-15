# open-toolkit

Small, self-contained tools and guides that anyone can follow from a terminal. No AI assistant needed.
Each folder is one tool with its own `GUIDE.md` (plain steps) and scripts. If you do use Claude Code, each folder also has a `SKILL.md` it can read.

| Tool | What it gives you | Start here |
|---|---|---|
| **remote-control** | Use a Windows laptop from your Linux laptop (terminal and full desktop), safely, from anywhere, over a private Tailscale link. | [remote-control/GUIDE.md](remote-control/GUIDE.md) |
| **keep-active** | Keep a Windows laptop awake and visibly active (typing in a terminal tab, pointer hover) while you use it remotely. | [keep-active/GUIDE.md](keep-active/GUIDE.md) |

More tools will be added here. Phone and laptop linking app: [Daelink](https://github.com/ken-muritu/daelink).

## Principles
- Nothing is opened to the public internet. Everything runs over [Tailscale](https://tailscale.com) (free for personal use).
- Key-based SSH only. No passwords stored anywhere in these scripts.
- Every script says what it changes and has an undo.

## Status
Early. The remote-control steps are in daily use by the author. The Windows setup script is syntax-checked and awaiting a clean-machine test. Please open an issue if a step fails.

MIT licensed.
