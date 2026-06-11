# Plan

This is the canonical reference for the build loop. The worker reads this plus
`TASKS.md` each iteration.

## Goal

Build a headless FLEX: expose iOS runtime introspection through a server that
runs inside the Simulator app, and drive it from a Mac client. First client is a
TypeScript CLI. The contract is language neutral so a webapp or Mac app can
reuse it later.

## Decisions

| ID | Decision | Rationale |
|----|----------|-----------|
| D1 | Vendor FLEX into the repo under `vendor/FLEX` (MIT, keep its LICENSE, drop its `.git`). Depend on it via a local SPM path. | Head start on the hard runtime work. We can trim its non-UI utilities and modify freely. |
| D2 | FlyingFox as the embedded server. | Modern async Swift, cross-platform, has WebSocket for streaming. |
| D3 | CLI in TypeScript (Bun). | Fast to build a rich CLI. Contract stays language neutral. |
| D4 | Injection model: developer adds the `IDAgent` SPM package and calls `InsiderDebugger.start()` in debug builds. | Mirrors `FLEXManager`, minimal integration. |
| D5 | Protocol contract: OpenAPI in `protocol/openapi.yaml` is the source of truth. Generate TS types for the CLI. | Language neutral, directly serves future webapp/Mac app. |
| -- | iOS deployment target 18.6, latest Xcode SDK. | Per owner. |
| -- | Auth: shared token, off by default. Enforced only if a token is passed to `start(token:)`. Sent via `X-Insider-Token` header. | Simulator localhost is low risk; opt-in token for safety. |

## Architecture

### iOS side (Swift Package in `ios/`)

Split into two targets so logic is testable on macOS without a simulator:

- **IDAgentCore** (cross-platform: macOS, iOS): FlyingFox server, request
  router, the API handlers that do not touch UIKit/FLEX, auth middleware,
  request/response model types. Unit tested with `swift test` on macOS.
- **IDAgent** (iOS only): the public `InsiderDebugger` entry point plus the
  bridge to vendored FLEX and UIKit (object explorer, view hierarchy,
  screenshots, browsers). Depends on `IDAgentCore` and `vendor/FLEX`.

Handlers that need runtime/UIKit access are defined as protocols in
IDAgentCore and implemented in IDAgent, so the server wiring is testable in
isolation and the iOS bridge is covered by the e2e harness.

### Contract (`protocol/`)

- `openapi.yaml` is the source of truth for every endpoint and model.
- A small Bun project generates TS types (`openapi-typescript`) into
  `protocol/generated/` for the CLI to import.

### CLI (`cli/`)

- Bun + TypeScript. A thin HTTP/WS client plus commands. Imports the generated
  types from `protocol/`. Handles host, port, and optional token.

### Sample app (`ios/Examples/DemoApp`)

- An Xcode app that integrates IDAgent and seeds predictable debug state: a
  known model object graph, specific NSUserDefaults keys, a small SQLite DB, and
  sample network calls. Tests assert against this known state.

### Testing strategy

- **Unit (Swift, macOS):** IDAgentCore routing, auth, model encode/decode via
  `swift test`. Fast, no simulator.
- **Integration:** DemoApp links IDAgent and exposes seeded state.
- **End to end (`test/`, TypeScript):** boot the iOS 18.6 simulator with
  `simctl`, install and launch DemoApp, the agent starts its server, the harness
  (reusing the CLI client) calls each endpoint and asserts against the seeded
  state. This proves each function works on a real running app.
- Every task ends with: relevant build green, its tests pass, then a commit.

## Endpoints (target surface)

- `GET /ping` -> `{ ok: true }`
- `GET /info` -> app, device, agent version
- `GET /classes?query=` -> matching class names
- `GET /class/{name}` -> ivars, properties, methods, superclass
- `GET /object/{ref}` -> live object snapshot (ivars, properties)
- `POST /object/{ref}/call` -> dynamic method invocation
- `GET /views` -> view hierarchy; `GET /views/screenshot` -> PNG
- `GET /fs?path=` -> sandbox filesystem listing/read
- `GET /defaults` -> NSUserDefaults dump
- `GET /keychain` -> keychain items
- `GET /sqlite?path=` -> tables/query
- `WS /net` -> live network request log

`ref` is an opaque handle the agent hands out (for example a registered object
address token), never a raw pointer the client invents.

## Conventions

- All responses use a JSON envelope: `{ "data": ... }` on success,
  `{ "error": { "code", "message" } }` on failure.
- Never use em dashes in code or docs.
- Keep designs simple and extensible. Add tests for logic you implement.
- Commit only (do not push) unless the operator asks.
