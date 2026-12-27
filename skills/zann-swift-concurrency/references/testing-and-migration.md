# Testing and migration

## Testing concurrency

- Use Swift Testing async tests for new suites; keep XCTest where the toolchain/project has not
  adopted Swift Testing. Test cancellation, teardown, actor reentrancy, and error paths — not only
  linear success flows.
- Control time by injecting a `Clock`/test clock or explicit sleeper; avoid `Task.sleep` sleeps to
  make races "settle". Use expectations/continuations to observe deterministic events.
- Test that abandoning a task cancels work and releases resources; verify deallocation with weak
  references where leaks are plausible.
- Test `Sendable` model invariants by compiling with strict concurrency enabled where practical.
- For performance claims, use Instruments templates on representative hardware; state
  what was measured and don't infer from simulator timing.

## Migration verification

- Before/after each migration slice, run the module tests plus build with the recorded language
  mode/strictness; capture diagnostics count/category rather than overall warning totals.
- Verify cancellation and error paths for async boundaries touched; test any `#available` fallback
  or temporary `@preconcurrency` shim you add or remove.
- Keep migration settings, sequencing, and completion criteria in
  `references/migration-playbook.md`; this section records the test/verification evidence needed
  per slice.

## Review checklist

- Task lifetimes and cancellation paths are explicit; no detached leaks.
- Exceptions are not swallowed; cancellation is propagated; UI mutation is main-actor isolated.
- No unsafe escape hatch without justification and removal plan.
- Tests cover failure/cancellation paths; unverified device/performance checks stated.
