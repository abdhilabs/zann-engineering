# Isolation and actors

## Reading project settings

Swift 5/6 projects can behave very differently depending on build settings. Check:

- Swift language mode (`swiftLanguageModes`/`-swift-version`; Xcode "Swift Language Version").
- Strict concurrency level (`StrictConcurrency` targeted/complete or `SWIFT_STRICT_CONCURRENCY`).
- Default actor isolation (`SWIFT_DEFAULT_ACTOR_ISOLATION` / `.defaultIsolation(MainActor.self)`) —
  newer projects may default to MainActor isolation.
- Approachable concurrency / upcoming features (`SWIFT_APPROACHABLE_CONCURRENCY`, individual
  `SWIFT_UPCOMING_FEATURE_*` flags).
- Deployment target and `@available` constraints for newer concurrency features.
- Ownership/approachable-concurrency features (`@concurrent`, `nonisolated(nonsending)`,
  `Task.immediate`, isolated deinit constraints) vary by Swift/Xcode version — verify the exact
  toolchain/language mode before using or advising them. `sending` parameters/results shipped in
  Swift 6.0 (SE-0430).

Do not guess these values. They change whether a diagnostic means "add `await`" or "move work to
the correct isolation domain".

## Choosing an isolation domain

| Code | Suggested isolation |
| --- | --- |
| SwiftUI views, UIKit view controllers, UI state | `@MainActor` (UI-bound) |
| Mutable state shared by concurrent callers | `actor` instance |
| Pure value transformations, hashing, parsing | `nonisolated static` methods / type members |
| Long I/O or CPU work | Off-main actor/task; return to main for UI updates |

- Actor state is protected, but each `await` is a suspension point where other calls can run.
  Revalidate preconditions after every suspension instead of assuming state did not change.
- Avoid creating one giant actor for unrelated resources; group state that shares invariants.
- Do not hop actors merely to avoid a compiler warning. Prefer passing immutable values and
  returning results.
- `@MainActor` inheritance: `Task {}` created in a main-actor context starts there; move the
  non-UI portion explicitly (use a nonisolated function or a background task/actor) instead of
  assuming it runs off-main.

## Common diagnostics

- "Non-sendable type cannot cross actor boundary": make the value immutable Sendable or move the
  mutation into the owning actor; do not wrap with `@unchecked Sendable` first.
- "Main actor-isolated property cannot be referenced from nonisolated context": move the access to
  the main actor with `await MainActor.run` or make the caller main-actor isolated.
- "Call to main actor-isolated initializer in synchronous nonisolated context": construct UI-bound
  objects on the main actor or defer construction.

## WRONG/RIGHT isolation patterns

```swift
// WRONG: off-main task mutates UI state directly (illustrative View/state types)
struct DetailView: View {
  @State private var title = ""
  var body: some View {
    Button("Load") {
      Task.detached { title = "Done" } // violates main-actor isolation
    }
  }
}

// RIGHT: main-actor model does compute off-main and applies state on main actor
// (ObservableObject shown for older targets; use @Observable on iOS 17+/macOS 14+)
@MainActor
final class DetailModel: ObservableObject {
  @Published var title = ""
  private let worker: Worker
  init(worker: Worker) { self.worker = worker }
  func load() async {
    let value = await worker.compute()
    title = value // resumes on MainActor
  }
}
```

```swift
// WRONG: actor call re-enters across await; `value` may have changed after fetch
actor Cache {
  private var value: Int?
  func load(_ fetch: () async -> Int) async -> Int {
    if let value { return value }
    let fetched = await fetch()
    value = fetched
    return fetched
  }
}

// RIGHT: coalesce in-flight work or re-check state after every suspension
actor Cache {
  private var value: Int?
  private var inFlight: Task<Int, Never>?
  func load(_ fetch: @escaping @Sendable () async -> Int) async -> Int {
    if let value { return value }
    if let inFlight { return await inFlight.value }
    let task = Task { await fetch() }
    inFlight = task
    let fetched = await task.value
    value = fetched
    inFlight = nil
    return fetched
  }
}
```

```swift
// WRONG: checking state before Task and assuming it on the main actor inside
func refresh() {
  guard isLoggedIn else { return }
  Task {
    // Task inherits MainActor here; network work should not stay on it
    let data = await api.fetchProfile()
    profile = data
  }
}
// RIGHT: isolate model @MainActor, make API call async from a nonisolated service,
// then apply UI state after the await on MainActor.
```

Check: which actor owns this mutable state, which thread performs expensive work, and what can
change while suspended?
