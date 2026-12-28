# Coroutines and Flow

Structured concurrency means every job has an owner, a lifetime, and a cancellation path. Do not
launch work from nowhere and never block the main thread.

## Dispatchers and main safety

- Main thread is for UI only. Suspend functions should be main-safe: switch internally with
  `withContext(Dispatchers.IO)` for disk/network/blocking work and `Dispatchers.Default` for CPU
  work. Do not assume the caller runs on `Dispatchers.IO`.
- Inject dispatchers (constructor parameter or DI qualifier) instead of hardcoding
  `Dispatchers.IO`/`Dispatchers.Main` deep in repositories/testable code; tests substitute test
  dispatchers.
- Use `viewModelScope` for ViewModel work, `lifecycleScope`/`rememberCoroutineScope` at the UI owner,
  and repository/application scopes only where a documented app lifetime exists. Never use
  `GlobalScope` or `runBlocking` in production code.
- Avoid `CoroutineExceptionHandler` as a blanket error strategy; handle recoverable errors at the
  boundary that can respond, and let structured scopes propagate cancellation.

## Structure, parallel work, and cancellation

- Prefer `coroutineScope { ... }` for child lifetimes and `async`/`await` for parallel independent
  work; `supervisorScope`/`SupervisorJob` only when one child's failure must not cancel siblings,
  with explicit per-child error handling.
- Cancellation is cooperative: check `isActive`/call `ensureActive()` in long loops, rethrow
  `CancellationException`, and never swallow it in broad catches or `runCatching` (which catches
  cancellation unless you rethrow it).
- Use `withTimeout`/`withTimeoutOrNull` for bounded waits; `withTimeout` throws
  `TimeoutCancellationException` on expiry, while only `withTimeoutOrNull` returns null.
  `withTimeout` uses the coroutine's delay/clock, so tests using `runTest` advance virtual time
  without a `Clock` parameter. Keep production timeouts short enough and handle the result/exception.
- Cleanup belongs in `finally`; use `withContext(NonCancellable)` only for short cleanup that must
  run while cancelling, never for general I/O.
- Callback bridges with `suspendCancellableCoroutine`: guard one-shot resumption with an atomic/lock
  flag, resume with success/failure on every path, and register `invokeOnCancellation` so the
  underlying callback is removed. Test cancel-before-install and double-callback paths.

## Flow, StateFlow, and SharedFlow

- A `Flow` is cold; `StateFlow` is hot, conflation-friendly, and requires an initial value;
  `SharedFlow` is a hot broadcast with replay/buffer/overflow configuration. Choose by semantics,
  not convenience.
- Expose `StateFlow<UiState>` from ViewModels with `stateIn(viewModelScope,
  SharingStarted.WhileSubscribed(5_000), initial)` when deriving from upstream flows; the timeout
  avoids restarting work across quick configuration changes. Do not `stateIn(GlobalScope, ...)`.
- Collect on the UI with `collectAsStateWithLifecycle`/`repeatOnLifecycle` so collection stops when
  the screen is not started. Do not use bare `collect` in `LaunchedEffect` without lifecycle
  awareness unless the effect is genuinely tied to that composition and cancellation is intended.
- Use `flowOn(dispatcher)` to move upstream producers; do not change context inside a flow builder
  in ways that violate Flow's context-preservation rule. Use `catch` for upstream exceptions;
  downstream exceptions are handled at the collector. Never let cancellation be replaced by an
  error value.
- `callbackFlow`/`channelFlow` must `awaitClose`/close and remove listeners; bound channel capacity
  via `buffer`/`Channel` capacity and set `onBufferOverflow` on the `Channel`/`MutableSharedFlow`
  (not as a `callbackFlow` parameter), and make producer cancellation cooperative. Realtime
  fan-out needs subscriber tracking and cleanup in `onCompletion`/`onTermination`-equivalent.
- Use `combine`, `flatMapLatest`, `debounce`, `distinctUntilChanged` deliberately; search/query
  pipelines should cancel superseded requests with `flatMapLatest` and avoid stale results.
- Do not use `SharedFlow` as a fire-and-forget event bus; one-shot UI event semantics live in
  `references/lifecycle-and-navigation.md`.

## Error modeling

- Distinguish cancellation from failure. Return typed results/exceptions at domain boundaries and
  map transport/storage errors to user-meaningful failures in the presentation layer; never display
  raw exception messages.
- Avoid `try { ... } catch (e: Throwable) { ... }` wrappers; catch specific errors and always
  rethrow `CancellationException` before handling other failures.
- Do not use `Result` as a lazy container for every function unless the project already uses it as
  the error contract; be consistent with the repository's error type.

## Testing hooks

- Use `kotlinx-coroutines-test` (`runTest`, `StandardTestDispatcher`/`UnconfinedTestDispatcher`) and
  injected dispatchers; advance virtual time instead of real sleeps. Test cancellation, timeout,
  stale-result suppression, and continuation double-resume races.

```kotlin
// WRONG: GlobalScope + blocking I/O on caller context + swallowed cancellation
fun load(query: String) {
    GlobalScope.launch {
        try {
            results.value = withContext(Dispatchers.Main) { repository.search(query) }
        } catch (e: Exception) {
            error.value = e.message
        }
    }
}

// RIGHT: owned scope, main-safe repository, cancellation rethrown, bounded work
fun load(query: String) {
    searchJob?.cancel()
    searchJob = viewModelScope.launch {
        try {
            val fresh = repository.search(query) // suspend, main-safe internally
            _uiState.update { it.copy(results = fresh, error = null) }
        } catch (cancellation: CancellationException) {
            throw cancellation
        } catch (error: SearchException) {
            _uiState.update { it.copy(error = error.toUserMessage()) }
        }
    }
}
```

`SearchException`, `repository`, and `searchJob` above are illustrative app-owned types/fields.
