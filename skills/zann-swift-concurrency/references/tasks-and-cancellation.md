# Tasks and cancellation

## Structured vs unstructured

- `async let` for a fixed small number of independent child tasks; `TaskGroup`/`withTaskGroup`
  for dynamic collections. Children finish/cancel with the parent scope.
- `Task { }` is unstructured: it inherits actor context but outlives the scope that created it
  unless cancelled. Give it an owner (feature model/store), store the handle, cancel on teardown or
  when replacing work.
- `Task.detached { }` inherits no actor/task-local context and is rarely the right default; use
  only for explicitly independent background work with explicit cancellation/cleanup.
- In SwiftUI, `.task`/`.task(id:)` tie work to view lifetime and cancel/restart on disappear/id
  change. Do not start tasks in `body` or view `init`.

## Cancellation

- Cancellation is cooperative. Long loops/series must check `Task.isCancelled` or call
  `try Task.checkCancellation()`; otherwise cancelled tasks keep consuming resources.
- Propagate `CancellationError` out of async functions; don't convert it to a user-facing error.
  If a repository maps errors, handle cancellation before generic failure mapping.
- Clean up partial work in `defer`/`withTaskCancellationHandler`; release resources, close
  streams, and remove observers. Test cancellation mid-flight, not only happy paths.
- Debounce/search flows should cancel the previous task or use `.task(id:)`; stale results must
  not update state after newer input.

## Timeouts and races

- Implement timeouts by racing an operation against a clock sleep in a task group; cancel the
  group when one finishes, and distinguish timeout from transport errors.
- Avoid `DispatchSemaphore`/locks across async boundaries; blocking the main actor deadlocks tasks
  that need main-actor progress. Prefer `async` APIs and structured concurrency.
- A continuation/timeout race must resume exactly once; guard cancellation so the losing branch
  exits cleanly.

## WRONG/RIGHT task patterns

Examples use illustrative app types (`SearchService`, `ResultItem`, `TimeoutError`); `FetchResult`
below is a concrete result type for the example. `ObservableObject` is shown for older targets;
use `@Observable` on iOS 17+/macOS 14+ and follow `zann-swiftui`.

```swift
// WRONG: each tap spawns overlapping work that is never cancelled
Button("Search") { Task { await search(query) } }

// RIGHT: replace/cancel previous work; tie to owner lifetime
@MainActor
final class SearchModel: ObservableObject {
  @Published var results: [ResultItem] = []
  @Published var errorMessage: String?
  private let service: SearchService
  private var searchTask: Task<Void, Never>?
  init(service: SearchService) { self.service = service }
  func search(_ query: String) {
    searchTask?.cancel()
    searchTask = Task { [weak self] in
      guard let self else { return }
      do {
        let results = try await service.search(query)
        guard !Task.isCancelled else { return }
        self.results = results
      } catch is CancellationError {
        return
      } catch {
        self.errorMessage = String(localized: "Search failed")
      }
    }
  }
}
```

```swift
// WRONG: long loop ignores cancellation
for item in items { await process(item) }

// RIGHT: check cooperative cancellation and propagate CancellationError
for item in items {
  try Task.checkCancellation()
  await process(item)
}
```

```swift
// WRONG: blocking the main actor/semaphore to wait for async work
DispatchSemaphore(value: 0).wait() // can deadlock

// RIGHT: stay async; implement timeouts with an optional sentinel so cancelling the timer
// does not surface a phantom CancellationError from group scope exit
try await withThrowingTaskGroup(of: FetchResult?.self) { group -> FetchResult in
  group.addTask { try await service.fetch() }
  group.addTask {
    do {
      // Task.sleep(for:) needs iOS 16+/macOS 13+; on older targets use the nanoseconds form.
      try await Task.sleep(for: .seconds(5))
      return nil // timeout sentinel
    } catch is CancellationError {
      return nil // cancelled timer ends silently
    }
  }
  defer { group.cancelAll() }
  guard let first = try await group.next() else { throw TimeoutError() }
  try Task.checkCancellation() // caller cancellation must rethrow, not become TimeoutError
  if let result = first { return result }
  throw TimeoutError()
}
```

`FetchResult` is an illustrative concrete result type for the example.

Verify: who owns each task, when is it cancelled, and does cancellation propagate to child tasks?
Never force-unwrap `group.next()`; handle the exhausted group explicitly.
