# MVI + Clean Architecture

MVI (Model-View-Intent) is a presentation-layer unidirectional data flow (UDF) pattern, not a
complete application architecture. Combine it with the Clean Architecture boundaries, state
ownership, persistence/sync, testing, and decision-record rules in
`mvvm-clean-architecture.md`; this file covers the MVI-specific model, the recommended
implementation, and its platform mapping.

Use this guide when a project already uses MVI/UDF, or when a feature has meaningful state
transitions, multiple async effects, cancellation/stale-result risks, or needs explicit
transition tests. For ordinary simple screens, a small observable state owner without a formal
action layer is usually cheaper. The target repository's conventions and tooling win where they
exist.

## Core model

The canonical MVI loop:

```text
View renders immutable State
  -> sends Intent / Action (user event, lifecycle event, effect result)
  -> Store / ViewModel coordinates
  -> pure reducer: (State, Action) -> new State + effect description
  -> effect runner invokes injected use case/service
  -> result returns as another Action
  -> new State rendered by the View
```

- **State**: one immutable, observable snapshot per state scope, containing the screen's data,
  loading/error/empty phases, form values, and navigation/presentation state that matters for
  restoration. Derive values instead of storing duplicates.
- **Intent / Action**: values describing causes ("query changed", "retry tapped", "response
  received", "dismissed"). "Intent" and "Action" are often synonyms; pick one naming convention
  per project and keep it consistent. Prefer meaningful causes over generic setters.
- **Reducer**: deterministic state transition logic; no network, disk, database, timers, or
  navigation side effects inside it. It may return a described effect.
- **Effect runner**: executes async work through injected use cases/dependencies, handles
  cancellation, and dispatches success/failure/cancellation back as actions. Stale results are
  rejected by request generation, query token, or cancellation.
- **Store / ViewModel**: the runtime coordinator that owns state, runs the reducer, launches
  effects, and exposes state and an entry point (`onAction`/`send`). On Android this is an
  AndroidX `ViewModel`; on iOS an `@MainActor` observable store or an observable object.
- **Single source of truth**: each fact has one authoritative owner within its scope. Do not
  force all app state into one global object; domain data belongs to repositories, while each
  feature owns only its presentation state.

Keep durable/renderable information and user-visible errors in state. Handle transient UI
behavior deliberately: either model it as acknowledged state (a message field cleared by a
`messageShown` action) or send it through a documented effect channel with explicit delivery and
lifecycle semantics. There is no universal exactly-once event channel: specify behavior per
primitive and configuration — a `Channel` buffers or suspends by capacity and fails/closes when
closed, `SharedFlow` may replay old values or omit emissions when no collector stores them, and
collector cancellation/absence changes what is observed. Do not use a global event bus or
`NotificationCenter` as a cross-screen state bus.

## Clean Architecture mapping

- **Presentation**: View + Store/ViewModel + `UiState` + `UiAction` (+ optional pure reducer).
  The View renders state and sends actions; it does not own business rules, storage, or network
  calls.
- **Domain**: entities/value types, repository contracts, and use cases for operations with
  rules, multiple repository calls, or reuse. Use cases are optional; do not wrap every
  repository call.
- **Data**: repository implementations, remote/local data sources, request/response or database
  models, and mappers into domain types. DTO/ORM types never leave Data.
- **Composition root**: builds repositories, use cases, and feature state owners once with
  explicit lifetimes. Feature code never constructs concrete data sources or API clients.

Dependencies point inward: Presentation → Domain ← Data. Domain imports no UI, networking,
persistence, or third-party framework.

## Recommended implementation: Android (Kotlin + Jetpack Compose)

Default to a minimal hand-rolled UDF over AndroidX `ViewModel` and immutable
`StateFlow<UiState>`; add an MVI library only when a concrete benefit justifies the dependency.

1. **Feature package layout** (single app module until module splitting earns its place):

```text
feature/search/
  SearchScreen.kt          stateless composable rendering UiState + callbacks
  SearchViewModel.kt       state owner: onAction(), state pipeline, effect launches
  SearchUiState.kt         immutable data class / sealed hierarchy
  SearchAction.kt          sealed interface / sealed class of intents
  SearchReducer.kt         optional pure transition helpers for unit testing
  SearchViewModelTest.kt
core/
  model/                   domain entities/value types
  domain/                  repository contracts + use cases
  data/                    repository implementations, data sources, mappers
  database/  network/  designsystem/  ui/   shared infrastructure modules
```

2. **ViewModel contract**: expose one `StateFlow<UiState>` (read-only via `asStateFlow()`),
   accept one `onAction(action)`. Keep state mutation private. For stream-backed state use
   `combine`/`map` plus `stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), initial)`;
   for replaceable requests (search/refresh) use `debounce`/`distinctUntilChanged`/
   `flatMapLatest` instead of launching a new long-lived collector per tap.
3. **Pure transitions**: keep state reduction in small functions or a `reduce(state, action)`
   helper so transition logic can be unit-tested without coroutines or Android classes.
4. **Effects and cancellation**: run work in `viewModelScope`; cancel or replace superseded work
   with `flatMapLatest` or a stored `Job`; rethrow `CancellationException` in broad catches; guard
   stale completions by request identity when cancellation is not enough.
5. **Process death and restoration**: keep only small reconstruction inputs (query, selected id,
   filters) in `SavedStateHandle`/`rememberSaveable`; keep business data in repository-backed
   durable storage. In-memory ViewModel state survives configuration changes, not process death.
6. **Transient effects**: prefer state + acknowledgement for messages/snackbars; use a
   `Channel`/`SharedFlow` only when loss on collector absence is acceptable and document the
   contract.
7. **Compose**: screens should be stateless functions taking `UiState` and callbacks, with
   previews rendered from sample states without a ViewModel or DI graph. Keep UI state deeply
   immutable (immutable collections/value types); do not force `@Immutable`/`@Stable` unless the
   promise is true.
8. **DI**: Hilt is the conventional default; Koin is acceptable when a project explicitly
   prefers it. Neither changes layer boundaries.

Illustrative contract (production code must add explicit error mapping and tests):

```kotlin
sealed interface ResultsState {
  data object Idle : ResultsState
  data object Loading : ResultsState
  data class Content(val items: List<SearchResult>) : ResultsState
  data class Failed(val message: String) : ResultsState
}

data class SearchUiState(
  val query: String = "",
  val results: ResultsState = ResultsState.Idle,
)

sealed interface SearchAction {
  data class QueryChanged(val value: String) : SearchAction
  data object Retry : SearchAction
}

@HiltViewModel
class SearchViewModel @Inject constructor(
  private val search: SearchUseCase,
  private val savedState: SavedStateHandle,
) : ViewModel() {
  private val query = savedState.getStateFlow("query", "")
  private val retryToken = MutableStateFlow(0)
  private val results = query
    .debounce(300)
    .distinctUntilChanged()
    .combine(retryToken) { value, _ -> value }
    .flatMapLatest { value ->
      if (value.isBlank()) flowOf(ResultsState.Idle)
      else search(value)
        .map<List<SearchResult>, ResultsState> { ResultsState.Content(it) }
        .onStart { emit(ResultsState.Loading) }
        .catch { error ->
          if (error is CancellationException) throw error
          emit(ResultsState.Failed(error.message.orEmpty()))
        }
    }
  val uiState: StateFlow<SearchUiState> =
    combine(query, results) { q, r -> SearchUiState(query = q, results = r) }
      .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), SearchUiState())

  fun onAction(action: SearchAction) {
    when (action) {
      is SearchAction.QueryChanged -> savedState["query"] = action.value
      SearchAction.Retry -> retryToken.update { it + 1 }
    }
  }
}
```

### Android library options

- **Hand-rolled `ViewModel` + `StateFlow`** — default. Small, explicit, easy to test, no runtime
  coupling; matches AndroidX UDF guidance.
- **Orbit MVI** — choose when a team wants standardized intent/reduce/container APIs and
  lifecycle-aware side-effect collection; adds dependency/API coupling. Check the current release
  and migration notes before adopting.
- **Mavericks** — mature framework for teams already invested in Airbnb's conventions; assess
  Compose integration and saved-state behavior against the exact version.
- **MVIKotlin / Decompose** — consider for multiplatform stores or lifecycle-aware component
  routing when those needs are first-class; more concepts and integration work.
- Treat any other MVI library as an unverified dependency: check maintenance, supported OS/
  Kotlin versions, cancellation semantics, test APIs, and saved-state behavior before adoption.

## iOS / Swift mapping

MVI + Clean Architecture is credible on iOS for complex feature state, but it is not the default
for every screen. Use:

- **MVVM with `@Observable` (iOS 17+/macOS 14+; use `ObservableObject` earlier)** for ordinary
  screens (see `mvvm-clean-architecture.md`).
- **Lightweight hand-rolled MVI/UDF** for features with nontrivial transitions, async effects,
  cancellation, or transition-test requirements: a `@MainActor @Observable` (iOS 17+/macOS 14+;
  `ObservableObject` earlier) feature store holds
  `State`, exposes `send(Action)`, applies pure reducer transitions, and launches/reconciles
  effects through injected use cases. Guard stale results with request identity; cancel owned
  tasks on teardown/account changes; keep destination/navigation state explicit in state.
- **The Composable Architecture** when app-wide composition, dependency control, exhaustive
  effect testing, and navigation tooling justify the framework (see `tca-ios.md`).

Do not mix two of these presentation patterns inside the same feature. Keep the same Domain/Data
boundaries in every case.

## Testing

- Unit-test pure reducer/state transitions without Android/iOS runtime classes.
- Test the state owner with fake use cases/repositories and controlled schedulers/dispatchers:
  loading, content, empty, failure, retry, cancellation, request replacement, and stale-result
  suppression.
- On Kotlin use `kotlinx-coroutines-test` (`runTest`, one shared `TestCoroutineScheduler`,
  injected test dispatchers, `advanceUntilIdle`/`runCurrent`/virtual time) and the project's
  existing Flow assertion helper (use Turbine only if the project already includes it; consume the
  initial `StateFlow` value, do not use sleeps). On Swift use async expectations/Swift Testing with
  injected test doubles and a controllable clock.
- Test saved-state restoration by rebuilding the state owner from saved keys and verifying
  reconstruction/reload; test repository mapping and migrations at the Data boundary.
- Add UI tests only for critical rendering and action wiring; do not duplicate ViewModel/domain
  logic there.

## Pitfalls to avoid

- Calling an MVI library an architecture; it does not define domain/data boundaries.
- Reducer or UI performing IO, navigation, or business rules directly.
- Duplicating repository data into view state, or keeping several mutually contradictory
  loading/data/error flags instead of one coherent state type.
- Launching a new long-lived collector for every query/tap instead of a single cancel-aware
  pipeline.
- Swallowing `CancellationException`; assuming cancellation alone prevents stale results.
- Using a non-replaying `SharedFlow`/rendezvous `Channel` for durable user-visible outcomes
  without defined delivery and acknowledgement semantics.
- Storing app data in `SavedStateHandle`/ViewModel memory instead of durable repository storage.
- Action explosions, generic set-state actions, or one global app state object across features.
- Mutable collections/nested objects in UI state, or false `@Immutable`/`@Stable` annotations.
- Sharing feature presentation state across screens instead of sharing domain data through
  repositories/use cases.

## When not to use MVI

Simple read/display screens, trivial forms, or a team without the discipline to keep reducers
pure; the ceremony outweighs the transition guarantees. Do not migrate an existing architecture
as a side task inside a feature change; record the decision first.
