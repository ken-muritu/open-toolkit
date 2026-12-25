<h1 align="center">open-toolkit</h1>
<p align="center">Tools, guides and Claude Code skills from real work. By <a href="https://linktr.ee/muri_tuu"><b>Kennedy Muritu</b></a> · <a href="https://www.daelus.co.ke"><b>Daelus</b></a>.</p>

<p align="center">
  <a href="https://linktr.ee/muri_tuu"><img src="https://img.shields.io/badge/Linktree-14532d?style=for-the-badge&logo=linktree&logoColor=white" alt="Linktree"></a>
  <a href="https://www.muritu.top"><img src="https://img.shields.io/badge/muritu.top-111111?style=for-the-badge&logo=googlechrome&logoColor=white" alt="Portfolio"></a>
  <a href="https://www.daelus.co.ke"><img src="https://img.shields.io/badge/Daelus-111111?style=for-the-badge" alt="Daelus"></a>
  <a href="https://www.youtube.com/@muri_tuu"><img src="https://img.shields.io/badge/YouTube-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="YouTube"></a>
  <a href="https://x.com/muri_tuu"><img src="https://img.shields.io/badge/X-000000?style=for-the-badge&logo=x&logoColor=white" alt="X"></a>
  <a href="https://www.instagram.com/muri_tuu"><img src="https://img.shields.io/badge/Instagram-E4405F?style=for-the-badge&logo=instagram&logoColor=white" alt="Instagram"></a>
  <a href="https://github.com/ken-muritu"><img src="https://img.shields.io/badge/GitHub-24292f?style=for-the-badge&logo=github&logoColor=white" alt="GitHub"></a>
</p>

## Tools
Plain steps you can follow from a terminal. No AI needed.

| Tool | What you get |
|---|---|
| [**remote-control**](remote-control/GUIDE.md) | Use a Windows laptop from a Linux laptop, terminal and full desktop, over a private Tailscale link |
| [**keep-active**](keep-active/GUIDE.md) | Keep a Windows laptop awake and visibly active while you use it remotely |

## Skills
Copy a folder into `~/.claude/skills/`.

| Skill | What it does |
|---|---|
| [**clipping**](clipping/GUIDE.md) | Turn a long video into a captioned, credited short (guide works without AI) |
| [**android-phone-control**](android-phone-control/SKILL.md) | Mirror and control an Android phone from Windows |
| [**android-home-screen-organizer**](android-home-screen-organizer/SKILL.md) | Sort a Samsung home screen into folders over adb |
| [**slow-charge-fix**](slow-charge-fix/SKILL.md) | Find out why a Linux laptop charges slowly |
| [**windows-terminal-tab-safety**](windows-terminal-tab-safety/SKILL.md) | Stop closing terminal tabs by mistake |
| [**x-post-raw-collection**](x-post-raw-collection/SKILL.md) | Save X posts, media and links for study |
| [**canva-sales-poster**](canva-sales-poster/SKILL.md) | Product poster in Canva, plus WhatsApp Status and print versions |
| [**oci-public-instance-networking**](oci-public-instance-networking/SKILL.md) | Why you cannot reach your Oracle Cloud server, layer by layer |
| [**token-economy**](token-economy/SKILL.md) | Full-quality work with fewer tokens |
| [**pro-work**](pro-work/SKILL.md) | One working standard: no assumptions, proof before "done", no filler |
| [**claude-usage-guardrail**](claude-usage-guardrail/SKILL.md) | Hooks and a status line that stop you running out of Claude quota |

Related: [Daelink](https://github.com/ken-muritu/daelink), one-click phone mirroring from a Linux laptop.

## Clipping, in eight steps
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/steps-dark.svg">
  <img alt="Find, pick, cut, caption, sound, credit, check, learn" src="assets/steps-light.svg" width="100%">
</picture>

## What it did on our channel
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/youtube-dark.svg">
  <img alt="30 videos over 1,000 views, 453k views in total, 13 over 10,000, best 126k" src="assets/youtube-light.svg" width="100%">
</picture>
<sub>Public videos over 1,000 views on <a href="https://www.youtube.com/@muri_tuu">@muri_tuu</a>, 25 December 2026. Lessons and caveats: <a href="clipping/GUIDE.md">clipping guide</a>.</sub>

## Ground rules
- The remote tools open nothing to the public internet. They run over [Tailscale](https://tailscale.com) (free for personal use).
- Key-based SSH only. No passwords stored in these scripts.
- Read a script before you run it. Some change your system.
- Status: early. The remote-control steps are in daily use; the Windows setup script is syntax-checked and awaiting a clean-machine test. Open an issue if a step fails.

---
Made by **[Kennedy Muritu](https://linktr.ee/muri_tuu)** · [Daelus](https://www.daelus.co.ke), Nairobi. MIT licensed.
