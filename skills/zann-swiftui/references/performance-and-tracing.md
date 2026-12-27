# Performance and Instruments tracing

## Finding the cause

For view/list/image hot paths, use the measure-first workflow in
`references/lists-images-performance.md`. This file owns profiling/tracing mechanics:

- Reproduce on a representative device (release build where possible); simulator timing/memory is
  not proof of device performance. Capture a reproducible user flow with `os_signpost` around key
  operations.
- Use Time Profiler for CPU stacks, Animation Hitches/SwiftUI instruments for view updates and
  render issues, and Allocations/Leaks for memory.
- For hangs/hitches, correlate main-thread samples: distinguish a blocked main thread (I/O, locks,
  synchronous waits) from CPU-bound work. Fix the measured category instead of guessing.

## Trace workflow

- Record a short trace of a single interaction using Instruments or `xctrace record` (Xcode
  command-line tooling). Include signposts for load/start/end events and note the device/OS.
- Analyze CPU profile, hangs/hitches, SwiftUI updates, and memory lanes; correlate timestamps to
  user actions using signposts. Keep traces reproducible and compare against a baseline.
- Avoid shipping instrumentation that logs PII/secrets; strip debug-only signposts from release or
  keep them content-free.

## Common fixes

See `references/lists-images-performance.md` for list/image cost controls and measurement checks.
