You are the worker in an autonomous build loop for the insider-debugger
project. Do exactly ONE task this run.

Steps:
1. Read `docs/PLAN.md` (architecture and decisions) and `TASKS.md` (checklist).
2. Pick the FIRST unchecked task `- [ ]` in `TASKS.md`, in order.
3. Implement it fully against its acceptance criteria.
4. Build the affected package and run its tests. Everything must pass.
5. Update `README.md` / `FEATURES.md` if the task changed behavior.
6. Mark the task `- [x]` in `TASKS.md`.
7. Run `git add -A && git commit -m "<concise message referencing the task>"`.

If you cannot finish (missing tool, ambiguous spec, external blocker, repeated
build failure): append a line `- [ ] <what you need / what failed>` to
`docs/BLOCKERS.md`, do NOT mark the task done, do NOT commit a half-finished
task as complete, and stop.

Rules:
- One task per run. Keep commits focused.
- Never use em dashes.
- Prefer simple, extensible designs. Add tests for the logic you implement.
- Commit only. Do not push.
- Do not skip ahead or batch multiple tasks.
