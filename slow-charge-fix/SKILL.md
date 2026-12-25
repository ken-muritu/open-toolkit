---
name: slow-charge-fix
description: Diagnose a laptop that is plugged in but not charging or charging very slowly (Pop!_OS/System76 + USB-C PD, ThinkPad 20Q1 verified), and speed up charging safely on a live session by switching to the power-saving profile. Use when the user says the charger "isn't charging", battery stays low on AC, or asks to charge faster.
---

# Slow / not-charging laptop (live-session safe)

Verified 2026-10-12: ThinkPad 20Q1, Pop!_OS COSMIC, passwordless sudo. Charger offered only 5V3A / 9V2.77A / 12V2.1A / PPS 3.3-11V (no 15/20V), so the laptop got ~15-25 W; a fuzzing python3 + Brave at ~100% CPU consumed it all (battery "Not charging", then ~1 W). Switching to the battery profile (CPU max 50%, no turbo, ~800 MHz) raised charge rate from ~0-1 W to ~8-9 W within 30 s with the session untouched.

## Steps
1. Read-only first: `bin/charge-assist.sh status` (battery state/rate, the charger's PD offers from `/sys/class/typec/port0-partner/usb_power_delivery/source-capabilities`, top CPU hogs). Also `/sys/class/power_supply/BAT0` status/power_now, and charge thresholds (`system76-power charge-thresholds`) to rule out a limit.
2. If the charger offers nothing at 15/20 V: it is too weak for the laptop. Real fix = 45-65 W USB-C PD charger (or original adapter) + 60 W-rated cable. Tell the user honestly; do not claim software fixes it.
3. While waiting: `bin/charge-assist.sh on` (saves the previous profile, sets `system76-power profile battery`). Re-check with `status` after ~30 s; energy_now should climb.
4. When charged / on a good charger: `bin/charge-assist.sh off` restores the saved profile (default Balanced).

## Rules
- Never kill the user's processes (other sessions, fuzzers, Brave) to free power; only report them. Never touch the live session's services.
- `system76-power profile battery` prints "failed to set scsi host profiles ... host3" - harmless, CPU/EPP part still applies; the script hides it.
- Needs `sudo -n`. Verify `system76-power profile` shows `Battery  CPU: 9% - 50%, No Turbo` after `on`.
- Battery health context: check `cycle_count` and `energy_full / energy_full_design` (954 cycles, ~86% here) so a worn battery is not blamed on the charger.
