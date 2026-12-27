# Composition and layout

## Identity and view structure

See `references/view-structure-and-modifiers.md` for identity, branching, subview extraction, and
modifier-order rules.

## Layout rules

See `references/layout-and-scrolling.md` for adaptive layout rules (GeometryReader, `ViewThatFits`,
`Layout`, safe areas, size classes, and container-relative sizing).

## Text and controls

- Use semantic text styles (`Font.body`, `.title`, `.headline`) and let them scale. Only use fixed
  sizes for non-scaling branding where the design explicitly requires it.
- Prefer native controls (`Button`, `Toggle`, `TextField`, `Picker`) for correct accessibility,
  keyboard, and focus behavior; add custom hit areas at least 44pt on iOS.
- When building custom rows/cells, keep content shape and hit-testing set on the whole interactive
  area, not just the label.

## Environment and preferences

Use environment for inherited configuration and services; use preferences only for measurement
flowing up to a parent layout. Neither is a substitute for a feature state owner. Keep view bodies
pure — no I/O, formatting caches built per frame, or network calls inside `body`.

## WRONG/RIGHT text patterns

Examples use illustrative app-owned strings/views (`title`).

```swift
// WRONG: fixed width clips translated/Dynamic Type labels
Text(title).frame(width: 180)

// RIGHT: flexible layout with semantic style and line wrapping
Text(title)
  .font(.body)
  .frame(maxWidth: .infinity, alignment: .leading)
  .fixedSize(horizontal: false, vertical: true)
```
