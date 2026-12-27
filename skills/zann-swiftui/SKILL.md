---
name: zann-swiftui
description: Use when writing, reviewing, or refactoring SwiftUI code.
---

# Zann SwiftUI

Router for SwiftUI framework work.

Target repository conventions and `zann-architecture` own architecture and state ownership;
`zann-ios` owns Swift style/language rules; `zann-swiftui` owns SwiftUI view, navigation, layout,
and availability technique; `zann-swift-concurrency` owns isolation, Sendable, task lifetime, and
cancellation semantics; `zann-android` owns Kotlin/Android language, UI, lifecycle, coroutines/Flow,
persistence/background, resources/accessibility, testing, security, and performance technique.

Defaults target iOS/macOS; watchOS/tvOS/visionOS layout, controls, and availability differ and need
platform verification before applying these rules. Availability numbers in references are iOS
values unless stated; check the corresponding macOS/watchOS/tvOS/visionOS availability and add the
same gate/fallback.

## Workflow

1. Read deployment targets, supported OS versions, Xcode/Swift version, and existing
   state/navigation patterns.
2. Apply the repository/architecture state-ownership decision; do not mirror derived state.
3. Choose the smallest fitting API and gate anything newer than the minimum OS with a fallback.
4. Read only the task-routed reference below; where present, use its WRONG/RIGHT examples to shape
   the change.
5. Update previews/tests for loading, error, empty, content, and size/text variants.
6. Verify build/tests on the changed flow; check Dynamic Type/VoiceOver/reduced motion; measure
   changed hot paths or state the unverified checks.

## Route by task

Read the listed reference(s) before implementing or reviewing that topic:

| Task | Reference |
| --- | --- |
| State ownership, Observation, environment, SwiftData/`@Query`, `onChange` | `references/state-and-environment.md` |
| View identity, `ForEach`, branches, subview extraction, modifier order | `references/view-structure-and-modifiers.md` |
| Composition pointers, text/controls, environment/preferences | `references/composition-and-layout.md` |
| Adaptive layout rules, Grid/Layout, ScrollView/paging/scroll APIs | `references/layout-and-scrolling.md` |
| Lists, lazy containers, images, performance measurement | `references/lists-images-performance.md` |
| NavigationStack/SplitView, deep links, sheets/alerts | `references/navigation-and-presentation.md` |
| Dynamic Type, VoiceOver, animation, reduce motion | `references/accessibility-animation.md` |
| String catalogs, formatting, RTL, localization testing | `references/localization.md` |
| Focus, previews, rich text editing, toolbars/titles | `references/focus-previews-text-toolbars.md` |
| Swift Charts marks/axes/selection/accessibility/performance | `references/charts.md` |
| macOS scenes, commands, window styling, AppKit interop | `references/macos-windowing.md` |
| Document apps, UIKit interop, WebKit wrappers/security | `references/documents-and-webkit.md` |
| Liquid Glass adoption, gating, fallbacks | `references/liquid-glass-latest-apis.md` |
| Instruments/xctrace profiling and measured fixes | `references/performance-and-tracing.md` |
| `#available`, fallbacks, deprecation and SDK migration | `references/availability-and-migration.md` |
| iPad/large display/foldable adaptive shells | `references/large-display-layouts.md` |

## Non-negotiable rules

- Single source of truth for state; mutable state has one owner and async work has an owner and
  cancellation path (see `zann-swift-concurrency` for isolation/cancellation details).
- Views never construct services/singletons; dependencies are injected by the app/composition root.
- Stable identity for rows and stateful branches; identities come from domain values.
- Every reachable API newer than the minimum OS has an availability gate; exercise the fallback
  path where it can occur and state any fallback left untested.
- No I/O, blocking work, or expensive formatting inside `body`/`init`; downsample images during
  decode and use lazy containers for large collections.
- Accessibility and localization are acceptance criteria: semantic text styles, labels/order,
  reduced motion, 44pt iOS hit targets, string catalogs, RTL/long-translation checks.
- Measure before optimizing; simulator/debug results do not prove device/release behavior.

## Before reporting done

- [ ] Evidence recorded: targets built, tests/previews run, changed flow checked where possible.
- [ ] Availability/accessibility/localization checks exercised or explicitly marked unverified.
- [ ] Remaining device-only, profiling, or release checks stated with their impact.
