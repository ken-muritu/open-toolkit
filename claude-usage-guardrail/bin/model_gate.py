#!/usr/bin/env python3
"""PreModelSwitch: confirm before Fable (and Opus when conserving); refuse Fable when conserving."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common


def out(decision, reason):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreModelSwitch",
        "permissionDecision": decision, "permissionDecisionReason": reason}}))


def main(d):
    to = str(d.get("to_model") or "").lower()
    m, week, five = common.mode(common.load())
    ctx = int(common.num(d.get("context_tokens")) or 0)
    usage = f"week {common.fmt(week)}, 5h {common.fmt(five)}"
    if "fable" in to:
        if m != "normal":
            out("deny", f"Fable is off while usage is high ({usage}). Use /model opus for hard reasoning.")
        else:
            out("ask", f"Fable has its own weekly limit on Max and can bill usage credits. Switching re-sends ~{ctx // 1000}k tokens. "
                       f"Use it only for work Opus can't do ({usage}). Switch?")
    elif "opus" in to and m != "normal":
        out("ask", f"Usage is high ({usage}). Opus uses more quota than Sonnet; switching re-sends ~{ctx // 1000}k tokens. Switch?")


common.run(main)
