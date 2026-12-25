#!/usr/bin/env python3
"""Print live plan usage and the work mode, from the usage guardrail's state (written by its status line).

    python ~/.claude/skills/pro-work/scripts/usage.py      # one line, e.g. "5h 23% · week 41% · mode normal"
Exit code: 0 normal, 1 conserve, 2 reserve, 3 unknown (no fresh reading yet).
"""
import os, sys, time

GUARD = os.path.expanduser("~/.claude/guardrail")
sys.path.insert(0, GUARD)
try:
    import common  # the guardrail's shared thresholds and state reader
except Exception:
    print("usage guardrail not installed: run ~/.claude/skills/claude-usage-guardrail/install.sh")
    sys.exit(3)

state = common.load()
five, week = common.pct(state, "five_hour"), common.pct(state, "seven_day")
if five is None and week is None:
    print("no live usage reading yet (the status line records it after the first prompt)")
    sys.exit(3)
mode = common.mode(state)[0]
ages = [v.get("t", 0) for v in (state.get("limits") or {}).values()]
age = int((time.time() - max(ages)) / 60) if ages else None
advice = {
    "normal": "work normally",
    "conserve": "no forks or parallel agents; haiku/sonnet only; stop at a clean checkpoint",
    "reserve": "held for claude.ai: only the owner's #override",
}.get(mode, "")
print(f"5h {common.fmt(five)} · week {common.fmt(week)} · mode {mode}"
      + (f" · reading {age} min old" if age is not None else "") + (f" · {advice}" if advice else ""))
sys.exit({"normal": 0, "conserve": 1, "reserve": 2}.get(mode, 3))
