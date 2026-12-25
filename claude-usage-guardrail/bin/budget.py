#!/usr/bin/env python3
"""UserPromptSubmit: adds conserve rules, or holds the weekly reserve for claude.ai."""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common


def main(d):
    prompt = (d.get("prompt") or "").lstrip()
    if re.match(r"/[A-Za-z][\w:.-]*(\s|$)", prompt):
        return  # never get in the way of /model, /clear, /usage and other commands (paths like /home/x still count)
    state = common.load()
    m, week, five = common.mode(state)
    if m == "reserve" and common.OVERRIDE not in prompt:
        print(json.dumps({"decision": "block", "reason":
            f"Weekly usage is at {common.fmt(week)}. The last {100 - common.WEEK_RESERVE}% is kept for claude.ai chat. "
            f"Add {common.OVERRIDE} to the prompt to use Claude Code anyway."}))
        return
    if m == "normal":
        return
    msg = (f"[usage guardrail] CONSERVE MODE: week {common.fmt(week)}, 5h {common.fmt(five)}. "
           "Spawn no forks and no parallel subagents; run subagents on haiku or sonnet only; "
           "keep tool output small (head/grep/tail); finish the current step and stop at a clean checkpoint "
           "instead of starting new large work.")
    model = (((state.get("sessions") or {}).get(d.get("session_id")) or {}).get("model") or "").lower()
    if "opus" in model or "fable" in model:
        msg += f" The session is on {model}: tell the user once, in one line, to consider /model sonnet."
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "UserPromptSubmit", "additionalContext": msg}}))


common.run(main)
