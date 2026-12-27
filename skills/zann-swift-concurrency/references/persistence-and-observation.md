# Observation and persistence concurrency

## Observation framework and isolation

- `@Observable` models are usually UI-bound; isolate them to `@MainActor` when they drive SwiftUI
  views, and don't pass them into background tasks. Pass immutable snapshots/results across
  isolation boundaries instead.
- If a model needs background mutation, move that state into an `actor` service and publish
  immutable snapshots back to the main-actor model. Re-validate state after awaits; don't assume a
  main-actor value stayed unchanged while a background task ran.
- Observation tracking is view-driven; avoid mutating observable models from background threads.
  Batch updates appropriately and avoid frequent cross-actor pings for UI state.
- Keep formatters/decoders out of observable model computed properties that are read per row;
  compute/caches with clear ownership.

## Core Data and database concurrency

- Never pass `NSManagedObject` instances across queues/actors. Pass `NSManagedObjectID` or
  immutable DTO value types and fetch on the destination context.
- Use the context's `perform`/`performAndWait` (async `perform` where available) for all access;
  `container.newBackgroundContext()` creates a private-queue background context — save/merge
  deliberately. The `viewContext` main-queue context is for UI reads/mutations only.
- Keep repositories/actors as the app-facing boundary; domain models are Sendable value types
  mapped on the context's queue. Don't leak contexts or managed objects into features.
- Handle conflicts/merge policies, batching large imports with autosave disabled/bounded batches,
  and cancellation checks between batches. Migrations run explicitly; don't silently destroy a
  store on failure.
- SwiftData/`@Model`/ModelActor APIs require availability gates and their own isolation rules; if
  used, keep models/contexts on their owning actor and map to Sendable domain values at boundaries.

## Testing

Test background writes with background contexts, conflict handling, and cancellation; verify no
main-thread context access from background tasks and that UI receives only Sendable values.

## WRONG/RIGHT persistence/observation patterns

Examples use illustrative app-owned types (`ItemEntity`, `PersistenceError`, `container`, `service`).

```swift
// WRONG: touching a managed object off its context's queue
func name(of object: ItemEntity) -> String { object.name }

// RIGHT: pass managed object IDs/values across contexts and use perform (iOS 15+ async)
func name(of objectID: NSManagedObjectID) async throws -> String {
  let context = container.newBackgroundContext()
  return try await context.perform {
    guard let object = try context.existingObject(with: objectID) as? ItemEntity else {
      throw PersistenceError.notFound
    }
    return object.name
  }
}
```

```swift
// WRONG: mutating an @Observable UI model from a background actor/service
Task.detached { self.profile = try await service.load() }

// RIGHT: service returns a Sendable snapshot; MainActor model applies it
func refresh() async throws {
  let snapshot = try await service.load() // service is actor/nonisolated
  profile = snapshot // MainActor-isolated model assignment
}
```

Large imports: batch writes, check cancellation between batches, define merge/conflict policy, and
keep object IDs/DTOs across actor boundaries instead of managed objects. For SwiftData/`@Model` on
newer OS versions, confirm availability and isolate model contexts to their owning actor; map to
Sendable domain values before crossing back to UI/background layers.
