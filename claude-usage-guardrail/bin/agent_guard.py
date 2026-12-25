#!/usr/bin/env python3
"""PreToolUse(Agent): keeps subagents off Fable, off Opus when conserving, and puts built-in Explore/Plan on cheap models."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common

# Built-ins that ignore CLAUDE_CODE_SUBAGENT_MODEL and would otherwise run on the main session's model.
BUILTIN_DEFAULTS = {"explore": "haiku", "plan": "sonnet"}


def main(d):
    ti = d.get("tool_input")
    if not isinstance(ti, dict):
        return
    m, week, five = common.mode(common.load())
    kind = str(ti.get("subagent_type") or "").lower()
    model = str(ti.get("model") or "").lower()
    if kind == "fork":
        if m != "normal":
            print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny",
                "permissionDecisionReason": f"[usage guardrail] Forks copy the whole conversation and run on the main model; "
                f"blocked in {m} mode (week {common.fmt(week)}, 5h {common.fmt(five)}). "
                "Use a fresh subagent with model haiku or sonnet and a short brief."}}))
        return
    if not model:
        new = BUILTIN_DEFAULTS.get(kind)  # other agents keep their own frontmatter or CLAUDE_CODE_SUBAGENT_MODEL
    elif "fable" in model:
        new = "opus" if m == "normal" else "sonnet"
    elif "opus" in model and m != "normal":
        new = "sonnet"
    else:
        new = None
    if not new:
        return
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "updatedInput": dict(ti, model=new),
        "additionalContext": f"[usage guardrail] Subagent model set to {new} (requested: {model or 'none'}, mode: {m})."}}))


common.run(main)
