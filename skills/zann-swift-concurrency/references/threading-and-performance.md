# Threading, performance, and memory

## Threading model

- Swift Concurrency schedules nonisolated work on a cooperative thread pool, but behavior depends
  on toolchain/settings: under approachable concurrency/Swift 6.2-style
  `nonisolated(nonsending)` semantics, a plain nonisolated async function runs on the caller's
  executor (which may be the main actor). Verify build settings before claiming work is off-main;
  use `@concurrent`, an actor, or explicit isolation to guarantee off-main execution. Never block
  a cooperative or main-actor thread (semaphores, sync file/network I/O, long CPU loops).
- Keep UI and UI-bound objects on the main actor. Move decoding, parsing, image processing, and
  database/disk work to background actors/nonisolated contexts; hop back only to update state.
- Task priorities are hints; don't rely on them for correctness or strict scheduling. Use
  structured cancellation and dependencies instead.
- Actor hops have overhead; avoid chatting frequently between actors for per-element work — batch
  inputs/outputs and keep critical sections small.

## Performance measurement

- Measure with Instruments (Time Profiler, Swift Concurrency/SwiftUI instruments, Thread Sanitizer
  where available); simulator results do not prove device scheduling/thermal behavior.
- Look for main-actor starvation (synchronous waits, huge JSON decode, image resize on main),
  excessive actor contention, and unbounded task fan-out.
- Avoid creating a task per row/element; bound concurrency and coalesce updates. Batch UI state
  mutations to reduce invalidation frequency.
- State what was measured on which configuration; do not claim concurrency performance from
  reasoning alone.

## Memory management

- Tasks capture their closures strongly: use `[weak self]` when the task outlives the object and a
  cycle is plausible, then re-check after await. Avoid blanket weak captures that complicate logic.
- Cancel/clear stored task handles on teardown; long-lived tasks holding models/screens leak memory
  and stale state. Verify deallocation with weak-reference tests where cycles are likely.
- Large values crossing actor boundaries are copied: prefer immutable Sendable value snapshots,
  avoid passing entire datasets repeatedly, and release buffers/images when screens disappear.
- Don't retain `AsyncStream` continuations/producers after termination; clean up in
  `onTermination` and cancel timers/observers.
