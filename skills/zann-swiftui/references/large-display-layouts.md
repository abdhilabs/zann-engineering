# Large displays and foldables

## Adaptive shells

- Prefer size-class/horizontal-size-driven layouts over device-name checks. Use
  `NavigationSplitView` or two-column layouts when regular width has enough room; collapse gracefully
  to a stack/push navigation in compact width.
- Keep navigation state stable across window/size changes; avoid rebuilding the whole path when
  the split view collapses/expands. Test resizing windows, iPad multitasking, and split-view states.
- Use flexible grid/stack layouts (`LazyVGrid`, view widths/flexible frames) that reflow across
  wide screens; avoid stretching content to unreadable line lengths — constrain readable widths.
- Large screens can show more content; consider sidebars/inspectors, multi-column lists, and
  responsive toolbars without duplicating feature state. Keep one owner per feature.

## Foldables and hinge-aware layouts

- If the project targets foldable or dual-screen APIs, gate them by availability and capability
  checks; do not assume every large screen has a hinge/fold region.
- Keep content clear of hinge/occlusion regions where APIs expose them; prefer layouts that work
  even without fold awareness, then enhance progressively.
- Test posture/size transitions: panes should resize without losing state or duplicating scroll
  positions; validate gestures and toolbar placement on both compact and wide postures.
- For large-display interactions (drag/drop, multiple windows, keyboard), verify focus and
  accessibility order; pointer/keyboard support should not lag behind touch.

## Verification

Check compact, regular, landscape, split view, and large Dynamic Type; where device-specific APIs
are unavailable, state that foldable/large-device behavior was not exercised on hardware.
