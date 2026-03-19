#!/bin/bash
# Memory sync watcher
# Watches ~/Downloads/ (or any folder you pick in the app) for
# project_buttermilk_sitelog.md and copies it to Claude's memory folder.
#
# Run once: bash sync-memory.sh
# Or install as a background service: bash sync-memory.sh --install

WATCH_DIR="$HOME/Downloads"
MEMORY_DIR="$HOME/.claude/projects/-Users-grantgulker/memory"
FILENAME="project_buttermilk_sitelog.md"
TARGET="$MEMORY_DIR/$FILENAME"

install_launchagent() {
  PLIST="$HOME/Library/LaunchAgents/com.grantgulker.sitelog-sync.plist"
  SCRIPT_PATH="$(cd "$(dirname "$0")" && pwd)/sync-memory.sh"

  cat > "$PLIST" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.grantgulker.sitelog-sync</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$SCRIPT_PATH</string>
    </array>
    <key>StartInterval</key>
    <integer>60</integer>
    <key>RunAtLoad</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/tmp/sitelog-sync.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/sitelog-sync.log</string>
</dict>
</plist>
EOF

  launchctl load "$PLIST" 2>/dev/null
  echo "✓ Installed — syncs every 60 seconds automatically."
  echo "  To uninstall: launchctl unload $PLIST && rm $PLIST"
  exit 0
}

# ── Install mode ──
if [[ "$1" == "--install" ]]; then
  install_launchagent
fi

# ── One-shot / daemon mode ──
echo "Watching $WATCH_DIR for $FILENAME ..."
mkdir -p "$MEMORY_DIR"

while true; do
  SRC="$WATCH_DIR/$FILENAME"
  if [[ -f "$SRC" ]]; then
    # Only copy if source is newer than destination
    if [[ ! -f "$TARGET" ]] || [[ "$SRC" -nt "$TARGET" ]]; then
      cp "$SRC" "$TARGET"
      TIMESTAMP=$(date "+%H:%M:%S")
      echo "[$TIMESTAMP] Synced → $TARGET"
    fi
  fi
  sleep 30
done
