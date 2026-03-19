#!/bin/bash
# Site Log — local HTTP server launcher
# Needed for File System Access API (auto-sync to Claude memory)
# Usage: ./start-sitelog.sh

DIR="$(cd "$(dirname "$0")" && pwd)"
PORT=3030
URL="http://localhost:$PORT/daily-log.html"

# Check if already running
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1; then
  echo "Server already running on port $PORT"
  open "$URL"
  exit 0
fi

echo "Starting Site Log at $URL"
echo "Press Ctrl+C to stop."

# Open browser after short delay
(sleep 1 && open "$URL") &

# Serve from the projects directory
cd "$DIR"
python3 -m http.server $PORT
