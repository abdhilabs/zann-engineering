# Async/await basics and async algorithms

## Async/await fundamentals

- Prefer `async` functions/APIs over completion handlers inside new code; bridge legacy callbacks
  only at module boundaries with a thin wrapper that resumes once.
- Await is sequential within a function; use `async let` for a fixed set of independent operations
  and `TaskGroup`/`withThrowingTaskGroup` for dynamic collections. Cancel remaining children when
  one fails/timeout requires it.
- Don't wrap synchronous CPU/IO work in `async` and assume it runs off the main actor; move it to a
  nonisolated/background context or actor. Yield/await between chunks only when truly needed.
- Keep results in order when required (collect task results or index them explicitly); `TaskGroup`
  returns in completion order unless you preserve indices.
- Don't spawn an unstructured task per element in a loop; use task groups with bounded concurrency
  when processing many items.

## Async sequences

- Use `AsyncSequence` operators (map/filter/collect) deliberately; ensure cancellation propagates
  and the sequence finishes/throws cleanly. `for await` itself inserts no cancellation check;
  whether cancellation is observed depends on the sequence's iterator/`next()` (e.g. `AsyncStream`
  responds, a custom sequence may not), so check `Task.isCancelled` in long bodies/producers.
- For debounce/throttle/merge/zip-style operators, prefer a maintained async-algorithms package
  dependency only if already used or clearly justified; otherwise implement simple operators with
  task cancellation and tests. Adding a package is a project dependency decision.
- Avoid accumulating unbounded elements (`collect()` on infinite sequences); bound buffers and
  window/chunk large streams.
- Keep ordering/backpressure contracts documented per sequence; do not assume a sequence is
  single-pass if multiple consumers iterate it (streams are single-consumer).

## Concurrency control

- Bridge event sources to async iteration where available: Combine `publisher.values`,
  `NotificationCenter.default.notifications(named:)` (gate OS availability), and similar
  `AsyncSequence` adapters; cancel the consuming task to tear down observation and keep elements
  Sendable/hopping back to the owning actor as needed.
- Bound parallelism with an async semaphore/actor limiter if work can flood network/disk; rely on
  structured groups plus batching before adding custom primitives.
- Use `withDiscardingTaskGroup` (verify OS availability and toolchain support; gate with
  `#available`) for long-lived groups whose child results are intentionally unused; still bound
  concurrency and cancel on teardown.
- `Task { }` inherits task-local values (`@TaskLocal`); set scoped values with
  `withValue(_:operation:)` and don't use task-locals as global mutable state.
- `Task.immediate` starts work inline before returning to the caller (verify OS/toolchain
  availability and gate); it does not move work off the caller's executor by itself.
- Avoid shared mutable accumulators across tasks; return values from each child and reduce in the
  parent, or use an actor.

## WRONG/RIGHT async patterns

```swift
// WRONG: sequential independent loads; total time adds up
let profile = try await api.profile()
let settings = try await api.settings()

// RIGHT: structured concurrency for independent work; cancel siblings on failure
async let profileTask = api.profile()
async let settingsTask = api.settings()
let (profile, settings) = try await (profileTask, settingsTask)
```

```swift
// WRONG: task per element floods the system and results arrive out of order unbeknownst
for item in items {
  Task { await send(item) }
}

// RIGHT: bounded chunks with a structured task group; preserve offsets across any Collection
let indexedItems = Array(items.enumerated())
var results = Array<SendResult?>(repeating: nil, count: indexedItems.count)
let limit = 4
for chunkStart in stride(from: 0, to: indexedItems.count, by: limit) {
  let chunk = indexedItems[chunkStart..<min(chunkStart + limit, indexedItems.count)]
  try await withThrowingTaskGroup(of: (Int, SendResult).self) { group in
    for (index, item) in chunk {
      group.addTask { (index, try await send(item)) }
    }
    for try await (index, result) in group {
      results[index] = result
    }
  }
}
let output = results.compactMap { $0 }
```

```swift
// WRONG: observing an unbounded stream with collect() or ignoring cancellation in a producer
let all = await stream.collect()

// RIGHT: bound/chunk processing and check cancellation; use debounce/throttle operators
// deliberately (with a maintained package only if already justified) and test lifecycle.
```

When concurrency control is needed, state the desired maximum concurrent operations and how excess
work waits/cancels; never leave it unbounded.
