# Streams and continuations

## AsyncStream lifecycle

- Each `AsyncStream`/`AsyncThrowingStream` has one consumer. For fan-out, a connection/session owner
  keeps a subscriber registry and creates a stream per subscriber; reconnect logic must not finish
  existing subscriber streams unless the connection is explicitly closed or terminally failed.
- Use bounded buffering deliberately: `.bufferingNewest(n)`/`.bufferingOldest(n)` drop excess;
  default buffering keeps all until consumed. Define overflow policy and never assume exactly-once
  or lossless delivery across reconnects/suspension.
- Set `onTermination` to remove subscribers/cancel producers; check cancellation inside producer
  loops and stop work when consumers stop iterating.
- Async sequences may throw; map failures explicitly and finish streams on terminal errors so
  consumers don't hang.

## Continuations

- `withCheckedContinuation`/`withCheckedThrowingContinuation` must resume exactly once on every
  path: success, failure, and cancellation. Double-resume traps; missing resume hangs the caller.
- When bridging delegate callbacks, store/resume the continuation once and clear it afterward;
  resume with `CancellationError` if the surrounding task cancels and the API supports cancellation.
- Prefer `withTaskCancellationHandler` to register cancellation propagation; be careful the
  handler can run before/during the operation, so synchronize state with a lock/actor.
- Avoid `withUnsafeContinuation` unless performance is proven; checked continuations catch lifetime
  mistakes in tests.

## Realtime and reconnect semantics

- Messages can be lost or duplicated across reconnect/background transitions; attach sequence or
  message ids and deduplicate in Data; reconcile with a snapshot/cursor after reconnect.
- Keep receive loop restartable; don't recursively start callbacks. Bound reconnect backoff and
  expose connection state; surface terminal auth/close failures distinctly from transient drops.

## WRONG/RIGHT stream and continuation patterns

```swift
// WRONG: one AsyncStream property; second consumer steals/breaks events
var events: AsyncStream<Event> { stream }

// RIGHT: per-subscriber stream returned by the connection manager; reconnect keeps it alive
func events() -> AsyncStream<Event> {
  connection.subscribe()
}
// Manager keeps registry/fan-out and finishes subscriber streams only on terminal close.
```

```swift
// WRONG: continuation can be resumed twice (cancellation handler + callback)
func load(_ completion: @escaping @Sendable (Result<Data, Error>) -> Void) async throws -> Data {
  try await withCheckedThrowingContinuation { continuation in
    completion { continuation.resume(with: $0) }
  }
}

// RIGHT: illustrative one-shot gate + cancellation completion; never leave the continuation suspended
func load(
  start: (@escaping @Sendable (Result<Data, Error>) -> Void) -> Void,
  cancel: @escaping @Sendable () -> Void,
) async throws -> Data {
  let gate = OnceGate<Data>() // app-local pseudo-code helper (lock/Mutex, one resume only)
  return try await withTaskCancellationHandler {
    try await withCheckedThrowingContinuation { continuation in
      // If cancellation already arrived, install must resume this continuation immediately.
      gate.install(continuation)
      start { result in gate.resume(with: result) }
    }
  } onCancel: {
    cancel()
    gate.fail(CancellationError()) // ensure cancelled tasks complete instead of hanging
  }
}
```

```swift
// WRONG: stream never finishes/cleans up when consumer stops; producer keeps running
let stream = AsyncStream<Event> { continuation in
  timer.schedule { continuation.yield(.tick) }
}
// RIGHT: cancel timer in onTermination; check Task.isCancelled in producer loop
let stream = AsyncStream<Event> { continuation in
  let task = Task {
    for await event in source {
      guard !Task.isCancelled else { break }
      continuation.yield(event)
    }
    continuation.finish()
  }
  continuation.onTermination = { _ in task.cancel() }
}
```

`OnceGate` above is a small one-shot wrapper you implement and test for double-resume protection;
do not assume a continuation is safe to resume from multiple callbacks. Because `onCancel` is
synchronous and cannot `await` an actor, the gate must be protected by a synchronous lock/`Mutex`
rather than an actor. The gate must record a terminal failure/cancellation even when `onCancel`
runs before `install`, and `install` must resume immediately with that error when a terminal state
already exists; otherwise the task hangs forever. Test both orderings: cancel-before-install and
cancel-after-install.
