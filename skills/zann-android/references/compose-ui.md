# Compose UI and state

State flows one way: the screen/model owns state, the composable renders an immutable snapshot and
sends events upward. Composable functions stay pure and cheap; effects have owners.

## State hoisting and ownership

- Hoist state to the lowest common owner that needs it: view-local transient UI (expanded row,
  text-field draft) can use `remember`/`rememberSaveable`; feature state lives in the ViewModel;
  app-wide services/config come from the composition root/DI. Follow the target repository and
  `zann-architecture` for ownership.
- Expose a single immutable `UiState` (data class) from the ViewModel; expose callbacks such as
  `onQueryChanged`, `onRetry`, `onItemSelected`. Do not expose mutable collections or `MutableState`
  across the boundary.
- Compose collects `StateFlow` with `collectAsStateWithLifecycle()` at the screen root (requires the
  lifecycle-runtime-compose dependency; verify it exists). View-local derived state uses
  `derivedStateOf` when inputs change frequently; do not mirror a ViewModel state in `remember`.
- `rememberSaveable` is for small UI values that must survive configuration change/process death,
  not a database. `remember(key1 = ...)`/`rememberSaveable` take input values, not a `key = { ... }`
  lambda. For lazy lists, give rows stable domain keys via `items(items, key = { it.id })` (and
  `contentType` where shapes differ); never use index/random keys for mutable lists.
- Do not construct services, repositories, or `Context`-holding singletons inside composables.
  Accept dependencies or the already-created ViewModel/state.

## Modifiers and layout

- Every reusable composable takes `modifier: Modifier = Modifier` as its first optional parameter
  and applies it once to the root. Do not apply incoming modifiers to an inner child or multiple
  times.
- Modifier order is semantic. `padding` before `background` gives background inside padding;
  `clip` before `background` clips the background. `clickable` before `padding` makes the padded
  area interactive, while `padding` before `clickable` leaves the padding outside the clickable
  area. Prefer `padding`/`size`/`fillMax*` for layout; avoid `offset` for static layout.
- Use `Column`/`Row`/`Box`, `ConstraintLayout`-style constraints only when truly needed, and
  `WindowSizeClass`/adaptive layouts for large screens/foldables. Avoid hardcoded screen sizes and
  fixed orientations.
- Text uses `MaterialTheme.typography`/`TextStyle` and `sp`; do not use fixed `dp` text sizes.
  Layouts must wrap/scroll at large font scales.
- Use `Scaffold` content padding and WindowInsets APIs for edge-to-edge layouts; do not draw under
  system bars intentionally without handling insets.
- Prefer Material components (`Button`, `TextField`, `Switch`) for built-in semantics, touch targets,
  and interaction states; custom click targets must meet 48dp minimum.

## Lazy lists and performance

- Use `LazyColumn`/`LazyRow`/`LazyVerticalGrid` for large collections with stable domain ids and
  `contentType` where row shapes differ. Never use index or random keys for mutable lists.
- Do not nest lazy scroll containers on the same axis or place an unbounded `LazyColumn` inside a
  vertically scrollable parent without a bounded height.
- Keep item composables cheap: precompute formatted strings/URLs in row models or the state model;
  don't format dates/numbers or decode images inside each row body.
- Defer frequent state reads to the phase that needs them where practical (`derivedStateOf`,
  lambdas for `graphicsLayer`/offset reads, `LazyListState`); measure with Layout Inspector before
  optimizing.

## Effects and events

- Use `LaunchedEffect(keys)` for work tied to composition/keys, `DisposableEffect` for
  registration/cleanup, `rememberCoroutineScope` for user-triggered work tied to this composition,
  and `SideEffect` only for non-suspending host synchronization.
- Do not call suspend functions or mutate state directly in composition. `LaunchedEffect` runs
  after composition; it cancels when keys change/leave composition. For ViewModel work use
  `viewModelScope`.
- One-shot navigation/snackbar events must survive recomposition and configuration changes; the
  event contract is owned by `references/lifecycle-and-navigation.md`. Do not rely on a
  `SharedFlow` collector that may not be subscribed.
- Hoist callbacks as lambdas; remember lambdas only when identity matters for stability/equality.

## Navigation, previews, and checks

- Use the repository's navigation library/version (Navigation Compose or an established alternative);
  verify type-safe routes/arguments against the plugin version. Pass ids/route values, not complex
  models, and obtain destination dependencies from the owner/DI.
- Validate route arguments and deep links before use; protect authenticated destinations.
- Add `@Preview` composables for loading, error/empty, content, and compact/regular/Dynamic Type
  variants using preview parameters and fake state; previews must not touch network/storage.
- Verify: layout at largest font scale, RTL, dark/dynamic color, TalkBack order, 48dp targets,
  process death restoration, and recomposition/scroll behavior.

```kotlin
// WRONG: state mutation inside composition, unstable key, hardcoded strings/colors
@Composable
fun ItemRow(item: Item) {
    val label = DateFormat.getDateInstance().format(item.date) // work in every row
    Text(label, modifier = Modifier.clickable { item.selected = true })
}

// RIGHT: hoisted state, stable row model, resource text, explicit callback
@Composable
fun ItemRow(
    model: ItemRowModel,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(text = model.title, style = MaterialTheme.typography.bodyLarge)
    }
}
```

Keep the clickable bounds covering the whole row (or use a Material row/component that already
provides the touch target).
