# Diagnostics, linting, and tool selection

## Quick diagnostic triage

| Symptom | First checks |
| --- | --- |
| Non-Sendable crossing boundary | Make value immutable Sendable or move mutation to owning actor |
| Main-actor property used from nonisolated code | Hop with `await MainActor.run` or isolate caller |
| Callback/delegate async conversion warning | Check continuation resume-once and isolation of delegate queue |
| Data race warning in class | Prefer actor or immutable snapshot; don't jump to `@unchecked` |
| Deadlock/Semaphore on main actor | Remove blocking wait; make caller async |

## Choosing the tool

- **Actor** for mutable state with async callers and clear invariant ownership.
- **Global actor** (`@MainActor`, custom data-race domain) for a shared isolation boundary, not as
  a blanket annotation.
- **Lock/`Mutex`** for short synchronous critical sections that cannot await; never hold across
  await. Prefer OS/standard synchronization primitives over ad hoc queues.
- **`@preconcurrency`** only at legacy module boundaries with a removal plan.
- **Unstructured `Task`** only with an owner and cancellation; prefer structured concurrency.

## Linting and strict settings

- Treat concurrency warnings as design feedback; enabling strict concurrency should guide fixes,
  not be satisfied by silencing. Check project lint rules for `@unchecked Sendable`/`nonisolated(unsafe)`
  escape hatches and require justification.
- When a linter flags concurrency, inspect the isolation boundary and ownership first; confirm the
  rule applies to the deployment/toolchain before suppressing. Record suppressions locally with
  reason and follow-up.

## Glossary

- **Isolation domain**: actor/global-actor context that protects state.
- **Sendable**: safe to pass across concurrency domains (value semantics or synchronization).
- **Structured concurrency**: child tasks bounded by parent scope/lifetime.
- **Cooperative cancellation**: tasks observe cancellation and exit cleanly at suspension/checks.
- **Reentrancy**: actor can process another call while suspended at `await`; state may change.
