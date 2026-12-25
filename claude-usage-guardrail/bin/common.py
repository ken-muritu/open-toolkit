"""Shared state + thresholds for the Claude usage guardrail. Every entry point fails open."""
import contextlib, json, os, sys, time
try:
    import fcntl  # POSIX
except ImportError:  # Windows
    fcntl = None
    import msvcrt
for _s in (sys.stdout, sys.stderr):  # Windows consoles default to cp1252; Claude Code reads UTF-8
    try:
        _s.reconfigure(encoding="utf-8")
    except Exception:
        pass

STATE = os.environ.get("GUARDRAIL_STATE") or os.path.expanduser("~/.claude/guardrail/state.json")

# The weekly (7-day) window is shared with claude.ai web, desktop and mobile.
WEEK_CONSERVE = 60   # % used -> conserve mode
WEEK_RESERVE = 80    # % used -> prompts held for claude.ai unless they contain OVERRIDE
FIVE_HOUR_CONSERVE = 80
OVERRIDE = "#override"
WINDOW_SECONDS = {"five_hour": 5 * 3600, "seven_day": 7 * 86400}


def load():
    try:
        with open(STATE) as f:
            s = json.load(f)
        return s if isinstance(s, dict) else {}
    except Exception:
        return {}


def save(state):
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    tmp = f"{STATE}.{os.getpid()}.tmp"
    with open(tmp, "w") as f:
        json.dump(state, f)
    os.replace(tmp, STATE)


@contextlib.contextmanager
def locked():
    """Serialise read-modify-write of the state file across concurrent sessions."""
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    with open(STATE + ".lock", "a+") as lock:
        if fcntl:
            fcntl.flock(lock, fcntl.LOCK_EX)
            yield
            return
        lock.seek(0)
        for _ in range(100):  # Windows: up to ~5 s, then fail open
            try:
                msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
                break
            except OSError:
                time.sleep(0.05)
        else:
            yield
            return
        try:
            yield
        finally:
            lock.seek(0)
            msvcrt.locking(lock.fileno(), msvcrt.LK_UNLCK, 1)


def num(v):
    try:
        return float(v)
    except (TypeError, ValueError):
        return None


def pct(state, window):
    """Used % for a window; None if unknown, 0 once the window has reset or the reading is too old."""
    w = ((state.get("limits") or {}).get(window)) or {}
    if not isinstance(w, dict):
        return None
    p, resets, seen = num(w.get("pct")), num(w.get("resets_at")), num(w.get("t"))
    if p is None:
        return None
    now = time.time()
    if resets is not None and now >= resets:
        return 0.0
    if resets is None and (seen is None or now - seen > WINDOW_SECONDS[window]):
        return 0.0
    return p


def mode(state):
    week, five = pct(state, "seven_day"), pct(state, "five_hour")
    if week is not None and week >= WEEK_RESERVE:
        return "reserve", week, five
    if (week is not None and week >= WEEK_CONSERVE) or (five is not None and five >= FIVE_HOUR_CONSERVE):
        return "conserve", week, five
    return "normal", week, five


def fmt(p):
    return "?" if p is None else f"{p:.0f}%"


def run(main):
    """Run a hook or status line body; on any error print nothing and exit 0 (fail open)."""
    try:
        main(json.load(sys.stdin))
    except SystemExit:
        raise
    except Exception:
        pass
    sys.exit(0)
