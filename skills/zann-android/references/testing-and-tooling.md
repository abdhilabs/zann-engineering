# Testing, Gradle, and tooling

Read the build configuration before proposing tests or commands: module structure, `minSdk`/
`compileSdk`/`targetSdk`, version catalog, AGP/Kotlin/Compose setup, test dependencies, flavors, and
existing lint/ktlint/detekt rules. Never invent a dependency or Gradle task that the project does
not declare.

## Build and test layout

- Prefer the repository's Gradle wrapper from the repository root: `./gradlew :module:testDebugUnitTest`
  for local JVM tests, `:module:lintDebug` for Android lint, and `:module:connectedDebugAndroidTest`
  only when an emulator/device is actually available. Use the variant/flavor names the project
  declares; verify with `./gradlew :module:tasks` when unsure.
- Keep code testable by injecting dispatchers, clocks, repositories, and navigation/result
  boundaries. If a test needs `GlobalScope`/real sleeps to pass, fix the production ownership first.
- Compose UI tests belong at the screen/component boundary with fake state and callbacks; verify
  semantics/content descriptions and user-visible outcomes rather than private implementation
  details. Instrumented/Compose UI tests need a device/emulator; Robolectric/JVM tests are an
  alternative only when the project already uses them.

## Coroutines and Flow tests

- Use `kotlinx-coroutines-test` (`runTest`, `StandardTestDispatcher`) and injected dispatchers;
  advance virtual time rather than `Thread.sleep`/`delay`. Avoid `UnconfinedTestDispatcher` when
  testing production code that relies on real suspension ordering; it can hide races.
- Use `MainDispatcherRule`/equivalent test rule (`Dispatchers.setMain`/`resetMain` in `@Before`/
  `@After` or a `TestWatcher`) if the ViewModel touches `Dispatchers.Main`; verify the project's
  existing test rule instead of adding another. Share its test dispatcher/scheduler with `runTest`
  (`runTest(mainDispatcherRule.testDispatcher)`) so virtual time advances the same scheduler.
- Test cancellation, timeout, error mapping, stale-result suppression (for example `flatMapLatest`),
  and continuation double-resume/cancel-before-install. For `StateFlow`, compare states/events
  deterministically; use Turbine or a collector only if the dependency already exists.
- Room tests use in-memory/instrumented databases where supported plus migration tests for schema
  changes; fake repositories at the domain boundary for ViewModel tests. Don't assert against real
  network/time.

## Lint, formatting, and static checks

- Run the repository's configured formatter/linter (ktlint/detekt/Android lint/Metalava or API dump
  tasks if present) and fix real issues; do not reformat untouched code or add suppressions without
  a comment and removal plan. Formatting/line length comes from `.editorconfig`/ktlint/detekt
  configuration (Zann default 160 columns when none exists) — run the declared `ktlintCheck`/`detekt`
  tasks where present. `scripts/check-style.sh` checks the mechanical width/tab/whitespace/EOF
  subset for `.kt`/`.kts` files. `@Suppress`/detekt baseline entries need the same justification as
  code changes.
- Android lint checks manifest/API/resource issues; treat new release-blocking lint errors as
  defects. Unit tests plus lint are not device proof.

## Test cases worth writing

- State transitions: loading -> content/empty/error, retry, refresh while visible, configuration
  change, process-death restoration.
- Failure paths: network/timeout failure, malformed/deep-link input, permission denial/revocation,
  database migration, cancelled work, duplicate/retried requests.
- UI/accessibility: semantics/labels, large font scale, RTL/localization, keyboard/IME behavior,
  TalkBack order where practical.

```kotlin
// WRONG: real sleep and real Dispatchers.Main make the test slow and flaky
@Test
fun loadsItems() = runBlocking {
    val viewModel = ItemsViewModel(realRepository)
    viewModel.load()
    delay(1_000)
    assertEquals(3, viewModel.items.value.size)
}

// RIGHT: shared MainDispatcherRule scheduler, explicit async completion, deterministic
@OptIn(ExperimentalCoroutinesApi::class)
class ItemsViewModelTest {
    @get:Rule val mainDispatcherRule = MainDispatcherRule()

    @Test
    fun loadsItems() = runTest(mainDispatcherRule.testDispatcher) {
        val viewModel = ItemsViewModel(
            repository = FakeItemsRepository(items = listOf(a, b, c)),
        )
        viewModel.load() // viewModelScope runs on Dispatchers.Main (the rule's test dispatcher)
        advanceUntilIdle()
        assertEquals(3, viewModel.uiState.value.items.size)
        assertEquals(false, viewModel.uiState.value.isLoading)
    }
}
```

`ItemsViewModel`, `FakeItemsRepository`, `a`/`b`/`c`, and `MainDispatcherRule` above are illustrative;
install the rule with `Dispatchers.setMain`/`resetMain` and expose its `testDispatcher` so `runTest`
shares the scheduler. If the ViewModel takes an injected dispatcher, pass a
`StandardTestDispatcher(testScheduler)` and keep the rule for any code touching
`Dispatchers.Main`.
