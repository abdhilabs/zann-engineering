# Sockets and WebSocket protocols (Swift/iOS)

House reference for realtime connections in Swift/iOS projects: raw stream/datagram sockets and
WebSocket sessions, the protocol layer above them, and how they connect to the Data layer. Keep
the boundary, persistence/retry, and provider rules from `mvvm-clean-architecture.md`; this file
owns the realtime-specific shape.

Capacity and reliability differ from request/response networking: a connection is stateful,
long-lived, and can drop at any time. Treat "connected" as an optimization, never as a
guarantee the app relies on for data integrity.

## Placement

The connection manager and codec live in the `Networking` module's `Realtime` folder (or a
separate `Realtime` module when the protocol grows); repositories in `Data` consume it and expose
domain results:

```text
Modules/
  Networking/
    Sources/Networking/Realtime/
      RealtimeConnection.swift      connection state machine + event stream (protocol)
      WebSocketConnection.swift     URLSessionWebSocketTask implementation
      StreamSocketConnection.swift  Network.framework NWConnection implementation (if needed)
      MessageCodec.swift            envelope encoding/decoding + validation
      RealtimeError.swift
    Tests/NetworkingTests/
  Data/
    Realtime/                       routes/publishes events to repositories/topics
    Repositories/                   subscribe/stream APIs consumed by Domain
Domain/
  Contracts/                        repository contracts; no socket/WebSocket types leak here
```

- Views/ViewModels use cases never own a socket; the `Networking/Realtime` connection is
  infrastructure, `Data` owns subscription/routing per repository, and Domain sees only its
  contracts.
- A stateless `NetworkService` can be one composition-root-owned instance; a realtime connection carries
  session/auth/subscription state. Create/reset it with the signed-in session (composition root
  or Data session scope), and never share one connection's state between accounts.

## Connection state machine

Model the connection explicitly; don't infer state from scattered booleans:

```text
idle -> connecting -> connected -> reconnecting -> connecting ...
                  \-> failed / closed
```

- States carry the data needed to render/recover (attempt count, last error, next retry date).
- All state mutation happens on one owner (an `actor`, or a `@MainActor` owner if it only
  publishes to UI-adjacent layers). Protect pending requests, subscriptions, and buffers from
  concurrent mutation.
- Events to callers are explicit (`connected`, `disconnected(reason)`, `message`, `reconnecting`);
  features react to state, they do not poll connection flags.

## Transport options

### WebSocket (preferred for app realtime)

Use `URLSessionWebSocketTask` on `URLSession` with a `URLSessionWebSocketDelegate` for open/close
events, ping/pong, and close codes. Prefer `wss://`. Do not assume the connection survives
backgrounding: iOS may suspend the app and drop the socket; reconnect on foreground/activation
when the feature needs it.

```swift
enum WebSocketEvent: Sendable {
  case connected
  case disconnected(CloseReason)
  case message(Data)
  case reconnecting(attempt: Int, nextDelay: Duration)
}

protocol RealtimeConnection: Sendable {
  // Per-subscriber stream: the connection manager owns fan-out and keeps the
  // stream alive across reconnects; finish it only on explicit close/terminal failure.
  func events() -> AsyncStream<WebSocketEvent>
  func connect() async
  func disconnect() async
  func send(_ data: Data) async throws
}
```

Implementation rules:

- `AsyncStream` is single-consumer. Expose `events()` as a per-subscriber stream backed by an
  internal fan-out/registry (or multicast helper) owned by the connection manager; do not expose
  one shared `var events: AsyncStream` property that several repositories would split/steal.
  Reconnect must not finish subscriber streams permanently; finish on explicit close or terminal
  failure only.
- One owner for the task and receive loop; receiving is a loop that restarts on reconnect, not a
  recursive callback chain.
- Handle text/binary frames explicitly; enforce a maximum frame/message size and reject unknown
  encodings instead of buffering unbounded data.
- Ping/pong or application-level heartbeat detects half-open connections. Configure interval and
  timeout; do not rely only on the OS TCP timeout.
- Close with a meaningful code/reason; map abnormal closes (server shutdown, network loss,
  policy violation, auth expiry) to reconnect or terminal failure deliberately.
- Auth: negotiate token at connect/handshake via a short-lived auth message or header; on auth
  rejection refresh the token and reconnect once, then surface login/expired state. Never log
  tokens or full auth frames.

### Raw stream/datagram sockets

Use `Network.framework` (`NWConnection`/`NWListener`, `NWProtocolTCP`/`NWProtocolTLS`,
`NWProtocolUDP`) rather than BSD sockets unless an SDK requires it. Prefer TLS; never disable
certificate validation to make a connection work.

- Define framing yourself: length-prefixed frames or a delimiter protocol, with an explicit
  maximum frame size and a parser that handles partial/coalesced reads. Never assume one `receive`
  equals one message.
- TCP is a reliable stream, not a message transport: ordering is per connection, but reconnects
  lose buffered data; you need application-level replay/ack for anything important.
- UDP is lossy and unordered; use it only for latency-tolerant telemetry/media-style data with
  explicit sequence numbers and no business-critical guarantees.
- Backpressure and bounded queues: if the consumer is slow, drop/close/apply policy rather than
  buffering indefinitely in memory.
- Keep socket work off the main thread; use `NWConnection` queue isolation and hop to the
  appropriate executor/actor.

## Protocol envelope

Define a versioned envelope for every WebSocket/socket message so routing, compatibility, and
debugging do not depend on ad hoc JSON shapes:

```swift
struct Envelope: Codable, Sendable {
  let version: Int
  let id: String              // client-generated correlation id
  let type: String            // e.g. "subscribe", "event", "ack", "error"
  let replyTo: String?        // correlation for request/response over the socket
  let payload: Data?          // encoded body; validate size before decoding
}
```

Protocol rules:

- Version the protocol (`version`) and reject unsupported versions with a typed error event;
  add fields compatibly and ignore unknown fields unless the protocol says otherwise.
- Route by `type` through one decoder/router, not string inspection scattered across features.
- Request/response over a socket uses `id`/`replyTo` with a pending-request table and timeout;
  responses for unknown/expired ids are logged and ignored, never delivered to the wrong caller.
- Server push events are typed domain events after the Data layer decodes them; features do not
  parse raw frames.
- Subscriptions/topics have explicit subscribe/unsubscribe messages and are re-established after
  reconnect. Keep topic ownership per feature/session; avoid leaking subscriptions after a
  feature closes.
- Delivery is not exactly-once: across reconnects and background suspension, messages can be
  lost or duplicated. Attach sequence or message ids where either matters; deduplicate in the
  Data layer and reconcile with a snapshot/cursor after reconnect.
- Keep payloads small and typed; do not put secrets, access tokens, or PII in logs.

## Outbound messages and queues

- Interactive sends fail fast if disconnected (surface an error to the caller) unless the
  feature explicitly needs a queue.
- If offline/queued sending is a product requirement, persist the queue in Data (durable storage,
  ordered, bounded, account-scoped) and define retry/ack/dedupe rules like the persistence/network
  section in `mvvm-clean-architecture.md`. A socket's in-memory buffer is not durability.
- Ack-required messages stay pending until acknowledged or timed out; retry only idempotent
  message types, or use operation ids the server deduplicates.

## Reconnect policy

- Exponential backoff with jitter and a maximum delay; bound attempts where appropriate, but
  reconnect on connectivity/foreground events rather than burning battery in a tight loop.
- Reset backoff after a stable connection; refresh auth before reconnecting if the close reason
  indicates expiry.
- Re-subscribe and reconcile state after reconnect (fetch a snapshot or replay from a cursor);
  do not assume the server still has prior session state.
- Stop reconnecting on terminal errors (auth revoked, account disabled, protocol mismatch) and
  report a typed error to the repository's consumers.

## App lifecycle and concurrency

- iOS suspends apps in background; sockets and WebSockets are not guaranteed to stay alive.
  Close or idle them according to product need; reconnect and resync on foreground activation.
- Background execution requires platform background modes and is still time-limited; do not
  promise realtime delivery in background unless the platform mechanism supports it.
- Use structured concurrency (`Task`, `AsyncStream`, actors) for ownership/cancellation; every
  receive/send loop must terminate on disconnect/cancellation and must not retain the connection
  owner strongly in a cycle.
- Do not silence cancellation errors or cancel-and-reconnect in a loop without backoff.

## Testing

- Put the state machine and codec behind protocols; inject a fake transport that yields scripted
  frames, drops the connection, sends malformed/oversized frames, and simulates timeouts.
- Unit-test framing/encoding/decoding, envelope version rejection, unknown message types,
  duplicate/out-of-order handling, correlation timeouts, and reconnect/backoff decisions.
- Contract-test against a local test server or loopback WebSocket when available; never depend
  on public servers in unit tests. Control clocks/timers for heartbeat and reconnect tests.
- Verify sign-out/account switch drops subscriptions and queued account-scoped messages; verify
  foreground/background transitions do not leave stale tasks or duplicate receive loops.

## Pitfalls to avoid

- Treating a connected socket as durable truth or assuming events are delivered exactly once.
- Owning a socket in a View/ViewModel, creating a connection per screen, or letting one global
  connection outlive an account switch with the old auth/subscriptions.
- One receive loop per feature/observer, recursive receive callbacks without cancellation, or
  leaking `Task` handles.
- Unbounded queues/buffers or unbounded frames; no max message size or backpressure.
- Hardcoded URLs/tokens, `ws://` in production, or disabling TLS validation.
- Reconnect tight loops without jitter/backoff; reconnecting on terminal auth errors.
- Assuming raw socket `receive` maps one-to-one to a protocol message (TCP stream framing).
- Logging message payloads containing tokens/PII; using `print` instead of structured logging.
