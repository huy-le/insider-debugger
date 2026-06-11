# Features

Status legend: [ ] planned, [~] in progress, [x] done.

## Agent (in-app server)

- [ ] Start/stop server with optional shared token auth (off by default)
- [ ] `/ping` health check and `/info` (app, device, agent version)
- [ ] Class and object introspection (ivars, properties, methods)
- [ ] Dynamic method invocation with safe argument encoding
- [ ] View hierarchy dump and screenshot
- [ ] Filesystem browser (app sandbox)
- [ ] NSUserDefaults browser
- [ ] Keychain browser
- [ ] SQLite browser
- [ ] Network request log stream (WebSocket)

## CLI (Mac client)

- [ ] Connect to a running agent (host, port, token)
- [ ] `ping`, `info`
- [ ] `inspect` objects and classes
- [ ] `call` a method dynamically
- [ ] `views` hierarchy and screenshot
- [ ] `fs`, `defaults`, `keychain`, `sqlite` browsers
- [ ] `net` live network log

## Contract and tooling

- [ ] OpenAPI spec as source of truth
- [ ] Generated TS types for the CLI
- [ ] End to end test harness against a sample app
