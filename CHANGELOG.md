# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project
follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [v0.3.14] - 2026-12-09

A dependency-only release that picks up new versions of its dependencies.

Dependencies
- github.com/panyam/oneauth v0.4.0 -> v0.4.1
- @panyam/servicekit-client ^0.2.9 -> v0.2.10

Full notes: [docs/releases/v0.3.14.md](docs/releases/v0.3.14.md)

## [v0.3.13] - 2026-12-09

A dependency-only release that picks up new versions of its dependencies.

Dependencies
- github.com/panyam/gocurrent v0.1.4 -> v0.1.5
- github.com/panyam/oneauth v0.3.30 -> v0.4.0 (a pre-1.0 minor jump)
- github.com/panyam/servicekit v0.2.9 -> v0.2.10
- @panyam/servicekit-client ^0.2.9 -> v0.2.10

Full notes: [docs/releases/v0.3.13.md](docs/releases/v0.3.13.md)

## [v0.3.12] - 2026-12-08

This release only moves massrelay onto oneauth v0.3.30.

### Dependencies

- github.com/panyam/oneauth v0.3.29 -> v0.3.30

Full notes: [docs/releases/v0.3.12.md](docs/releases/v0.3.12.md)

## [v0.3.11] - 2026-12-06

This release only moves dependencies.

### Dependencies

- github.com/panyam/goutils v0.1.16 -> v0.1.17
- github.com/panyam/oneauth v0.3.26 -> v0.3.29
- github.com/panyam/servicekit v0.2.8 -> v0.2.9

Full notes: [docs/releases/v0.3.11.md](docs/releases/v0.3.11.md)

## [v0.3.10] - 2026-11-30

This release publishes `@panyam/massrelay` to npm. The v0.3.9 publish never ran: its version check read CAPABILITIES.md, which the release did not bump. massrelay's own code is the same as in v0.3.8.

### Fixed

- `scripts/check-versions.sh` compares the release tag with `ts/package.json`, so the npm publish runs again.

### Changed

- CAPABILITIES.md is gone. `ts/package.json` is the one file that holds the version.

### Dependencies (from v0.3.9)

- go.mod: `github.com/panyam/oneauth` goes from v0.3.18 to v0.3.26. The relay uses only `apiauth` and `keys`, and the changes in this range are outside those packages.
- go.mod: `github.com/panyam/servicekit` goes from v0.2.5 to v0.2.8.
- go.mod: `github.com/panyam/gocurrent` goes from v0.1.3 to v0.1.4.
- ts/package.json: `@panyam/servicekit-client` moves to v0.2.8.

Full notes: [docs/releases/v0.3.10.md](docs/releases/v0.3.10.md)

## [v0.3.9] - 2026-11-30

This release only moves dependencies. Nothing in massrelay's own code changed since v0.3.8. It picks up the newer oneauth and servicekit, so the Go module and `@panyam/massrelay` stay in step with them.

### Dependencies

- go.mod: `github.com/panyam/oneauth` goes from v0.3.18 to v0.3.26. The relay uses only `apiauth` and `keys`, and the changes in this range are outside those packages.
- go.mod: `github.com/panyam/servicekit` goes from v0.2.5 to v0.2.8.
- go.mod: `github.com/panyam/gocurrent` goes from v0.1.3 to v0.1.4.
- ts/package.json: `@panyam/servicekit-client` moves to v0.2.8.

Full notes: [docs/releases/v0.3.9.md](docs/releases/v0.3.9.md)

## [Unreleased]

## [0.3.8] - 2026-11-22

Dependency bumps, and the relay reads the client IP correctly behind Caddy.
Nothing changes on the wire.

### Changed
- oneauth v0.3.18 (PR 84). The WebSocket upgrade now refuses a DPoP-bound token
  (`cnf.jkt`) with 401, as ReAuth already did (oneauth PR 488).
- servicekit v0.2.5 and `@panyam/servicekit-client` 0.2.5, gocurrent v0.1.3,
  goutils v0.1.16. With `RELAY_TRUSTED_PROXIES` set, the client IP comes from
  `X-Forwarded-For` read right to left past trusted hops. Before, the client
  wrote the entry the relay used, so it could pick its own rate-limit key.
- A bad `RELAY_TRUSTED_PROXIES` entry makes `Init` fail. Before, the relay
  dropped it and trusted fewer proxies than configured.
- The production compose file defaults `RELAY_TRUSTED_PROXIES` to
  `172.16.0.0/12,192.168.0.0/16`, Docker's bridge address pools. Empty
  trusted every peer, so a client behind Caddy could set its own rate-limit
  key.
- The TypeScript package builds with pnpm (PR 82). CI scans for known
  vulnerabilities weekly and on each tag, and files an issue when the scan
  fails (PR 81). Publishing and the scan use panyam/ci-actions v0.1.4
  (PRs 83 and 84).

### Upgrading
- A deployment whose `.env` sets `RELAY_TRUSTED_PROXIES=172.17.0.0/16,...`
  from the old guide doesn't trust Caddy, whose compose network sits outside
  that range. Every client then shares Caddy's per-IP limit. Delete the line
  to use the compose default.

## [0.3.7] - 2026-11-09

Go apps can mint relay tokens with massrelay's own signer.

### Added
- `middleware.RelaySigner` (issue 78). A Go app mints relay tokens with
  `Mint(subject, rooms)`, which writes the claims `RelayAuthenticator` reads,
  and gets the matching authenticator from `Authenticator` or the key store
  from `KeyStore`. It signs HS256, with a key generated per process unless
  one is passed. Nothing changes on the wire.

## [0.3.6] - 2026-11-08

Keycloak user tokens now report their client. Nothing changes on the wire.

### Changed
- oneauth v0.3.2 (PR 77). A token without `client_id` reports its `azp` as the
  client, as Keycloak user tokens do, so `PeerIdentity.client_id` is set for
  them and ReAuth's same-client check compares a real value. Before, it was
  empty for those tokens.

## [0.3.5] - 2026-11-08

Full write-up in [docs/releases/v0.3.5.md](docs/releases/v0.3.5.md).

An operator can revoke a user with one admin call, and every connection the
user has open ends at once. Nothing changes on the wire.

### Added
- Admin deny endpoints (issues 73 and 63). `POST /admin/subjects/{sub}/deny`
  revokes a token subject: every connection it has open leaves its rooms and
  gets `SessionEnded{denied}`, and a new upgrade gets 403.
  `DELETE /admin/subjects/{sub}/deny` allows it again, and
  `GET /admin/subjects/denied` lists the deny list. They answer 409 without
  auth. `RelayAuthenticator.OnDeny` and `DeniedSubs` back them, so an
  embedder calling `DenySub` directly gets the same effect.
- `make exercise-revoke` (mission 72), which `make exercise-prod` runs too.

### Changed
- oneauth v0.3.1. `RelayAuthenticator.ValidateToken` uses its
  `ValidateBearer`, and `RelayClaims` comes from its `TokenInfo`, `exp` and
  `iat` included. That replaces a synthetic request and a second parse of
  the token. A DPoP-bound token in a `ReAuthAction` is now refused, since a
  bare token has no proof to check (issue 37).

## [0.3.4] - 2026-11-08

Full write-up in [docs/releases/v0.3.4.md](docs/releases/v0.3.4.md).

A client with `getToken` now refreshes its token over the open socket and
stays in its room past `exp`, with the same `clientId`. A v0.3.3 client keeps
working against this relay.

### Added
- In-session token refresh (issue 13). `ReAuthAction` hands the relay a fresh
  JWT over the open connection, and the stream then ends at the new token's
  `exp`. The relay checks it like the upgrade's token. It must have the same
  `sub` and `client_id`, and allow the connection's room. `ReAuthResult`
  answers it, and `RoomJoined.token_expires_at` gives the first `exp`.
  `RelayAuthenticator.ValidateToken`, `Guard.Authenticator` and
  `StreamConfig.Auth` wire it. The relay sets `token_expires_at` only for a
  join with `protocol_version` 3 or higher, which `CollabClient` now sends,
  so clients up to 0.3.3 never get a field they would fail to decode.
- `CollabClient` with `getToken` refreshes ahead of each `exp` and keeps its
  `clientId`. `onTokenRefresh` reports each result. A failed refresh is
  retried at half the time left. If none succeeds the client reconnects, and
  if the refresh fails in two lifetimes running it ends with
  `onSessionEnded("token_expired")`.
- `CollabClient` ignores event fields it doesn't know, so a newer relay's
  additions can't stop it handling an event.
- `make exercise-prod` runs the auth, reconnect and token-refresh exercises
  through the `make prod-up` stack (Caddy, TLS, the relay container, auth
  from env), and a required CI job runs it (issue 69).

### Fixed
- A rejoin refused with `ROOM_FORBIDDEN` stopped without calling
  `onSessionEnded`. It now ends with `onSessionEnded("token_refused")`.

## [0.3.3] - 2026-10-25

Full write-up in [docs/releases/v0.3.3.md](docs/releases/v0.3.3.md).

Auth works in the relay binary, `CollabClient` reconnects on its own, and a
connection ends when its token expires. Two defaults change behavior:
`RelayApp.Init` refuses to start open, and a slow-consumer eviction reconnects
instead of ending the session (see Changed).

### Added
- The relay ends a connection when its token's `exp` passes: the peer leaves
  its room and gets `SessionEnded{token_expired}`. Until now a connection
  outlived its token indefinitely (issue 60).
- `JoinRoom.must_exist`: join only a room the relay already has, with
  `ErrorEvent{ROOM_NOT_FOUND}` otherwise. `CollabClient` sets it on a rejoin,
  which closes the window where a room lost between the room check and the
  join was recreated empty (issue 61).
- `RelayApp.Close()` stops the `RELAY_AUTH_JWKS_URL` background refresh, and
  `main` calls it on shutdown (issue 60).
- `CollabClient` reconnects after `token_expired` when `getToken` is set, and
  reports `onSessionEnded("token_expired")` when it isn't.
- The relay binary loads its JWT signing keys from config:
  `RELAY_AUTH_KEYS_FILE` (a JSON array of `{client_id, alg, key}`) or
  `RELAY_AUTH_JWKS_URL`. Until now `NewRelayApp` never built a key store, so
  auth was always off in the binary (issue 56).
- `make exercise-auth` runs mission 53's exercise against the relay binary
  (no token, a room outside the `rooms` claim, an allowed room), and CI runs
  it (issue 55).
- `CollabClient` reconnects. After the socket closes without `disconnect()`,
  or a `SessionEnded{slow_consumer}` eviction, it backs off, checks
  `GET /api/v1/rooms/{sessionId}`, and rejoins the same session on a 200. A
  404 ends with `onSessionEnded("session_gone")`, so a relay restart no longer
  leaves a phantom room, and running out of `maxRetries` ends with
  `"reconnect_failed"`. New options `reconnect` (default true),
  `retryDelayMs`, `onReconnecting`, and `getToken` for a fresh JWT on every
  connection (issue 38).
- `make exercise-reconnect` runs mission 54's exercise against the relay
  binary (an eviction, then a restart), and CI runs it (issue 57).
- Interop tests for peer identity on the relay binary with keys from
  `RELAY_AUTH_KEYS_FILE`: `onPeerJoined` and `getPeer` carry each peer's
  validated subject, both for later joiners and in the roster, and an
  addressed call and reply work the way the mcpkit room bridge uses them,
  including a peer with no token or another subject being ignored (issue 27).
- Interop tests for slow-consumer eviction as the TS client sees it
  (issue 50).

### Changed
- `RelayApp.Init` returns `ErrAuthRequiredNoKeys` when `RELAY_AUTH_REQUIRED=true`
  and no keys are configured, and an error for a bad keys file or an
  unreachable JWKS URL, so the binary exits instead of accepting every
  connection. An embedder that sets `RELAY_AUTH_REQUIRED=true` and builds its
  own `Guard` must now also set a key source.
- **Behavior change:** with reconnect on by default, a slow-consumer eviction
  no longer reaches `onSessionEnded("slow_consumer")`; the client rejoins
  instead. Pass `reconnect: false` for the old behavior.
- `CollabEngine` reports `session_gone` and `reconnect_failed` with their own
  messages instead of "The owner ended the sharing session".
- servicekit v0.2.2 (was v0.2.0, via v0.2.1), and `@panyam/servicekit-client`
  ^0.2.2 in development. Neither release changed an API massrelay uses.

### Fixed
- `RelayClaims.ExpiresAt` and `IssuedAt` were always zero: oneauth's custom
  claims leave out `exp` and `iat`, so the middleware now reads them from the
  verified token.
- `deploy/production/docker-compose.yml` now passes `RELAY_AUTH_REQUIRED` and
  `RELAY_AUTH_ISSUER` to the relay container, and mounts `./secrets` at
  `/etc/massrelay` for the keys file.

## [0.3.2] - 2026-10-24

Moves to servicekit v0.2.0 and accepts servicekit-client 0.2.x as a peer. No
API changes in the Go module or the TS package.

### Changed
- servicekit v0.2.0 (was v0.1.12), and `@panyam/servicekit-client` ^0.2.0 in
  development. The peer range widens to `^0.0.7 || ^0.1.9 || ^0.2.0`, so an
  app on servicekit-client 0.2.x no longer gets a peer warning. massrelay used
  none of the APIs v0.2.0 renamed or moved, so nothing else changes, and the
  TS client is the same apart from its version (PR 51).

## [0.3.1] - 2026-10-24

A browser page can see which peers the relay validated a token for, and the
relay now closes an evicted slow consumer's socket instead of leaving it to
the pong timeout. No breaking changes.

### Added
- `CollabClient` passes `PeerInfo.identity` to `onPeerJoined`, for peers
  already in the room and for ones that join later (issue 42, PR 48). Before, it
  copied every other field and dropped this one, so a browser page couldn't
  tell which peers the relay had validated a token for.
- `CollabClient.getPeer(clientId)` returns a peer in the room, identity
  included, so an `onAppMessage` handler can check
  `getPeer(fromClientId)?.identity?.subject` before acting. It is cleared on
  `peerLeft` and when the connection closes.

### Changed
- servicekit v0.1.12 (was v0.1.11), and `@panyam/servicekit-client` ^0.1.12
  in development; the peer range is unchanged. Besides the options below,
  v0.1.12 ends a server connection as soon as the client closes cleanly
  (before, it lingered until the pong timeout) and fixes a browser bundle of
  servicekit-client that imported nothing (PR 49).

### Fixed
- An evicted slow consumer's socket is closed by the relay (issue 46, PR 49). Its
  stream ends after `SessionEnded{slow_consumer}`, and the WebSocket handler
  now sets servicekit's `CloseOnStreamEnd`, so the client gets a 1000 close
  within the 2s grace period. Before, a client that wasn't reading held its
  socket, and one of the `RELAY_MAX_CONNECTIONS` slots, for up to the 5 min
  pong timeout.
- Writes to a client time out after 10s (`StreamConfig.WriteTimeout`), which
  closes the connection. A client that stopped reading entirely used to block
  its writer, and with it the eviction that should have removed it.
- An evicted client gets the events it already had queued before
  `SessionEnded`. Depending on goroutine scheduling, the relay could evict it
  with none of them sent, which also made `TestStreamEvictsSlowConsumer` fail
  about half the time on a single CPU (and on CI).

## [0.3.0] - 2026-10-23

Full write-up in [docs/releases/v0.3.0.md](docs/releases/v0.3.0.md).

One `AppMessage` can address many peers, and the relay no longer drops
messages without saying so (issue 43). The `AppMessage` wire format changes,
so this needs a minor version bump. One IP can also open more connections at
once (issue 45).

### Added
- `RELAY_PER_IP_BURST` sets how many connections one IP may open at once
  (issue 45). It defaults to max(3, `RELAY_PER_IP_RATE`), so the production
  default moves from 3 to 5 and raising the rate raises the burst. Before, the
  burst was always 3, so the fourth tab of a browser restoring a session was
  refused with a 429, and `CollabClient` doesn't retry.

### Changed
- **Breaking:** `AppMessage.to_client_id` (string) is replaced by
  `to_client_ids` (repeated string) on the same field number. Each listed peer
  in the room gets the message once, with `to_client_ids` holding only its own
  id, so a receiver still tells addressed from room-wide and doesn't learn who
  else was addressed. Absent ids get one `PEER_NOT_FOUND` naming them, and the
  rest are still delivered to (before, the one absent target meant nothing was
  delivered). `DeliverAppMessage` follows suit; its error wraps
  `ErrPeerNotFound`.
- `CollabClient.sendAppMessage` takes `opts.to` as a string or an array.
  `onAppMessage` keeps its signature: `toClientId` is this client's id or empty.
- A connection over its per-client message rate gets
  `ErrorEvent{RATE_LIMITED}` naming the dropped `actionId`, instead of having
  the message dropped silently.
- A peer whose 64-event queue fills is removed from the room and sent
  `SessionEnded{reason: "slow_consumer"}`; the other peers see `PeerLeft` with
  that reason. Before, the relay dropped events to it and kept delivering later
  ones, leaving gaps. Now each receiver gets an unbroken, in-order prefix of
  each sender's messages.

### Removed
- `CollabRoom.SendTo`, replaced by `SendEach`.

## [0.2.5] - 2026-10-23

Moves to servicekit v0.1.11. No API changes in the Go module or the TS package.

### Changed
- servicekit v0.1.11 (was v0.1.9), and `@panyam/servicekit-client` ^0.1.11 in
  development; the peer range is unchanged. v0.1.10 fixes a data race on
  every grpcws WebSocket close by making `StreamMetrics.MsgsSent`/`MsgsReceived`
  and `BaseConn.PingId` `atomic.Int64`. massrelay doesn't read them, so nothing
  here changes. v0.1.11 raises servicekit's grpc, gorilla/websocket and x/net
  minimums for Dependabot alerts; massrelay already required newer versions
  (PR 40, PR 41).

## [0.2.4] - 2026-10-23

`CollabClient` stays in the room after a refused message, and the package is
the first massrelay release published from CI.

### Fixed
- `CollabClient` no longer closes the connection on a relay error that follows
  the join. `PEER_NOT_FOUND` (replying to a peer that already left) and
  `ALREADY_JOINED` refuse one action and the relay keeps the stream open, so the
  client now reports them through `onErrorEvent` and stays in the room. Errors
  that refuse the join (`ROOM_FULL`, `ROOM_FORBIDDEN`,
  `PROTOCOL_VERSION_TOO_OLD`) still close it. `CollabEngine` follows the same
  split and stays `connected` (issue 33).
- `onDisconnect` fires once for every connection that reached `onConnect`,
  including when the owner ends the session (it runs before `onSessionEnded`).
  Before, a close the relay caused skipped it.

### Changed
- servicekit v0.1.9 (was v0.1.7), and `@panyam/servicekit-client` ^0.1.9 in
  development. servicekit-client now shares servicekit's version, so it jumped
  from 0.0.7 to 0.1.x; the peer range is `^0.0.7 || ^0.1.9`, since `^0.0.7`
  alone allows only 0.0.7 and npm refuses the install next to 0.1.9.
- `check:pack` reads npm 12's `npm pack --json` output (an object keyed by
  package name) as well as npm 10/11's array.
- npm publishing goes through servicekit's shared `npm-publish.yml` with npm
  trusted publishing, so release tags publish `@panyam/massrelay` without an
  `NPM_TOKEN` secret.
- `scripts/check-versions.sh` fails CI when `ts/package.json` drifts from
  CAPABILITIES.md's version, and a publish when the tag does.
- `ts/package.json` gains `description` and `repository`, which npm provenance
  checks against the publishing repo.

## [0.2.3] - 2026-10-23

### Added
- `CollabClient` takes a `token` option and sends it as the `token` query
  parameter, so a browser can join a relay running with JWT auth.
- `onAppMessage` gets a fourth argument, `toClientId`: the receiver's id for an
  addressed message, empty for a room-wide one. Existing three-argument
  callbacks keep working.

### Fixed
- `CollabClient` escapes the session id in the WebSocket URL. A room id with a
  `/` in it, such as `design:demo/board.kicad_sch`, used to break the route and
  surface only as `WebSocket error`.
- `CollabClient` no longer `console.log`s every event. Use `onEvent` to trace.
- The npm tarball no longer ships `dist/*.test.*`. The build uses
  `tsconfig.build.json`, which excludes tests, and CI checks the packed file
  list.

### Changed
- oneauth v0.3.0 (was v0.1.36). No code changes were needed, since massrelay no
  longer uses `admin.AppQuota`. The Go floor rises to 1.26.9.

## [0.2.2] - 2026-10-23

### Fixed
- `import { CollabClient } from "@panyam/massrelay"` resolves. The `exports`
  map had subpaths (`./client`, `./engine`, ...) and no `"."` entry, so the
  package root threw `ERR_PACKAGE_PATH_NOT_EXPORTED`, and `main` pointed at the
  generated model file. A new `src/index.ts` re-exports the client, engine,
  sync, crypto, peer and URL helpers and the model types. The subpaths are
  unchanged. Generated service stubs stay on `./services`.

## [0.2.1] - 2026-10-23

Security patch release. The Docker image builds again, and the binary picks
up patched dependencies (PR 28).

### Fixed
- The Docker image builds again. The Dockerfile used `golang:1.25-alpine`
  while `go.mod` has required Go 1.26.4 since April, so every build failed at
  `go mod download`. It now builds with `golang:1.26-alpine` (Go 1.26.10),
  which also carries the stdlib `net/http` and `crypto/x509` fixes.

### Security
- Go: golang.org/x/crypto v0.58.0, golang.org/x/net v0.61.0,
  google.golang.org/grpc v1.84.0, otel v1.47.0 (prometheus exporter v0.69.0),
  gorilla/websocket v1.5.3. Clears the Go Dependabot alerts.
- TS (dev only): vitest 4.1.12 with vite 8, plus patched postcss, nanoid,
  source-map-js and picomatch. `npm audit` reports 0.

## [0.2.0] - 2026-10-23

Full write-up in [docs/releases/v0.2.0.md](docs/releases/v0.2.0.md).

### Fixed
- The relay binary accepts WebSockets again. `main.go` wraps every route in
  servicekit's `RequestLogger`, whose status recorder hid `http.Hijacker`
  before servicekit v0.1.7, so every `/ws/` upgrade in v0.1.0 and v0.1.1
  failed with a 400 (PR 26).
- The WebSocket stream sets `CollabAction.client_id` from the connection
  instead of trusting the client's value, and rejects any action other than
  `JoinRoom` before the join. Before this, a connection could send updates or a
  `LeaveRoom` as another peer. The TS client is unaffected (PR 24).
- A second `JoinRoom` on one connection gets `ErrorEvent{ALREADY_JOINED}`.
  It used to add a second client that the stream forgot, which then stayed
  in its room for good (PR 26).

### Added
- `AppMessage.to_client_id` addresses one peer. The relay delivers to that
  client alone and answers the sender with `ErrorEvent{PEER_NOT_FOUND}` when it
  is not in the room. Empty keeps the room-wide fan-out (issue 23).
- `PeerInfo.identity` (`PeerIdentity{subject, client_id}`), filled from the
  connection's validated JWT. Absent without a token, and not settable from
  `JoinRoom`.
- `rooms` JWT claim (string or array; exact session IDs or `prefix*`). A join
  outside it gets `ErrorEvent{ROOM_FORBIDDEN}`.
- Go: `CollabService.DeliverAppMessage` for embedding servers, with
  `ErrPeerNotFound` / `ErrRoomNotFound`; `services.Principal` /
  `WithPrincipal` to attach an identity to in-process joins.
- TS: `sendAppMessage(kind, payload, { to })`; `onAppMessage` gets the sender's
  `fromClientId` as a third argument.
- `npm run test:interop` / `make test-interop`, plus a CI job, running the TS
  client against the real relay binary.

### Changed
- servicekit v0.1.3 to v0.1.7, which also brings v0.1.6's graceful shutdown
  change (request contexts are cancelled before the drain).
- CI runs on Node 22.

### Removed
- The `max_rooms` and `max_msg_rate` claims, which were parsed into
  `RelayClaims` and never enforced (issue 25).

## [0.1.1] - 2026-07-31

### Added
- `AppMessage { kind, payload }` — a generic, app-defined pub-sub message added to
  the collab protocol (`CollabAction`/`CollabEvent` oneofs). The relay fans it out
  to the room unchanged, with **no server-side state and no editor semantics**, so
  any application can use massrelay as a message bus without adopting the
  Scene/Text editor protocol. The TypeScript client gains `sendAppMessage(kind,
  payload)` and an `onAppMessage(kind, payload)` callback. Backward-compatible
  (additive oneof fields).

## [0.1.0] - 2026-07-29

First release since v0.0.11. Full write-up in
[docs/releases/v0.1.0.md](docs/releases/v0.1.0.md).

### Breaking

- oneauth 0.0.x to 0.1.x `apiauth`/`keys` API migration: `TokenQueryParam` to
  `LegacyQueryParamBearer`, `GetUserIDFromAPIContext` to
  `GetSubjectFromAPIContext`, `keys.RegisterKey` to `keys.PutKey`.
- Go 1.26.4 minimum (was 1.26.1), required by oneauth v0.1.36.
- TypeScript client moves to canonical protobuf-es message types for
  `CollabEvent` (issue 9).

### Added

- OpenTelemetry metrics (Prometheus + OTLP), local Grafana LGTM stack, and
  dashboards (PR 10).
- Relay-side JWT auth middleware on oneauth with multi-tenant KeyStore and
  subject deny list (issue 12, PR 11).
- Per-subject rate limiting via `RELAY_PER_SUB_RATE` and `SubjectKeyFunc`
  (issue 14).
- Token-gated admin API (`/admin/status`, `/admin/rooms`).
- Security middleware: origin allowlist, CORS, trusted-proxy IP extraction,
  panic recovery, connection limits.
- Structured slog JSON logging keyed by `component`.
- Docker + Caddy deployment stack, host bootstrap and DNS scripts, pool
  management scripts.
- PRM endpoint RFC 9728 `/.well-known/oauth-protected-resource` (PR 18).
- `make audit` (govulncheck + gosec + gitleaks) and `tsc --noEmit` in CI.

### Changed

- Proto refactor: embed `PeerInfo` in `CollabClient`, move `Metadata` to
  `PeerInfo`, extract shared `Room` message (PR 7, PR 8).
- Graceful shutdown via servicekit `ListenAndServeGraceful` (issue 17).
- Hardening middleware lifted into `servicekit/middleware`.
- Dependency refresh: oneauth v0.1.36, servicekit v0.1.3, gocurrent v0.1.1,
  goutils v0.1.13, `@panyam/servicekit-client` ^0.0.7.

[0.1.0]: https://github.com/panyam/massrelay/releases/tag/v0.1.0
