#!/usr/bin/env bash
# Start the build loop inside a visible tmux session.
set -euo pipefail

cd "$(dirname "$0")/.."
SESSION="insider-debugger"

if ! command -v tmux >/dev/null 2>&1; then
  echo "error: 'tmux' not found on PATH" >&2
  exit 127
fi

tmux kill-session -t "$SESSION" 2>/dev/null || true
tmux new-session -d -s "$SESSION" \
  "scripts/run-loop.sh; echo; echo '[loop finished, press enter to close]'; read"

echo "Loop started in tmux session '$SESSION'."
echo "Watch it:   tmux attach -t $SESSION"
echo "Stop it:    tmux kill-session -t $SESSION"
