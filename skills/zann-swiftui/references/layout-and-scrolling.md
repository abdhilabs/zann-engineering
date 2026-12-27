# Layout and scrolling

## Adaptive layout

- Build from flexible stacks, alignment guides, and frames with min/ideal/max widths; let the
  system propose sizes instead of measuring screens. Use `ViewThatFits` (iOS 16+/macOS 13+) to
  choose the first layout variant that fits, and `Layout` (iOS 16+/macOS 13+) for custom
  arrangement algorithms.
- `GeometryReader` proposes all available space and adopts top-leading origin; prefer it only in a
  leaf view that truly needs parent dimensions, or use container-relative APIs
  (`containerRelativeFrame`, iOS 17+/macOS 14+) with fallbacks.
- Respect safe areas and keyboard layout guides; use `safeAreaInset` for persistent bars. Avoid
  hardcoded device dimensions or orientation checks for layout decisions.
- Use `Grid`/`GridRow` (iOS 16+/macOS 13+) for aligned two-dimensional layouts, and `LazyVGrid`/`LazyHGrid`
  for large scrolling grids with stable ids.
- Test compact/regular width classes, landscape, iPad split view, and large Dynamic Type; content
  should scroll rather than clip when height is constrained.

## Scroll views

- Use `ScrollView` with `LazyVStack`/`LazyHStack` for custom layouts; use `List` when rows/sections/
  swipe actions/editing are standard. Avoid nested scroll views on the same axis.
- Keep scroll content identity stable; changing ids resets scroll position and row state.
- Reading scroll position: `scrollPosition(id:)`/`scrollTargetLayout` (iOS 17+/macOS 14+) is
  preferred for programmatic scroll-to-id; `ScrollViewReader` (iOS 14+/macOS 11+) covers older
  targets. Gate by OS.
- Paging/snapping: `scrollTargetBehavior` (iOS 17+) with `containerRelativeFrame`; provide a
  fallback for older targets. Be careful with horizontal paging inside vertically scrolling lists.
- Large content: lazy containers help view instantiation but not necessarily data/memory cost; pair
  with pagination, downsized images, and bounded caches.
- Dismissing keyboard: use `scrollDismissesKeyboard` (iOS 16+) or explicit focus resignation; test
  with software keyboard, hardware keyboard, and external input.
