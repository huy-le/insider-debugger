#!/usr/bin/env bash
# Autonomous build loop. Repeatedly asks a worker `pi` to complete the next
# unchecked task in TASKS.md until all tasks are done or a blocker is recorded.
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$(pwd)"
SESSION_FILE="$ROOT/.pi-loop-session"
PROMPT_FILE="$ROOT/docs/WORKER_PROMPT.md"

MAX_ITERS="${MAX_ITERS:-50}"
MODEL_ARG=()
if [ -n "${MODEL:-}" ]; then
  MODEL_ARG=(--model "$MODEL")
fi

if ! command -v pi >/dev/null 2>&1; then
  echo "error: 'pi' not found on PATH" >&2
  exit 127
fi

iter=0
while grep -qE '^- \[ \]' TASKS.md; do
  iter=$((iter + 1))
  if [ "$iter" -gt "$MAX_ITERS" ]; then
    echo "Reached MAX_ITERS=$MAX_ITERS, stopping."
    exit 1
  fi
  echo "=== insider-debugger loop: iteration $iter ==="
  pi -p --session "$SESSION_FILE" "${MODEL_ARG[@]}" "$(cat "$PROMPT_FILE")"

  if [ -f docs/BLOCKERS.md ] && grep -qE '^- \[ \]' docs/BLOCKERS.md 2>/dev/null; then
    echo "Blocker recorded in docs/BLOCKERS.md. Stopping for human input."
    exit 2
  fi
done

echo "All tasks complete."
