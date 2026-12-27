# Swift 6 migration playbook

## Settings first

Inspect and record before editing: Swift language mode (5 vs 6), strict concurrency level, default
actor isolation, upcoming features/approachable concurrency, deployment targets, Xcode/Swift
version. If settings are unknown, ask/read them; migration advice differs dramatically by mode.
Newer Xcode project templates may default to MainActor isolation and approachable concurrency —
verify rather than assume.

For diagnostic triage start from the `SKILL.md` route table and
`references/diagnostics-and-tooling.md`; use this playbook for migration sequencing and settings.

## Incremental sequence

1. Pick one module/feature boundary and its tests; avoid whole-repo flag flips.
2. Make domain models/value types immutable `Sendable`; remove global mutable state.
3. Identify UI boundaries; annotate UI models/views `@MainActor` explicitly. Keep background work
   nonisolated/actors.
4. Replace completion handlers with `async` APIs at module boundaries; keep adapters thin and
   resume continuations once.
5. Isolate un-audited dependencies with narrow `@preconcurrency import`; track them for removal.
6. Enable stricter concurrency warnings per target; fix one diagnostic category at a time.
7. Run tests after each slice; add cancellation/error tests. Don't mix unrelated refactors.

## Handling difficult diagnostics

- "Non-sendable captured": split data into Sendable snapshot or keep mutation inside owner actor;
  don't wrap UI objects or mutable collections in `@unchecked Sendable`.
- "Main actor-isolated ... cannot be used": move access to main actor (`await MainActor.run`) or
  redesign API as async isolated; avoid `nonisolated(unsafe)`.
- "Mutation of captured var in concurrently-executing code": copy to local `let`, pass value into
  task, or use actor/AsyncStream; avoid locks unless short synchronous section.
- Generic protocols with associated async requirements: prefer concrete async methods or
  type-erased Sendable wrappers; check availability of typed throws/other newer syntax.

## Completion criteria

Strict diagnostics checked on the target toolchain, tests pass, escape hatches documented with
removal plan, behavior preserved; report what remains warnings-only or unverified.

## WRONG/RIGHT migration patterns

Examples use illustrative app-owned types/functions (`ImageEncoder`, `heavyEncode`, `fetch`).

```swift
// WRONG: blanket @MainActor to silence diagnostics in a service
@MainActor final class ImageEncoder {
  func encode(_ data: Data) async -> Data { heavyEncode(data) } // may block main actor
}

// RIGHT: explicit off-caller execution boundary
actor ImageEncoder {
  func encode(_ data: Data) async -> Data { heavyEncode(data) }
}
// Swift 6.2+ approachable-concurrency projects can also use `@concurrent` on a nonisolated
// async method (verify toolchain/settings); otherwise an actor is the portable choice.
```

```swift
// WRONG: silencing a mutable capture with a lock/unsafe wrapper first
var results: [Item] = []
Task { results.append(contentsOf: try await fetch()) }

// RIGHT: return immutable results from a structured child and assign in the owning context
async let fetched = fetch()
results = try await fetched // owning isolated context; cancellation propagates
```

Do not flip the whole target to Swift 6 mode while suppressing warnings: keep tests green, enable
strict checks incrementally per module/target, and fix one category at a time.

Before/after each migration slice, record: settings (mode/strict/default isolation), diagnostics
count/category, tests run, and any temporary escape hatch with removal plan.
