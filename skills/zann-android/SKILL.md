---
name: zann-android
description: Use when writing, reviewing, or fixing Android code.
---

# Zann Android

Router for Kotlin/Android platform work.

Target repository conventions and `zann-architecture` own architecture and state ownership; `zann-ios` owns Swift style/language rules; `zann-swiftui` owns SwiftUI view, navigation, layout, and availability technique; `zann-swift-concurrency` owns isolation, Sendable, task lifetime, and cancellation semantics; `zann-android` owns Kotlin/Android language, UI, lifecycle, coroutines/Flow, persistence/background, resources/accessibility, testing, security, and performance technique.

Defaults target Android phones and tablets; Wear OS, Android TV, Auto, and desktop form factors differ in lifecycle, input, layout, and APIs and need platform verification before applying these rules. API-level notes in references are Android SDK values; verify them against the module's
`build.gradle.kts` (`minSdk`/`targetSdk`) and the version catalog (libraries/BOM/AGP/Kotlin) before
applying.

## Workflow

1. Read the module's Gradle setup first: `settings.gradle.kts`/`settings.gradle`, root/module `build.gradle.kts`/`build.gradle`, and `gradle/libs.versions.toml` when present; record `minSdk`/`compileSdk`/`targetSdk`, AGP, Kotlin, Compose BOM/compiler plugin, BuildConfig/flavors, and lint/ktlint/detekt configuration. If unknown, ask/read — do not guess.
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

- Never guess SDK, AGP, Kotlin, Compose BOM, or formatter versions; read the Gradle files and version
  catalog first.
- APIs newer than `minSdk` need `@RequiresApi`/version checks and a fallback; never issue an
  unguarded call.
- Runtime permission, background, and edge-to-edge behavior varies by `targetSdk`; verify against
  the module's declared target before relying on it.
- Keep one source of truth per state; UI state is immutable and flows unidirectionally.
- ViewModels and repositories own work; composables render state and send events, never construct
  services or perform I/O, DB, or network work.
- No blocking I/O, database work, network calls, or locks on the main thread. Suspend functions must
  be written main-safe; suspending alone does not change dispatchers. Never use `GlobalScope` or
  `runBlocking` in production code; inject dispatchers.
- Never swallow `CancellationException`; rethrow cancellation in broad catches. Avoid `runCatching`
  around suspend calls unless it rethrows cancellation.
- ViewModels survive configuration changes, not process death; keep only small restorable UI values
  in `SavedStateHandle`/`rememberSaveable` and re-fetch durable data.
- Compose: hoist state, keep types stable, use stable lazy-list keys, declare `modifier: Modifier =
  Modifier` once, use composition-scoped effect APIs (`LaunchedEffect`/`DisposableEffect`) and
  lifecycle-aware flow collection, and never mutate state or run side effects in composition.
- Accessibility and resources: use `stringResource`/plurals, semantic text styles, 48dp minimum
  touch targets, font-scale/RTL/TalkBack checks, and edge-to-edge insets; never hardcode
  user-visible strings.
- Room: export schemas and write explicit migrations; never ship `fallbackToDestructiveMigration()`
  in release.
- WorkManager is for deferrable guaranteed work with unique names and bounded retries; never label
  queued work as confirmed.
- Security: no secrets in APK resources, `BuildConfig`, or logs; declare `android:exported`
  explicitly; validate intents/deep links; use immutable `PendingIntent`s; no cleartext in release;
  back up only deliberate data.
- Measure before optimizing; emulator/debug results are not device/performance proof.

## Before reporting done

- [ ] Evidence recorded: Gradle unit/instrumented/Compose tests and lint run where possible.
- [ ] SDK/API gates, permission/background constraints, and resource/accessibility checks exercised
      or explicitly marked unverified.
- [ ] Remaining device, emulator, release-build, or profiling checks stated with their impact.
