# Sendable and boundaries

## Sendable rules of thumb

- Non-public, non-frozen structs/enums (and public frozen types) get implicit `Sendable` when their
  stored properties are Sendable; public non-frozen structs/enums must explicitly declare
  `: Sendable`. Prefer `struct`/`enum` with `let` properties for models.
- `final class` can be Sendable only if immutable (`let` Sendable stored properties) or
  internally synchronized. Mutable shared reference state usually belongs in an `actor` or behind
  a lock.
- Closures crossing isolation boundaries need `@Sendable`; they cannot capture non-Sendable mutable
  state. Capture values rather than `self` when `self` is not Sendable.
- UI objects (`UIView`, `UIViewController`, SwiftUI views/models bound to UI) stay on the main
  actor; don't pass them to background tasks just to satisfy an API signature.

## Escape hatches

Use only when unavoidable, and always record the invariant:

- `@unchecked Sendable`: class promises thread safety manually. Add a comment explaining which
  synchronization/immutability guarantees safety, add the repo's lint suppression if configured,
  and keep a removal plan. If state becomes mutable, move it into an actor or lock.
- `nonisolated(unsafe)`: bypasses isolation checks for a global/static var. Prefer `let`, an actor,
  or a `Mutex`/lock; never add it just to silence a warning.
- `@preconcurrency import`: treats an older module as pre-concurrency. Keep imports narrow and
  audit the types actually crossing boundaries; remove when the dependency updates.
- `assumeIsolated`/unsafe casts: treat as evidence of an ownership bug first.
- `sending` parameters/results (Swift 6.0, SE-0430) transfer non-Sendable ownership across
  boundaries; use them only when ownership is truly transferred, and verify toolchain support. For
  synchronous short critical sections prefer a standard lock/`Mutex` where available
  (availability-gated), otherwise an actor; never hold a lock across `await`.

## Boundary design

- Keep domain/model values Sendable; keep services behind protocols that declare isolation
  explicitly or expose `async` methods.
- Return results across actor boundaries as immutable value snapshots, not live references.
- For shared mutable configuration, use an actor or an immutable snapshot swapped atomically.
- Verify boundaries with tests and strict concurrency enabled on the affected target; do not rely
  only on warnings in a non-strict build.

## WRONG/RIGHT Sendable patterns

```swift
// WRONG: mutable class crosses into a concurrent task
final class Session {
  var token = ""
}
let session = Session()
Task { session.token = "new" } // mutable reference captured by @Sendable closure

// RIGHT: immutable snapshot value, or keep mutation inside an actor
struct SessionSnapshot: Sendable {
  let token: String
}
actor SessionStore {
  private var token = ""
  func update(_ value: String) { token = value }
  func snapshot() -> SessionSnapshot { SessionSnapshot(token: token) }
}
```

```swift
// WRONG: blanket unchecked promise around unsynchronized mutable storage
final class Cache: @unchecked Sendable {
  var values: [String: Data] = [:] // data races
}

// RIGHT: actor or lock; prefer immutable `let` snapshot for read-only sharing
actor Cache {
  private var values: [String: Data] = [:]
  func value(for key: String) -> Data? { values[key] }
  func store(_ data: Data, for key: String) { values[key] = data }
}
```

```swift
// WRONG: passing an observable UI model into background work
Task.detached { await store.save(profileModel) }

// RIGHT: pass a Sendable DTO/value snapshot; `store` is an actor/service with owned lifecycle
let snapshot = profileModel.makeSnapshot()
await store.save(snapshot)
```

For every escape hatch (`@unchecked Sendable`, `nonisolated(unsafe)`, `@preconcurrency`), state the
invariant, the suppression/reason, and the removal plan in the PR.
