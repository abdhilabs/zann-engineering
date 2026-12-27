---
name: zann-swift-concurrency
description: Use when writing, reviewing, or fixing Swift concurrency.
---

# Zann Swift Concurrency

Router for Swift Concurrency work.

Target repository conventions and `zann-architecture` own architecture and state ownership;
`zann-ios` owns Swift style/language rules; `zann-swiftui` owns SwiftUI view, navigation, layout,
and availability technique; `zann-swift-concurrency` owns isolation, Sendable, task lifetime, and
cancellation semantics; `zann-android` owns Kotlin/Android language, UI, lifecycle, coroutines/Flow,
persistence/background, resources/accessibility, testing, security, and performance technique.

Swift concurrency scheduling and APIs differ across platforms; verify watchOS/tvOS/visionOS
scheduler and framework behavior rather than assuming iOS/macOS defaults. Availability numbers in
references are iOS values unless stated; check the corresponding macOS/watchOS/tvOS/visionOS
availability and add the same gate/fallback.

## Workflow

1. Read build settings (`Package.swift`/`.pbxproj`): Swift language mode, strict concurrency level,
   default actor isolation, approachable-concurrency flags, deployment targets and OS availability
   floors. If unknown, ask/read — do not guess.
2. Capture the exact diagnostic and offending symbol.
3. Identify the isolation boundary (`@MainActor`, actor instance, global actor, `nonisolated`) and
   whether the code is UI-bound.
4. Check task ownership, lifetime, and cancellation; confirm no heavy/synchronous work runs on the
   caller's actor before the first `await`.
5. Apply the smallest behavior-preserving fix; read only the routed reference below before coding.
6. Verify with builds/tests on the real toolchain; report unverified device/performance checks.

## Route by task

Read the listed reference(s) before implementing or reviewing that topic:

| Task | Reference |
| --- | --- |
| Build settings, isolation domains, actor reentrancy, isolation diagnostics | `references/isolation-and-actors.md` |
| Sendable rules, escape hatches, boundary design | `references/sendable-and-boundaries.md` |
| Structured/unstructured tasks, cancellation, timeouts | `references/tasks-and-cancellation.md` |
| Async/await patterns, task groups, async sequence operators | `references/async-algorithms.md` |
| AsyncStream fan-out, buffering, continuations, realtime | `references/streams-and-continuations.md` |
| Cooperative pool, blocking risks, profiling, memory | `references/threading-and-performance.md` |
| Observation isolation, Core Data/SwiftData contexts | `references/persistence-and-observation.md` |
| Concurrency tests, deterministic clocks, test checklist | `references/testing-and-migration.md` |
| Swift 6 migration settings, sequencing, difficult diagnostics | `references/migration-playbook.md` |
| Symptom triage for unclear diagnostics, tool selection, linting, glossary | `references/diagnostics-and-tooling.md` |

## Non-negotiable rules

- Never guess build settings; isolation advice depends on language mode/strictness/default
  isolation. Runtime APIs introduced after the deployment target (`Mutex`,
  `withDiscardingTaskGroup`, `Task.immediate`, `Task.sleep(for:)`, runtime `@concurrent` execution)
  need OS availability gates and tested fallbacks. Compile-time/language-mode features
  (`@concurrent` declarations, `nonisolated(nonsending)`, `sending`) cannot be gated with
  `#available`; verify toolchain/language mode and supply fallbacks per build configuration.
- No blanket `@MainActor`; justify UI-bound isolation. Never block the main actor/cooperative pool
  with semaphores, locks, sync I/O, or long sleeps.
- Prefer structured concurrency; every unstructured `Task` has an owner, cancellation on teardown,
  and stale-result protection. `Task.detached` needs a stated reason.
- Cancellation is cooperative: check `Task.isCancelled`/`checkCancellation()`, rethrow
  `CancellationError`, and never swallow it in broad catches.
- Prefer immutable `Sendable` value types across boundaries; never use `@unchecked Sendable`,
  `nonisolated(unsafe)`, or `@preconcurrency` without a documented invariant, lint suppression
  where configured, and a removal plan.
- `AsyncStream` is single-consumer; use fan-out/registry for subscribers, bound buffers, and clean
  up in `onTermination`. Continuations resume exactly once on every path.
- Verify with tests for cancellation/lifetime/actor reentrancy; measure performance with
  Instruments/TSAN where available; simulator checks are not device proof.
- Migrate incrementally, one diagnostic category at a time; do not silence diagnostics to make a
  migration look complete.

## Before reporting done

- [ ] Evidence recorded: toolchain settings/build/tests run; cancellation/lifetime tests where applicable.
- [ ] Any temporary isolation escape hatch and removal plan recorded.
- [ ] Remaining device/release or unmeasured checks stated with their impact.
