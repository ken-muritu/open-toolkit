#!/usr/bin/env bash
# Removes only what the guardrail added. Values you changed after installing are kept.
set -euo pipefail
PY=$(command -v python3 >/dev/null && python3 -c "" 2>/dev/null && echo python3 || echo python)
SRC="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
DEST="$CLAUDE_DIR/guardrail"
"$PY" -I "$SRC/guardrail_settings.py" uninstall "$CLAUDE_DIR" "$DEST"
rm -rf "$DEST"
echo "Guardrail removed. Start a new Claude Code session."
