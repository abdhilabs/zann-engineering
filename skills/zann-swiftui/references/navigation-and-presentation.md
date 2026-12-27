# Navigation and presentation

## Navigation state

- `NavigationStack` (iOS 16+/macOS 13+) with an explicit path model owned by the app/feature router. Use
  `NavigationPath` or a typed collection of route values; keep route types equatable/serializable
  when restoration is required.
- `NavigationSplitView` (iOS 16+/macOS 13+) for column layouts; keep selection and detail identity stable,
  and handle collapsed/expanded transitions without resetting selection unexpectedly.
- Map route values to destination views in the app composition layer; features append routes and
  do not need to know concrete destination construction. This keeps deep links, restoration, and
  feature modules decoupled.
- `NavigationLink(value:)` and `navigationDestination(for:)` are preferred when routes are values;
  avoid ad-hoc boolean-driven `navigationDestination(isPresented:)` stacks that duplicate state.
- Route values in `NavigationStack(path:)`/`NavigationPath` must be `Hashable` (not merely
  `Equatable`); keep routes small value types that also encode validation.

## Deep links and restoration

- Parse and validate every input (ids, tokens, paths) before mutating navigation state; treat
  external links as untrusted input.
- Check authentication/authorization before revealing a protected destination; queue the route or
  show login, then continue only after success.
- Handle the link arriving during cold launch, foreground restore, or an existing navigation flow:
  define whether it replaces, appends, or resets the path, and test each case.
- Persist only what is needed to restore; avoid persisting sensitive URL query values.

## Sheets, alerts, and dialogs

- Use `.sheet(item:)` (requires `Destination: Identifiable`) or one presentation enum per presenting
  view instead of multiple independent `isPresented` booleans — chained sheets can silently drop
  presentations.
- State the owner of the presented sheet; dismiss through the owner or `@Environment(\.dismiss)`
  with an explicit outcome/callback when data must return to the presenter.
- Validate before dismissing; avoid dismissing before async work completes unless the flow is
  cancelable and reverts cleanly.
- Alerts/confirmation dialogs belong to the action that owns the decision; avoid disjoint boolean
  flags that can show two dialogs at once. Keep destructive confirmation labels specific.

## Toolbars and titles

See `references/focus-previews-text-toolbars.md` for toolbar placement, titles, focus, previews,
and text editing rules; keep navigation state ownership here.

## Interrupted paths

Test being dismissed mid-sheet, backgrounding during navigation, authentication expiry, and
restoring a path to a destination that no longer exists: fall back to a safe parent and show a
non-destructive message instead of crashing.

## WRONG/RIGHT navigation patterns

Examples use illustrative app-owned types/helpers (`Destination`, `Route`, `router`, `authorize`).

```swift
// WRONG: several independent booleans can fight over sheet presentation
@State private var showEdit = false
@State private var showSettings = false
@State private var showShare = false

// RIGHT: one presentation enum owned by feature state
@State private var presented: Destination?
.sheet(item: $presented) { destination in
  destinationView(for: destination)
}
```

```swift
// WRONG: destination view constructed inside feature with unvalidated link values
NavigationLink(destination: AccountView(id: deepLink.id)) { ... }

// RIGHT: route value + app-level mapping; validate before appending
enum Route: Hashable { case account(String) }
NavigationStack(path: $router.path) { ... }
.navigationDestination(for: Route.self) { router.destination(for: $0) }
func open(_ route: Route) async {
  guard await authorize(route) else { return }
  router.path.append(route)
}
```

```swift
// WRONG: dismissing before save finishes and ignoring failure
.task { router.path.removeLast(); try? await save() }

// RIGHT: complete, handle error, then dismiss/route explicitly
func saveAndClose() async {
  do { try await save(); router.path.removeLast() }
  catch { model.errorMessage = String(localized: "Could not save") }
}
```
