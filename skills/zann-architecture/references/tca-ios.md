# The Composable Architecture (TCA) — iOS

Working standard for Apple-platform projects already built with
[The Composable Architecture](https://github.com/pointfreeco/swift-composable-architecture)
(TCA), a Swift library for building features from state, actions, reducers, effects, and stores.
Reviewed against TCA `1.27.1` (2026-12-21); check the library's migration guides before upgrading
major versions.

Use this guide when a target repository already uses TCA on iOS/iPadOS/macOS/tvOS/watchOS/
visionOS. Do not introduce TCA into a project that does not use it, and do not mix TCA and a
hand-rolled MVVM layer inside the same feature. The target repository's conventions and tooling
win where they exist. Cross-pattern invariants, persistence/sync rules, testing strategy, and
decision records live in the MVVM + Clean Architecture guide; this file owns the TCA-specific
implementation.

## Core model

TCA models a feature with four values:

- **State** — a value type describing everything the feature needs to render and run its logic
  (`@ObservableState struct State: Equatable`).
- **Action** — an enum of every event that can happen: user actions, lifecycle events, effect
  responses, and child/delegate events.
- **Reducer** — the function that evolves state for an action and returns any `Effect` to run
  (`@Reducer struct Feature { var body: some ReducerOf<Self> { Reduce { state, action in ... } } }`).
- **Store** — the runtime that drives the reducer and effects; views hold `StoreOf<Feature>` and
  send actions. The app creates the root store with `Store(initialState: AppFeature.State()) { AppFeature() }`.

Keep `State` a value type and keep reducers pure: mutate state only inside `Reduce`, return
effects for outside work, and send effect results back as actions. SwiftUI views read state from
the store and send actions; they do not own business rules. UIKit controllers observe the store
and send actions the same way.

TCA's API evolves quickly. Current code uses `@Reducer`, `@ObservableState`, `StoreOf<Feature>`,
and reducer `body: some ReducerOf<Self>`; older tutorials using `ViewStore`, `WithViewStore`, or
older `ReducerProtocol` spellings are outdated. Check `MigrationGuides` in the library docs when
moving versions; TCA 1.27 already soft-deprecates patterns that will change in 2.0.

## Boundaries and Clean Architecture fit

TCA replaces the MVVM presentation layer, not the domain/data layers:

- **Presentation (`Feature`)**: one folder/module per feature with `State`, `Action`, `Reducer`
  (`Feature.swift`) and `FeatureView.swift`. The feature is the presentation-layer state owner.
- **Domain**: entities/value types, use cases, and repository contracts stay in Domain as in the
  MVVM + Clean Architecture guide. A reducer calls use cases/services through dependencies
  rather than constructing repositories or API clients.
- **Data**: remote/local sources, repositories, mappers, and persistence live in Data and are
  exposed to features through TCA dependency clients.
- **Composition**: the app entry owns the root `Store`; parent reducers compose child features
  with `Scope`/`ifLet`/`forEach` rather than views navigating into another feature's internals.
- Do not put networking, file I/O, database access, or business rules inside a view. If a reducer
  needs the outside world, return an `Effect` that calls a `@Dependency`.

## Dependencies

Model each external boundary as a `Sendable` client struct with closure endpoints:

```swift
struct FactClient {
  var fetch: @Sendable (Int) async throws -> String
}

extension FactClient: DependencyKey {
  static let liveValue = Self(fetch: { number in
    // URLSession or app service call
  })
}

extension DependencyValues {
  var factClient: FactClient {
    get { self[FactClient.self] }
    set { self[FactClient.self] = newValue }
  }
}
```

- Use `@Dependency(\.factClient)` inside reducers/effects; override with
  `withDependencies` in tests or `reducer.dependency(\.factClient, .mock)` for a scoped feature
  (onboarding, previews).
- Keep `liveValue` behind the client; `testValue`/`previewValue` or per-test overrides supply
  deterministic data. Never call `URLSession.shared`, `Date()`, `UUID()`, or a remote client
  directly from a reducer if the value affects behavior you want to test.
- Clients are `Sendable`; closure endpoints must be `@Sendable`. In effects, capture immutable
  state snapshots (`[count = state.count]`) instead of capturing `inout` state.
- Use `.run { send in ... }` for async work and TCA cancellation (`.cancellable(id:)`,
  `.cancel(id:)`) for search/debounce/in-flight requests; avoid manually managing tasks outside
  the effect system.

## Navigation

Navigation is state-driven; do not perform navigation from a view action closure directly.

- **Tree-based**: optional child state marked `@Presents` with `PresentationAction` and
  `ifLet(_:action:destination:)` for sheets, cover, alerts, or drill-down children modeled as
  optional state.
- **Stack-based**: `StackState`/`StackAction` and `forEach` for `NavigationStack`-style drill-down
  stacks modeled as collections.
- Most apps combine both. Tree-based keeps parent/child decoupled and previewable; stack-based
  keeps the stack flat for many similar screens. Choose deliberately and keep navigation state in
  the reducer that owns the feature.
- Dismissal goes through TCA's dismiss dependency/effect (`.dismiss`), so tests can assert
  dismissal like any other effect.

## State sharing and persistence

TCA prefers value-type state. Use the Sharing library's `@Shared` for state that several
features must see or persist (in-memory, `UserDefaults`, file storage, or custom persistence via
`@Shared`). Follow these rules:

- Keep two kinds of truth separate: app state (validation, navigation, enabled controls) versus
  external truth (server/disk state loaded into the app). Do not force all state into one global
  `AppState` struct.
- Keep truly local presentation state (pressed, focused, expanded) in the view; do not globalize
  everything.
- Mutate shared state through `withLock` inside reducers when concurrent mutation is possible.
- In `TestStore`, shared-state mutations are asserted on the action that performed the mutation
  (not the later receive step); follow the library's shared-state testing rules.
- Keep persistence behind clients/shared wrappers matching the persistence/network/sync rules in
  the MVVM + Clean Architecture guide (durable write, queue ownership, conflicts, migration).

## Testing

`TestStore` is TCA's main testing tool:

```swift
@MainActor
@Test
func `tapping increment updates the count`() async {
  let store = TestStore(initialState: Feature.State()) {
    Feature()
  } withDependencies: {
    $0.factClient.fetch = { "\($0) is a good number" }
  }

  await store.send(.incrementButtonTapped) {
    $0.count = 1
  }
  await store.send(.factButtonTapped)
  await store.receive(.factResponse("1 is a good number")) {
    $0.numberFact = "1 is a good number"
  }
}
```

- Tests are `async` and `@MainActor`; assertions are exhaustive by default — every state change
  and every effect-fed action must be asserted. Use non-exhaustive mode only with an explicit
  reason and targeted tests.
- Create the `TestStore` inside each test, not as a shared property held by the suite, or call
  `await store.finish()` to keep deinit assertions.
- Override only the dependencies a test needs with `withDependencies`; use test clocks/schedulers
  instead of `Task.sleep` or wall-clock waits.
- Test reducers directly; test composition (parent + children) with `TestStore` rather than UI
  tests for business rules.

## Modularization

- Put each feature's reducer, state, actions, and view in its own module/folder; export only what
  the parent needs to compose it (reducer, state, actions).
- Keep Domain/Data shared modules free of TCA imports where practical; features import
  `ComposableArchitecture` and shared layers.
- Compose child reducers with `Scope`/`ifLet`/`forEach`; child actions flow up via delegate actions
  instead of the child mutating parent state.
- Start with one app target and split feature modules using the criteria in the MVVM + Clean
  Architecture guide (build time, ownership, reuse, compiler-enforced contracts).

## When not to use TCA

- Simple reader apps or features that mostly fetch and display data; plain SwiftUI/MVVM is
  usually cheaper.
- Teams new to SwiftUI/Swift; learn SwiftUI state first.
- A project that already has a working architecture with no need for TCA's testing/composition
  guarantees. Do not migrate architecture as a side task inside a feature change; record a
  decision first.

## Pitfalls to avoid

- Performing I/O, database writes, or network calls directly inside `Reduce` instead of effects.
- Mutating `@Shared` state outside reducers or capturing `inout` state in effects.
- One massive `AppState`/`AppAction`; compose small feature reducers instead.
- Copying outdated TCA tutorials (`ViewStore`, old navigation APIs) without checking current
  migration guides.
- Using only view-level state for logic that effects/tests must observe, or hiding failures in
  silent `.none` branches instead of explicit failure state/actions.
- Treating `@Shared` as a replacement for clear domain/data boundaries; external truth still
  needs durable-write, conflict, and migration rules.
- Mixing TCA with a second state-management layer in the same feature.

## Style

Follow the target repository's SwiftLint/SwiftFormat configuration. Where the repository has no
formatter policy, the `zann-ios` skill rules apply.
