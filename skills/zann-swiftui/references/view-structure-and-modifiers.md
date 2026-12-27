# View structure and modifiers

## Identity and branches

- SwiftUI derives identity from a view's type and its position in the view hierarchy. `if/else`
  branches of different types replace identity, resetting local state and transitions; use a
  single view type with changing data when state must persist.
- Explicit `.id(value)` forces new identity when `value` changes; treat it as a state-reset
  boundary, not a general fix for updates.
- `ForEach` identity must be stable domain ids; never use indices or random values. Identity churn
  causes lost row state, broken animations, and wasted work.
- `Group` avoids an extra layout container; `@ViewBuilder` is a result builder for composing child
  views, not a container. Use them to structure conditionals and heterogeneous children without
  wrapping in extra stacks.

## Extracting subviews

Extract a subview when it owns a coherent slice of UI, needs its own preview/tests, or should limit
Observation invalidation (a parent view reading all state invalidates the whole subtree). Do not
split solely for line count, and do not pass a dozen bindings down just to avoid a small model.

Prefer concrete view types and generics (`@ViewBuilder` slots) over `AnyView`; type erasure loses
identity and adds diff overhead in hot paths. Use `some View` return types normally; erase only at
API/module boundaries where heterogeneous types must be stored.

## Modifier semantics

- Modifier order matters: each modifier wraps the result of the previous one; changing order changes
  the result. For example, padding then background paints the padded area, while background then
  padding paints only the original content area; frames around padding change sizing, while
  `overlay`/`background` do not affect parent layout size.
- Prefer small custom `ViewModifier` types or `View` extensions for repeated style; avoid long
  chains that obscure which modifiers change layout.
- Conditional modifiers: branch the smallest modifier or use a dedicated wrapper; avoid branching
  entire view types when identity should stay stable.
- Avoid no-effect values (zero frames, transparent overlays) used as placeholders; hide/remove views
  explicitly so accessibility and hit testing match the UI.
- Keep modifier closures cheap: they may run frequently. Do not perform I/O, measurement, or
  network work in modifiers.
- Button/row hit areas: put `contentShape`/padding on the tappable container so the entire visual
  target responds, not only text/icon glyphs.

## WRONG/RIGHT patterns

Examples use illustrative app-owned types/helpers (`Item`, `select`, `EditForm`, `DetailView`).

```swift
// WRONG: switching concrete types resets local state on mode change
if isEditing {
  EditForm()
} else {
  DetailView()
}

// RIGHT: one identity when state should survive; gate content inside
DetailContainer(isEditing: isEditing)
```

```swift
// WRONG: index identity reorders the wrong rows and loses row state
ForEach(Array(items.enumerated()), id: \.offset) { index, item in
  Row(item: item)
}

// RIGHT: domain identity survives updates/sorting
ForEach(items, id: \.id) { item in
  Row(item: item)
}
```

```swift
// WRONG: regenerated id resets the whole view on every render
List { Content().id(UUID()) }

// RIGHT: stable identity; change id only on an intentional reset boundary
List { Content().id(account.id) }
```

```swift
// WRONG: type erasure in a hot path loses identity and diff efficiency
@ViewBuilder var row: some View { AnyView(ItemView(item: item)) }

// RIGHT: concrete type / @ViewBuilder generic slot
func row(_ item: Item) -> some View { ItemView(item: item) }
```

```swift
// WRONG: gesture on a row only hits the text bounds
HStack { Text(item.title); Spacer() }
  .onTapGesture { select(item) }

// RIGHT: hit area covers the row container (contentShape matters for gestures/rows)
HStack { Text(item.title); Spacer() }
  .padding(.vertical, 8)
  .contentShape(Rectangle())
  .onTapGesture { select(item) }
```
