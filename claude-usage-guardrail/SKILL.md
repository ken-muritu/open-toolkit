---
name: claude-usage-guardrail
description: Keeps your Claude Max quota from running out. It routes work to the cheapest adequate model (Haiku/Sonnet/Opus, Fable only on request), compacts context at 300k, turns off auto-continue at usage limits, and holds the last 20% of the weekly limit for claude.ai chat, using live usage % from the status line. Use for "install/restore the usage guardrail", "why was my prompt held", "#override", "conserve mode", "change the usage thresholds", or after a live-boot restore.
---

# Claude usage guardrail

`GUARDRAIL.md` is the approved design (2026-10-09) and has the evidence behind it.

- Install or restore: `./install.sh`, then start a new Claude Code session. It is safe to re-run.
- Remove: `./uninstall.sh`. It removes only what the guardrail added.
- Thresholds are at the top of `bin/common.py` (conserve 60% weekly or 80% 5-hour; reserve 80% weekly).
- `#override` in a prompt gets past the reserve hold. Delete `~/.claude/guardrail/state.json` to clear stale readings, and always after `/login` to another account (a running session keeps the old account's usage).
