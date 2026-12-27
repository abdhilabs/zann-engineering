# macOS windowing and scenes

## Scenes and commands

- Use `WindowGroup` for document/multi-window content, `Window` for single-instance utility
  windows, `Settings` for preferences, and `MenuBarExtra` for menu-bar utilities (macOS 13+;
  verify per deployment target).
- Define menu `Commands`/`CommandGroup` for app actions and keyboard shortcuts; keep shortcut
  bindings discoverable and avoid conflicting menu/toolbar actions.
- Multiple windows must not share mutable global state implicitly: give each window/document its
  own model owner, or an explicit app-level coordinator for shared stores.
- Handle scene phase/backgrounding and window restoration; persist only what is needed and validate
  restored values before using them.

## Views and styling

- Use `NavigationSplitView` for sidebar/content/detail layouts; keep selection/detail identity
  stable and handle collapsed sidebar behavior. Tables (`Table`) are preferred for columnar data
  with sortable rows; use `List` for simpler collections.
- Window/toolbar styling APIs vary by macOS release; gate newer modifiers (toolbar backgrounds,
  window toolbar styles, unified title/toolbar controls) with availability checks and test older
  deployment targets.
- Keep controls idiomatic to macOS (menus, keyboard focus, pointer hover) while sharing domain
  models with iOS; do not reuse iOS-only navigation assumptions in macOS scenes.

## AppKit interop

- Wrap AppKit views with `NSViewRepresentable` and keep the coordinator as the delegate owner.
  Inject dependencies; don't reach into singletons from `updateNSView`.
- Clean up observers/timers/menu handlers on teardown. Avoid leaking AppKit objects into domain or
  shared feature models; convert at the boundary.
- Test window resizing, multiple windows, and appearance changes (light/dark/high contrast). Keep
  startup work off the main thread and avoid eager scene initialization.
