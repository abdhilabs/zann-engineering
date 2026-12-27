# Focus, previews, text, and toolbars

## Focus and keyboard

- Use `@FocusState` (iOS 15+) for controlling field focus; keep focus state view-local and clear it
  on dismissal where appropriate. `FocusState` enums model field identity; avoid index-based focus.
- With form/navigation chains, keep default focus predictable and avoid stealing focus during
  layout updates; use `defaultFocus`/focus sections (iOS 17+) only when the flow needs it.
- Support hardware keyboards and Full Keyboard Access: verify tab order, focus rings, and activation
  with Return/Space for custom controls.
- On focus loss/submit, validate and move focus or dismiss keyboard explicitly; don't rely on
  implicit dismissal when validation errors occur.

## Previews

- Prefer the `#Preview` macro with an Xcode 15+ toolchain; bare `#Preview` is deployment-target
  independent. Preview traits (for example fixed size/layout or orientation) and
  `#Preview(traits:)` require iOS 17+/macOS 14+; apply light/dark, size class, and Dynamic Type
  with body modifiers such as `.preferredColorScheme`, `.environment(\.dynamicTypeSize, ...)`, and
  fixed frames. Use `PreviewProvider` on older toolchains.
- Previews should render every important state (loading, error/retry, empty, content) from injected
  fakes/sample models — no real network, storage, or secrets in previews.
- Keep previews small by previewing subviews/components; use fixed sample data with stable ids.
- If a preview cannot run (platform/OS availability), still ensure code compiles for the project's
  supported destinations and note that preview verification was not performed.

## Text and styled editing

- `Text` uses `LocalizedStringKey` for literals; use semantic text styles and allow Dynamic Type.
  For rich text, use `AttributedString` (iOS 15+) rather than HTML/NSAttributedString coupling.
- Editable text: `TextField` for single-line, `TextEditor` for multiline; manage validation and
  submission state explicitly. Newer rich-text editing APIs require availability gates; verify
  behavior and accessibility for any custom editor.
- Selection/copy: use `textSelection(.enabled)` where read-only text should be selectable; avoid
  wrapping every label in selectable text.
- Avoid building sentences by concatenating translated strings; use format strings and
  `AttributedString(markdown:)` only for trusted, localized content (markdown APIs availability
  varies; gate them).

## Toolbars and titles

- Give every screen a meaningful title even when hidden; use `.toolbar(removing: .title)` on
  iOS 18+ with an earlier-target fallback (e.g., navigation bar title display mode via UIKit
  bridge only if truly necessary — prefer keeping the title visible).
- Group related actions with `ToolbarItemGroup`; avoid stuffing destructive or low-frequency actions
  into crowded primary toolbars. Use menus/overflow where platform placement expects them.
- Disable or explain unavailable actions rather than silently removing them; keep toolbar state
  derived from the feature model. Test toolbar placement on compact widths and iPad split view.

## WRONG/RIGHT focus/preview/text patterns

Examples use illustrative app-owned views/models (`ProfileView`, `Field`, `model`, `sampleLoaded`).

```swift
// WRONG: implicit keyboard dismissal loses the error context
TextField("Email", text: $email)
// RIGHT: submit label + explicit focus handling
@FocusState private var focusedField: Field?
TextField("Email", text: $email)
  .focused($focusedField, equals: .email)
  .submitLabel(.next)
  .onSubmit { focusedField = .password }
```

```swift
// WRONG: preview hits real network/storage
#Preview { ProfileView() }

// RIGHT: inject fake model/sample state; preview all states
#Preview("Loaded") { ProfileView(model: .sampleLoaded) }
#Preview("Error") { ProfileView(model: .sampleError) }
```

```swift
// WRONG: concatenating localized fragments bypasses string catalogs
Text("Welcome, " + name + "!")

// RIGHT: Text literal with interpolation is localized via LocalizedStringKey
Text("Welcome, \(name)!")
```

```swift
// WRONG: toolbar action impossible to discover/disabled state unexplained
.toolbar { ToolbarItem { Button("Save") { save() } } }
// RIGHT: explicit disabled state + grouping + title
.toolbar {
  ToolbarItemGroup(placement: .primaryAction) {
    Button("Save") { save() }.disabled(!model.canSave)
  }
}
.navigationTitle("Edit Profile")
```
