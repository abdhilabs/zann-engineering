# State and environment

## Ownership table

This table describes SwiftUI state mechanics subordinate to the ownership decision made under
`zann-architecture`; architecture owns who should own state.

| State kind | Owner | Storage |
| --- | --- | --- |
| Ephemeral view UI (expanded row, focused field) | The view | `@State private var` |
| Parent-owned value edited by child | Parent view | Value + `@Binding` or callback |
| Feature/domain state and loading status | Feature model | `@Observable` (iOS 17+/macOS 14+) or `ObservableObject` |
| App-wide services/config | Composition root | Injected through initializer or environment |
| Persisted data | Data layer | Repository/store exposed through use case/contract |

Keep one source of truth per fact. Derived values are computed from source state; avoid copying
them into another `@State` that can drift. If a value is expensive, cache it in the model with a
clear invalidation rule, not in the view body.

## Observation

- `@State private var model: FeatureModel` is appropriate when the view owns the model's lifetime.
  Construct it in the view's `init` only from dependencies injected into that view (for example
  `init(service: ProfileService)` with `_model = State(initialValue: FeatureModel(service: service))`),
  or use a dependency-free model. Never reach for singletons/service locators or construct services
  in the body/default property initializer. Shared/feature-lifetime models arrive through
  initializer/environment injection.
- `@Observable` models are class references; passing them to child views is fine, but only pass
  what the child reads so unrelated updates do not invalidate the subtree. Use `@Bindable` where a
  child needs a binding.
- `@Observable` tracks reads per view; avoid reading an entire store object in a row if the row only
  needs one field. On iOS 16 and earlier, `ObservableObject` with `@Published` and
  `@StateObject`/`@ObservedObject` applies instead.
- Environment injection for Observation (iOS 17+/macOS 14+): provide with `.environment(model)` and
  read with `@Environment(Model.self) private var model` in descendants; prefer initializer
  injection where tests/previews need explicit dependencies.
- Avoid `@State` initialized from another property with the expectation that it updates later;
  use `init` defaults plus explicit synchronization or compute from the source instead.

## Environment

- Use built-in environment values (`dismiss`, `colorScheme`, `dynamicTypeSize`,
  `accessibilityReduceMotion`) instead of duplicating platform state.
- Custom values: define distinct keys/types with stable defaults. `@Entry` is a compile-time
  macro requiring an Xcode 16+ toolchain; it back-deploys, so verify per compiler/deployment target
  or use an `EnvironmentKey` extension when toolchain support is unavailable.
- Environment is for values and services, not as an untyped global mutable store. Do not put
  feature state there unless the app intentionally shares it across screens; keep ownership in the
  feature/app router instead.

## Async work and lifetimes

Use `.task`/`.task(id:)` to tie loading to view identity. If storing a task manually, cancel it on
teardown; never create an unowned `Task {}` in `body` or a property initializer. Task lifetime,
cancellation, and stale-result rules are owned by `zann-swift-concurrency`; apply its
cancellation/generation checks before assigning async results.

## Persistence and observation

- SwiftData `@Model`/`@Query` require iOS 17+/macOS 14+; gate availability and keep model context
  work on its owning actor. Views read via `@Query`/model injection; background writes go through a
  ModelActor/actor service and return Sendable domain snapshots. Follow `zann-swift-concurrency`
  for isolation rules.
- `onChange(of:)`: prefer the zero-argument closure when neither value is needed; the zero- and
  two-parameter forms are iOS 17+/macOS 14+ (gate by deployment). On older targets use the
  single-parameter form with the deprecation acknowledged.

## Previews

See `references/focus-previews-text-toolbars.md` for preview macro/traits, state coverage, and
injected sample models.

## WRONG/RIGHT patterns

Snippets use illustrative app-owned types (`ProfileModel`, `APIClient`, `search`).

```swift
// WRONG: copies a derived value; stays stale when items change
struct ListView: View {
  let items: [Item]
  @State private var count: Int
  init(items: [Item]) {
    self.items = items
    _count = State(initialValue: items.count)
  }
  var body: some View { Text("\(count) items") }
}

// RIGHT: derive from source state; use the model for feature state
struct ListView: View {
  let items: [Item]
  var body: some View { Text("\(items.count) items") }
}
```

```swift
// WRONG: view reaches for a singleton service; model cannot be replaced in previews/tests
struct ProfileView: View {
  @State private var model = ProfileModel(service: APIClient.shared)
  var body: some View { ProfileContent(model: model) }
}

// RIGHT: construct a view-owned model from an injected dependency (or receive shared model)
struct ProfileView: View {
  @State private var model: ProfileModel
  init(service: ProfileService) {
    _model = State(initialValue: ProfileModel(service: service))
  }
  var body: some View { ProfileContent(model: model) }
}
```

```swift
// WRONG: an older search can overwrite a newer query after await
.task(id: query) {
  let results = try? await search(query)
  self.results = results ?? []
}

// RIGHT: .task(id:) cancels the old task; verify cancellation and ignore errors explicitly
.task(id: query) {
  do {
    let fetched = try await search(query)
    try Task.checkCancellation()
    results = fetched
  } catch is CancellationError {
    return
  } catch {
    errorMessage = String(localized: "Search failed")
  }
}
```

Ownership checklist when adding state: who creates it, who mutates it, who cancels its async work,
and what stale result must be rejected?
