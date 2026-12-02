#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/../rex"
DEST_DIR="$HOME/.config/rex"

mkdir -p "$DEST_DIR"
cp -f "$SOURCE_DIR/init.lua" "$SOURCE_DIR/pane-titles.lua" "$SOURCE_DIR/watch-pane-titles.lua" "$DEST_DIR/"
echo "Rex configuration copied to $DEST_DIR"

# A separate process is required: init.lua cannot register event handlers.
# launchd starts it at login and restarts it if Rex disconnects or it exits.
if [[ "$(uname -s)" == "Darwin" ]]; then
  REX_BIN="$(command -v rex)"
  AGENT_LABEL="com.azadhai.rex-pane-titles"
  PLIST="$HOME/Library/LaunchAgents/$AGENT_LABEL.plist"
  LOG_DIR="$HOME/Library/Logs/Rex"
  mkdir -p "$(dirname "$PLIST")" "$LOG_DIR"
  python3 - "$PLIST" "$REX_BIN" "$DEST_DIR" "$LOG_DIR" "$AGENT_LABEL" <<'PY'
import plistlib
import sys

path, rex, config, logs, label = sys.argv[1:]
with open(path, "wb") as output:
    plistlib.dump({
        "Label": label,
        "ProgramArguments": [rex, "do", config + "/watch-pane-titles.lua", "--all"],
        "WorkingDirectory": config,
        "RunAtLoad": True,
        "KeepAlive": True,
        "ThrottleInterval": 10,
        "StandardOutPath": logs + "/pane-titles.log",
        "StandardErrorPath": logs + "/pane-titles-error.log",
    }, output)
PY
  DOMAIN="gui/$(id -u)"
  if launchctl print "$DOMAIN/$AGENT_LABEL" >/dev/null 2>&1; then
    launchctl bootout "$DOMAIN/$AGENT_LABEL"
  fi
  launchctl bootstrap "$DOMAIN" "$PLIST"
  echo "Automatic pane titles enabled ($AGENT_LABEL)."
else
  echo "Run 'rex do $DEST_DIR/watch-pane-titles.lua --all' as a background service for automatic titles."
fi

echo "Choose Reload Config in Rex to apply init.lua changes."
