# Tasks

Source of truth for the build loop. Work top to bottom. Do ONE unchecked task
per loop run, then mark it `- [x]` and commit. Read `docs/PLAN.md` first.

Each task is done only when: the relevant build is green, its tests pass (where
applicable), docs are updated if behavior changed, and the work is committed.

- [ ] **T1 Vendor FLEX.** Clone `https://github.com/FLEXTool/FLEX` into
  `vendor/FLEX`, remove its `.git`, keep its LICENSE. Confirm its `Package.swift`
  resolves. Acceptance: `vendor/FLEX` present with LICENSE and no nested `.git`;
  note the FLEX version/commit in `vendor/FLEX/VENDOR.md`.

- [ ] **T2 Protocol contract.** Create `protocol/openapi.yaml` with the success
  envelope `{data}`, error envelope `{error:{code,message}}`, the
  `X-Insider-Token` security scheme (optional), and `/ping` + `/info`. Set up a
  Bun project in `protocol/` that runs `openapi-typescript` to emit
  `protocol/generated/api.d.ts`. Acceptance: `bun run generate` produces types;
  the spec validates.

- [ ] **T3 Agent core skeleton.** Create the Swift package in `ios/` with target
  `IDAgentCore` (cross-platform) using FlyingFox: a router, the auth middleware
  (token off when nil), and handlers for `/ping` and `/info` (info can take an
  injected provider). Add `swift test` unit tests for routing and auth on macOS.
  Acceptance: `swift build` and `swift test` pass on macOS.

- [ ] **T4 Agent iOS target.** Add target `IDAgent` (iOS 18.6 only) depending on
  `IDAgentCore` and `vendor/FLEX`. Public `InsiderDebugger.start(port:token:)`
  and `.stop()`. Wire the core server and provide a real `/info` provider.
  Acceptance: package builds for an iOS Simulator destination via `xcodebuild`.

- [ ] **T5 Class and object introspection.** Implement `/classes`,
  `/class/{name}`, `/object/{ref}` bridging vendored FLEX runtime utilities.
  Define an opaque object ref registry. Acceptance: builds for iOS sim; core
  encode/decode unit tested on macOS.

- [ ] **T6 Dynamic method invocation.** Implement `POST /object/{ref}/call` with
  safe argument encoding/decoding. Acceptance: builds for iOS sim; arg codec unit
  tested on macOS.

- [ ] **T7 View hierarchy + screenshot.** Implement `GET /views` and
  `GET /views/screenshot` (PNG). Acceptance: builds for iOS sim.

- [ ] **T8 Browsers.** Implement `/fs`, `/defaults`, `/keychain`, `/sqlite`.
  Acceptance: builds for iOS sim; any path/query parsing unit tested on macOS.

- [ ] **T9 Network log stream.** Implement `WS /net` over FlyingFox WebSocket,
  capturing requests via an NSURLProtocol hook. Acceptance: builds for iOS sim.

- [ ] **T10 CLI.** Build the Bun TS client in `cli/` importing `protocol`
  generated types: a client lib plus commands `ping`, `info`, `inspect`, `call`,
  `views`, `fs`, `defaults`, `keychain`, `sqlite`, `net`. Handle host/port/token.
  Acceptance: `bun run build` and `bun test` pass; `--help` works.

- [ ] **T11 Demo app.** Create `ios/Examples/DemoApp` Xcode app integrating
  IDAgent and seeding predictable debug state (a known object graph, specific
  NSUserDefaults keys, a small SQLite DB, sample network calls). Acceptance:
  app builds and launches in the iOS 18.6 simulator with the agent running.

- [ ] **T12 End to end harness.** In `test/`, a Bun script that boots the sim
  with `simctl`, installs and launches DemoApp, then drives every endpoint with
  the CLI client and asserts against the seeded state. Acceptance: `bun run e2e`
  passes locally against a booted simulator.

- [ ] **T13 Docs finalize.** Update `README.md` and `FEATURES.md` with real
  usage, export the contract, and document running the agent, CLI, and tests.
  Acceptance: docs match the shipped behavior.
