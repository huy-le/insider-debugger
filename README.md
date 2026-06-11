# insider-debugger

A headless [FLEX](https://github.com/FLEXTool/FLEX). The same iOS runtime
introspection power (object/class inspection, dynamic method calls, view
hierarchy, file/UserDefaults/keychain/SQLite browsing, network logs) exposed
through a **server API that runs inside the iOS Simulator app**, so you can
debug from your Mac by calling that API.

The first client is a **TypeScript CLI**. The wire contract is a language
neutral **OpenAPI** spec, so a webapp or Mac app can reuse it later.

## Status

Scaffolding stage. The implementation is built by an autonomous task loop.
See `TASKS.md` for the checklist and `docs/LOOP.md` for how to run it.

## How it works

```
+-------------------+        HTTP / WebSocket        +-----------------------+
|  Mac client       |  ---------------------------> |  iOS Simulator app    |
|  (TS CLI first)   |  <--------------------------- |  + IDAgent (server)   |
+-------------------+         localhost              |  + vendored FLEX      |
                                                     +-----------------------+
```

A developer adds the `IDAgent` Swift package to their app and calls
`InsiderDebugger.start()` in debug builds. The agent boots a local
[FlyingFox](https://github.com/swhitty/FlyingFox) server that bridges to the
vendored FLEX runtime utilities and answers requests from the Mac client.

## Layout

```
insider-debugger/
  vendor/FLEX/          cloned FLEX source (vendored, MIT, its LICENSE kept)
  ios/                  Swift Package: IDAgentCore (cross-platform) + IDAgent (iOS)
    Examples/DemoApp/   sample app integrating IDAgent, used by e2e tests
  cli/                  TypeScript client + commands (Bun)
  protocol/             OpenAPI contract (source of truth) + generated TS types
  test/                 end to end harness (boot sim, install app, assert API)
  docs/                 plan, loop instructions, contributing
```

## Key decisions

See `docs/PLAN.md` for the full rationale. Summary:

- **CLI in TypeScript** (Bun). Contract stays language neutral via OpenAPI.
- **FLEX is vendored** into the repo (MIT), so we can trim its non-UI utilities.
- **FlyingFox** server inside the agent (HTTP now, WebSocket for streams).
- **iOS 18.6** deployment target.
- **Auth: shared token, off by default.** Enforced only if a token is set.
- **Protocol contract: OpenAPI** in `protocol/openapi.yaml`, TS types generated.

## License

MIT for this project (see `LICENSE`). Vendored FLEX keeps its own license under
`vendor/FLEX`.
