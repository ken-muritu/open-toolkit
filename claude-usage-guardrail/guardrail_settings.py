#!/usr/bin/env python3
"""Adds or removes the guardrail's settings keys, hooks and CLAUDE.md block, touching nothing else.

usage: guardrail_settings.py install|uninstall <claude_dir> <script_dir> [<claude_md_source>]
"""
import json, os, shlex, sys

START, END = "<!-- usage-guardrail:start -->", "<!-- usage-guardrail:end -->"
KEYS = {"model": "sonnet", "autoCompactWindow": 300000, "maxEffortLevel": "high",
        "autoContinueAtUsageLimit": False}
ENV = {"CLAUDE_CODE_SUBAGENT_MODEL": "sonnet"}
HOOKS = [("UserPromptSubmit", None, "budget.py"), ("PreToolUse", "Agent", "agent_guard.py"),
         ("PreModelSwitch", ".*(fable|opus).*", "model_gate.py")]
MISSING = {"__missing__": True}


def read_json(path, default):
    if not os.path.exists(path):
        return default
    with open(path) as f:
        return json.load(f)  # invalid JSON raises before anything is changed


def write_atomic(path, text):
    tmp = f"{path}.{os.getpid()}.tmp"
    with open(tmp, "w") as f:
        f.write(text)
    os.replace(tmp, path)


def cmd(script_dir, name):
    # Hooks run through bash on every OS; use this interpreter's absolute path with forward slashes
    # (Windows has no python3, only a Microsoft Store stub under that name).
    py = sys.executable.replace("\\", "/") if os.name == "nt" else "python3"
    return f"{shlex.quote(py)} {shlex.quote(os.path.join(script_dir, name).replace(os.sep, '/'))}"


def ours(group, script_dir):
    return any(script_dir in str(h.get("command", "")) for h in (group or {}).get("hooks", []))


def strip_hooks(s, script_dir):
    hooks = s.get("hooks") or {}
    for event in list(hooks):
        hooks[event] = [g for g in hooks[event] if not ours(g, script_dir)]
        if not hooks[event]:
            del hooks[event]
    if "hooks" in s and not hooks:
        del s["hooks"]


def strip_block(text):
    if START in text and END in text:
        a, b = text.index(START), text.index(END) + len(END)
        text = (text[:a].rstrip("\n") + "\n" + text[b:].lstrip("\n")).strip("\n")
        return text + "\n" if text else ""
    return text


def install(claude_dir, script_dir, md_src):
    sp, prior_p, mdp = (os.path.join(claude_dir, n) for n in ("settings.json", "guardrail/prior.json", "CLAUDE.md"))
    existed = os.path.exists(sp)
    s = read_json(sp, {})
    prior = read_json(prior_p, None)
    if prior is None:  # first install: remember what we are about to replace
        # If prior.json was lost but the guardrail is already in settings, our own values are not "prior".
        reinstall = any(ours(g, script_dir) for gs in (s.get("hooks") or {}).values() for g in gs)
        def before(cur, mine):
            return MISSING if reinstall and cur == mine else cur
        prior = {"keys": {k: before(s.get(k, MISSING), KEYS.get(k)) for k in KEYS},
                 "env": {k: before((s.get("env") or {}).get(k, MISSING), v) for k, v in ENV.items()},
                 # After a lost prior.json we can't know, so keep the file on uninstall.
                 "settings_existed": existed or reinstall}
        sl = s.get("statusLine", MISSING)
        sl_ours = isinstance(sl, dict) and script_dir in str(sl.get("command", ""))
        prior["keys"]["statusLine"] = MISSING if reinstall and sl_ours else sl
        write_atomic(prior_p, json.dumps(prior, indent=2) + "\n")
    s.update(KEYS)
    s["statusLine"] = {"type": "command", "command": cmd(script_dir, "statusline.py"), "refreshInterval": 60}
    s.setdefault("env", {}).update(ENV)
    strip_hooks(s, script_dir)
    hooks = s.setdefault("hooks", {})
    for event, matcher, script in HOOKS:
        g = {"hooks": [{"type": "command", "command": cmd(script_dir, script)}]}
        if matcher:
            g["matcher"] = matcher
        hooks.setdefault(event, []).append(g)
    write_atomic(sp, json.dumps(s, indent=2) + "\n")
    old = open(mdp).read() if os.path.exists(mdp) else ""
    block = f"{START}\n{open(md_src).read().strip()}\n{END}\n"
    base = strip_block(old)
    write_atomic(mdp, (base.rstrip("\n") + "\n\n" if base.strip() else "") + block)


def uninstall(claude_dir, script_dir):
    sp, prior_p, mdp = (os.path.join(claude_dir, n) for n in ("settings.json", "guardrail/prior.json", "CLAUDE.md"))
    s = read_json(sp, {})
    prior = read_json(prior_p, {"keys": {}, "env": {}})
    for k in list(KEYS) + ["statusLine"]:
        was = prior["keys"].get(k, MISSING)
        if k == "statusLine":
            ours_now = script_dir in str((s.get(k) or {}).get("command", ""))
        else:
            ours_now = s.get(k, MISSING) == KEYS[k]
        if not ours_now:
            continue  # changed since install (e.g. by /model); leave the user's value alone
        if was == MISSING:
            s.pop(k, None)
        else:
            s[k] = was
    env = s.get("env") or {}
    for k, v in ENV.items():
        if env.get(k) == v:
            was = prior["env"].get(k, MISSING)
            if was == MISSING:
                env.pop(k, None)
            else:
                env[k] = was
    if "env" in s and not env:
        del s["env"]
    strip_hooks(s, script_dir)
    if os.path.exists(sp):
        if not s and prior.get("settings_existed") is False:
            os.remove(sp)  # the installer created this file; leave no empty {} behind
        else:
            write_atomic(sp, json.dumps(s, indent=2) + "\n")
    if os.path.exists(mdp):
        text = strip_block(open(mdp).read())
        if text.strip():
            write_atomic(mdp, text)
        else:
            os.remove(mdp)


if __name__ == "__main__":
    action, claude_dir, script_dir = sys.argv[1:4]
    if action == "install":
        install(claude_dir, script_dir, sys.argv[4])
    else:
        uninstall(claude_dir, script_dir)
