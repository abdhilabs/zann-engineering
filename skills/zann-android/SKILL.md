---
name: zann-android
description: Use when writing, reviewing, or fixing Android code.
---

# Zann Android

Router for Kotlin/Android platform work.

Target repository conventions and `zann-architecture` own architecture and state ownership; `zann-ios` owns Swift style/language rules; `zann-swiftui` owns SwiftUI view, navigation, layout, and availability technique; `zann-swift-concurrency` owns isolation, Sendable, task lifetime, and cancellation semantics; `zann-android` owns Kotlin/Android language, UI, lifecycle, and coroutine/Flow technique.

Defaults target Android phones and tablets; Wear OS, Android TV, Auto, and desktop form factors differ in lifecycle, input, layout, and APIs and need platform verification before applying these rules. Version numbers in references are Android API/SDK values unless stated; verify the corresponding library, Android Gradle Plugin (AGP), Kotlin, and Compose BOM availability and supply the same gate/fallback.

## Workflow

1. Read the module's Gradle files and version catalog first: `minSdk`/`compileSdk`/`targetSdk`, AGP, Kotlin, Compose BOM/compiler setup, BuildConfig/flavors, and existing lint/ktlint/detekt configuration. If unknown, ask/read — do not guess.
2. Apply the target repository's architecture and the ownership decision from `zann-architecture`; preserve existing DI, navigation, and module conventions.
3. State the exact gap or requirement; choose the smallest correct change that preserves behavior.
4. Read only the task-routed reference below; where present, use its WRONG/RIGHT examples to shape the change.
5. Verify with focused tests and the relevant Gradle task/lint, then `git diff --check`; report device/emulator or release checks that were not run.

## Route by task

Read the listed reference(s) before implementing or reviewing that topic:

| Task | Reference |
| --- | --- |
| Kotlin language rules, naming, formatting, nullability, sealed/error modeling | `references/kotlin-style.md` |
| Compose UI, state hoisting, modifiers, layout, lists, previews, navigation UI | `references/compose-ui.md` |
| Coroutines, structured concurrency, Flow/StateFlow/SharedFlow, cancellation | `references/coroutines-and-flow.md` |
| ViewModel, lifecycle, process death, SavedStateHandle, permissions, deep links | `references/lifecycle-and-navigation.md` |
| Room, DataStore, network/cache/sync, WorkManager, foreground/background work | `references/persistence-and-background.md` |
| Resources, strings/plurals, accessibility, localization, theming, window insets | `references/resources-accessibility.md` |
| Gradle, unit/Compose tests, coroutine testing, lint/ktlint/detekt, verification | `references/testing-and-tooling.md` |
| Secrets, component exposure, intents/deep links, backups, R8, release readiness | `references/security-and-release.md` |
| Profiling, recomposition, startup, baseline profiles, jank, memory, battery | `references/performance-and-baseline.md` |

## Non-negotiable rules

- Never guess SDK/AGP/Kotlin/Compose versions; APIs newer than `minSdk` need `@RequiresApi`/version
  checks and a fallback, never an unguarded call. Runtime permission and background limits vary by
  API level — verify against the module's target SDK.
- Keep one source of truth per state; UI state is immutable and flows unidirectionally. ViewModels
  and repositories own work; composables render state and send events, never construct services or
  perform I/O/DB/network work.
- Main safety: no blocking I/O, database work, network calls, or locks on the main thread. Suspend
  functions are main-safe by design; switch to `Dispatchers.IO`/`Dispatchers.Default` internally.
  Never use `GlobalScope` or `runBlocking` in production code; inject dispatchers.
- Never swallow `CancellationException`. Avoid `runCatching` around suspend calls unless it
  rethrows cancellation; model recoverable errors explicitly in the layer that owns recovery.
- ViewModels survive configuration changes, not process death. Store only small restorable UI
  state in `SavedStateHandle`/`rememberSaveable`; re-fetch durable data through the data layer.
- Compose: hoist state, keep types stable, use stable keys in lazy lists, declare `modifier:
  Modifier = Modifier` once, and launch work from lifecycle-aware effect APIs. No side effects or
  state mutation in composition.
- Accessibility and resources are acceptance criteria: `stringResource`/plurals, semantic text
  styles, 48dp minimum touch targets, font-scale/RTL/TalkBack checks, edge-to-edge insets, and no
  hardcoded user-visible strings.
- Persistence and background work are explicit contracts: Room schema migrations and no destructive
  fallback in release; WorkManager for deferrable guaranteed work with unique names and bounded
  retries; never label queued work as confirmed.
- Security: no secrets in APK resources/BuildConfig/logs; explicit `android:exported`; validate
  intents/deep links; immutable `PendingIntent`s; no cleartext in release; back up only deliberate
  data.
- Measure before optimizing; emulator/debug results are not device/performance proof. Report what
  was verified and what remains unverified.

## Before reporting done

- [ ] Evidence recorded: Gradle unit/instrumented/Compose tests and lint run where possible.
- [ ] SDK/API gates, permission/background constraints, and resource/accessibility checks exercised
      or explicitly marked unverified.
- [ ] Remaining device, emulator, release-build, or profiling checks stated with their impact.
