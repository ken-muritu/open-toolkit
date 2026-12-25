#!/usr/bin/env python3
"""Status line: shows model, context size and plan usage; records usage for the hooks."""
import os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common


def changed(session, window, reading):
    """True when this session reports new numbers for the window, i.e. after a real API response.

    Idle sessions keep re-sending their last reading on every refresh; those repeats are ignored so they
    can't overwrite fresher numbers from another session. A session's first reading always counts, so a
    new session after an account switch replaces the old account's numbers even when they are lower.
    """
    key = [common.num(reading.get("used_percentage")), common.num(reading.get("resets_at"))]
    last = session.setdefault("last", {})
    if key[0] is None or last.get(window) == key:
        return False
    last[window] = key
    return True


def main(d):
    now = time.time()
    model = d.get("model") or {}
    try:
        with common.locked():
            state = common.load()
            limits = state.setdefault("limits", {})
            if not isinstance(limits, dict):
                limits = state["limits"] = {}
            sessions = state.setdefault("sessions", {})
            if not isinstance(sessions, dict):
                sessions = state["sessions"] = {}
            sid = str(d.get("session_id") or "unknown")
            session = sessions.get(sid) if isinstance(sessions.get(sid), dict) else {}
            session.update({"model": model.get("id"), "t": now})
            sessions[sid] = session
            rl = d.get("rate_limits") or {}
            for w in ("five_hour", "seven_day"):
                r = rl.get(w)
                if isinstance(r, dict) and changed(session, w, r):
                    limits[w] = {"pct": common.num(r.get("used_percentage")),
                                 "resets_at": common.num(r.get("resets_at")), "t": now}
            for k in [k for k, v in sessions.items()
                      if now - (common.num((v or {}).get("t") if isinstance(v, dict) else None) or 0) > 3 * 86400]:
                del sessions[k]
            common.save(state)
    except Exception:
        state = {}
    cw = d.get("context_window") or {}
    used, size = common.num(cw.get("used_percentage")), common.num(cw.get("context_window_size"))
    ctx = f"{used * size / 100 / 1000:.0f}k" if used is not None and size else "–"
    m, week, five = common.mode(state)
    flag = {"normal": "", "conserve": " · CONSERVE", "reserve": " · WEB RESERVE"}[m]
    print(f"{model.get('display_name', '?')} · ctx {ctx} · 5h {common.fmt(five)} · week {common.fmt(week)}{flag}")


common.run(main)
