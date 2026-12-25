#!/usr/bin/env bash
# Installs the usage guardrail into ~/.claude. Safe to re-run (e.g. after a live-boot restore).
set -euo pipefail
PY=$(command -v python3 >/dev/null && python3 -c "" 2>/dev/null && echo python3 || echo python)
SRC="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
DEST="$CLAUDE_DIR/guardrail"
# Fail before changing anything if settings.json is not valid JSON.
[ ! -f "$CLAUDE_DIR/settings.json" ] || "$PY" -I -c 'import json,sys; json.load(open(sys.argv[1]))' "$CLAUDE_DIR/settings.json"
mkdir -p "$DEST"
cp "$SRC"/bin/*.py "$DEST"/ && chmod +x "$DEST"/*.py
"$PY" -I "$SRC/guardrail_settings.py" install "$CLAUDE_DIR" "$DEST" "$SRC/CLAUDE.md"
echo "Installed. Start a new Claude Code session to pick it up."
