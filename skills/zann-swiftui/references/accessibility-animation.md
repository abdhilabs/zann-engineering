# Accessibility and animation

## Accessibility

- Dynamic Type: use semantic text styles, avoid fixed heights for text containers, and verify
  layouts at the largest accessibility sizes. Text must remain readable and actions reachable.
- VoiceOver: label icon-only controls and images meaningfully; mark decorative images hidden from
  accessibility. Use accessibility element grouping/order only when the default reading order is
  confusing, and keep interactive children accessible.
- Traits and state: use native controls or set traits/values so VoiceOver announces selection,
  toggled state, and disabled state. Don't encode state only with color.
- Contrast and hit targets: verify text/icon contrast in light/dark/high-contrast appearances;
  interactive targets should be at least 44pt on iOS (larger on some platforms).
- Focus: ensure keyboard/full-keyboard-access and Switch Control can reach controls; provide
  focus state where custom focus management is required.
- Test with Accessibility Inspector/VoiceOver on representative screens, not just screenshots.

## Animation

- Animate the smallest affected subtree; use implicit animations for simple state-bound changes
  and explicit `withAnimation` when multiple changes must move together.
- Transitions need stable identity and a clear insertion/removal cause. Avoid animating large trees
  or layout during scrolling; prefer opacity/transform/offset on small views.
- `matchedGeometryEffect` requires stable ids and a shared namespace; zoom/navigation transitions
  (iOS 18+) and phase/keyframe APIs (iOS 17+) need availability gates and fallbacks.
- Respect `accessibilityReduceMotion`: disable or shorten decorative motion, provide immediate
  state changes, and avoid relying on motion alone to convey progress or outcome.

## Motion and interruption edges

Animations and transitions should still complete correctly when a sheet is dismissed
programmatically, the scene backgrounds, or reduce-motion changes mid-session. Keep state
consistent regardless of whether the animation runs.
