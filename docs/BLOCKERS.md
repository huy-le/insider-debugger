# Blockers

The worker appends a `- [ ] <description>` line here when it cannot finish a
task and needs human input. The loop halts while any unchecked blocker exists.
Resolve the item, remove or check it, then restart the loop.
