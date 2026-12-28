# Performance, startup, and baseline profiles

Measure on a representative device with a release/profileable build; debug builds and emulators
do not prove frame rate, memory, startup, or battery behavior. Start with the smallest measurement
that identifies the bottleneck, fix it, then re-measure the same scenario.

## Profiling tools and workflow

- Use Macrobenchmark for startup/jank (cold/warm/hot startup, frame timing, scroll) and
  `BaselineProfileRule` to generate baseline profiles where the project already supports them.
  Record the device/API level/build type and what changed. Macrobenchmark/Baseline Profile libraries
  are project dependencies; add them only when the repository's build declares/approves them.
- Use Perfetto/System Trace, Android Studio profiler, JankStats, and Layout Inspector for
  recomposition counts; StrictMode (debug only) catches disk/network on the main thread. Use
  `trace("section")`/perfetto SDK if already present; do not add heavy tracing dependencies casually.
- For Compose jank/recomposition: use Layout Inspector with recomposition counts, check unstable
  parameters/collections, read state in the right phase, defer state reads with lambdas where
  needed, and keep lazy list items cheap. Use `@Immutable`/`@Stable` only when the contract is
  genuinely true (immutable data classes/collections) and consult the Compose compiler's stability
  reports/configuration to fix unstable parameters rather than annotating blindly. Do not guess;
  compare before/after measurements.
- Measure startup as time to useful content, not just first frame. Identify startup work: DI graph
  cost, synchronous disk reads, eager init, heavy initial network calls, and large resources. Move
  deferrable work off the critical path and kick it off lazily when the screen needs it.
- Images/bitmaps: decode/downsample to display size off the main thread, cache deliberately, and
  cancel requests when views leave; a lazy list does not eliminate image/decode/memory cost.
- Memory/leaks: inspect heap dumps for retained Activity/View/Context/ViewModel references, large
  bitmaps, and listener/coroutine leaks; release resources on dispose. Battery/network: batch and
  back off retries, respect WorkManager constraints, and avoid polling in foreground/background.
- Emulator profiling is useful for rough smoke checks only; state missing device measurement as a
  verification limit rather than claiming a win.

## Quick wins to check before optimizing

- Blocking I/O/DB/network/locks on main; `runBlocking`; unowned coroutines; frequent allocations or
  formatter creation in composition; `String` concatenation in draw/recomposition paths.
- Recomposition scope too wide (state read high in the tree), unstable lambda/object parameters
  without `remember`/stable types, unnecessary `derivedStateOf`, wrong `LazyColumn` keys/content
  types, nested scroll containers, fixed layouts forcing relayout at large fonts.
- Unbounded or duplicate network retries, polling intervals too aggressive, uncancelled flows
  keeping observers alive, oversized image decode, and startup initialization in `Application`.

```kotlin
// WRONG: eager work and blocking reads on main during startup/composition
class App : Application() {
    override fun onCreate() {
        super.onCreate()
        File(filesDir, "config.json").readText() // StrictMode/startup violation
    }
}

@Composable
fun Screen(items: List<Item>) {
    val formatted = items.map { expensiveFormat(it.date) } // recomputed every recomposition
    Text(text = "items: ${formatted.size}")
}

// RIGHT: defer to background/owned work and derive/remember at the right boundary
class App : Application() {
    // construct lazy DI graph; initialize heavy components off-main or on demand
}

@Composable
fun Screen(models: List<ItemRowModel>) { // formatted in production code/store, stable model
    Text(text = pluralStringResource(R.plurals.items_count, models.size, models.size))
}

suspend fun loadConfig(filesDir: File): Config =
    withContext(Dispatchers.IO) { parseConfig(File(filesDir, "config.json").readText()) }
```

`App`, `Config`, `parseConfig`, `ItemRowModel`, and resource ids above are illustrative app-owned
types; use the project's DI and formatter conventions.
