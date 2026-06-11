# Running the build loop

The repo is built by an autonomous loop: a worker `pi` completes one task from
`TASKS.md` per iteration until all boxes are checked.

## Prerequisites

- macOS with Xcode (latest, iOS 18.6 SDK) and an iOS 18.6 simulator
- `pi` CLI on PATH (the agent that runs the loop)
- `bun` for the CLI and protocol tooling
- `git`, `tmux`

## Start

From the repo root:

```bash
./scripts/start-loop.sh      # runs the loop inside a tmux session, visible
```

or run it in the foreground:

```bash
./scripts/run-loop.sh
```

Attach to the tmux session to watch:

```bash
tmux attach -t insider-debugger
```

## How it works

- `scripts/run-loop.sh` loops while `TASKS.md` still has an unchecked `- [ ]`.
- Each iteration runs a worker `pi` with the prompt in `docs/WORKER_PROMPT.md`,
  using a persistent session file `.pi-loop-session` so context carries over.
- The worker picks the first unchecked task, implements it, builds, tests,
  marks it `- [x]`, and commits.
- If the worker hits a blocker it appends a line to `docs/BLOCKERS.md` and stops
  without checking the task. The loop then halts for human input.
- `MAX_ITERS` (default 50) caps the number of iterations.

## Configuration

- `MODEL` env var: pass a model to the worker (default: pi's default).
- `MAX_ITERS` env var: change the iteration cap.

```bash
MODEL=anthropic/claude-sonnet-4 MAX_ITERS=30 ./scripts/run-loop.sh
```

## Operator checklist

- Review commits as they land (`git log --oneline`).
- If a task stalls or loops, open `docs/BLOCKERS.md`, resolve, then restart.
- The loop only commits. Push manually when you are happy.
