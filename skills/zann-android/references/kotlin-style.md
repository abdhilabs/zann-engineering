# Kotlin style and language rules

Use 4-space indentation, LF endings, no tabs, and a trailing newline. Line length follows the
repository's `.editorconfig`/ktlint/detekt/IDE formatter configuration; if no config exists, use
Zann's 160-display-column default (wide CJK/emoji count 2; ZWJ/modifier emoji sequences count once;
inline tabs count 4). Verify enforcement with the project's declared formatter tasks; do not
reformat unrelated code. `scripts/check-style.sh` checks the mechanical width/tab/whitespace/EOF
subset.

## Naming and declarations

- Use PascalCase for types, camelCase for functions/properties/parameters, UPPER_SNAKE_CASE for
  `const val` compile-time constants, lowercase packages without underscores, and descriptive
  boolean names (`isLoading`, `hasAccess`).
- Compose state properties describe state, not the container: `uiState`, `isLoading`,
  `selectedItemId`. Callback parameters read as events (`onRetry`, `onItemSelected`).
- Prefer `val` over `var`; expose read-only `List`/`Set`/`Map` types at boundaries and keep mutable
  collections private. Use `data class` for immutable value/DTO types; use a regular class when
  identity or invariants matter.
- Give declarations explicit visibility when it clarifies the module contract: `internal` or
  `private` for implementation types, public only for actual API. Keep constructors and
  dependencies injected rather than reached through singletons/globals.
- Use default parameter values instead of overload chains. Avoid `lateinit` except where a
  framework pattern requires it; prefer nullable-with-invariant or constructor injection.
- Top-level declarations are for cohesive extensions/constants, not global mutable state or a
  junk-drawer utils file. Prefer members on the owning type or `object`/extension files with a
  narrow purpose.

## Nullability, errors, and control flow

- Avoid `!!`; use `requireNotNull`/`checkNotNull` with an invariant message, safe calls, or early
  returns. Avoid unsafe casts; prefer `as?` plus explicit failure handling.
- Use `sealed interface`/`enum` for closed state, results, and events; handle them exhaustively in
  `when` without a silent `else` when the compiler can enforce it.
- Use `require`/`check` for programmer errors and exceptions for recoverable I/O/network/domain
  failures. Do not use exceptions for normal control flow.
- Use a project-owned sealed result/error type (or the repository's established error contract) for
  recoverable outcomes; do not default to Kotlin `Result<T>` for every function unless the project
  already treats it as its public error contract.
- Never catch broad `Exception`/`Throwable` without a reason and recovery path. In suspending code
  always reset/rethrow `CancellationException` (see `references/coroutines-and-flow.md`).
- Prefer early returns/guard-style checks and simple `if` expressions over deeply nested branches.
  Use `when` for multi-branch mapping; keep pure transformations in small functions.
- Avoid nested scope functions (`let` inside `run` inside `apply`). Choose one clear construct
  (`if (x != null)`, local val, `buildList`) over clever chains.

## Idioms and API shape

- Prefer immutable transformations (`map`, `filter`, `associate`, `buildList`) and explicit types
  at public boundaries; let local variable types be inferred when obvious.
- Use `object`/`companion object` only for real singletons/constants/factories; don't hide mutable
  state or dependency lookup there.
- Extension functions must read naturally on the receiver and live next to their domain; avoid
  extensions that reach into unrelated framework internals.
- Do not create wrappers, mappers, or interfaces without a concrete boundary they protect.

## Formatting and style examples

Snippets are illustrative app-owned types (`Item`, `ItemsApi`, `ItemStore`); `api` is an injected
`ItemsApi` instance and `Log` is the platform logger.

```kotlin
// WRONG: mutable exposed state, force unwrap, broad catch hides cancellation
class ItemStore(private val api: ItemsApi) {
    var items: MutableList<Item> = mutableListOf()
    suspend fun refresh() {
        try {
            items = api.load().toMutableList()
        } catch (e: Exception) {
            Log.e("Items", "failed", e)
        }
    }
}

// RIGHT: read-only state, explicit sealed error contract, cancellation preserved
sealed interface RefreshResult {
    data class Success(val items: List<Item>) : RefreshResult
    data class Failure(val error: IOException) : RefreshResult
}

class ItemStore(private val api: ItemsApi) {
    private val _items = MutableStateFlow<List<Item>>(emptyList())
    val items: StateFlow<List<Item>> = _items.asStateFlow()

    suspend fun refresh(): RefreshResult =
        try {
            val fresh = api.load()
            _items.value = fresh
            RefreshResult.Success(fresh)
        } catch (cancellation: CancellationException) {
            throw cancellation
        } catch (error: IOException) {
            RefreshResult.Failure(error)
        }
}
```

```kotlin
// WRONG: hardcoded user-visible strings in a helper that bypasses resources/plurals
@Composable
fun ItemCountLabel(count: Int) = Text("No items: $count")

// RIGHT: resources/plurals with locale-aware formatting at the UI edge
@Composable
fun ItemCountLabel(count: Int) = Text(
    text = pluralStringResource(R.plurals.items_count, count, count),
    style = MaterialTheme.typography.bodyMedium,
)
```

Keep user-visible strings in resources (`stringResource`/`pluralStringResource`) at the UI edge;
localized formatting belongs in the presentation or resource layer, never in domain entities.
