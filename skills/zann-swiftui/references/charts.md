# Swift Charts

## Chart construction

- Swift Charts requires iOS 16+/macOS 13+ (verify watchOS/tvOS availability); gate with
  `#available` and provide a table/list fallback on older targets.
- Separate chart data (series, points, domains) from the view. Use stable ids and precomputed
  aggregates; keep chart bodies light.
- `Chart` supports marks such as `BarMark`, `LineMark`, `AreaMark`, `PointMark`, `RuleMark`, and
  `RectangleMark`; compose multiple marks in one chart or use `ForEach` for grouped series.
- Configure axes (`AxisMarks`, values, labels, grid lines) deliberately; avoid hiding scale/units
  users need to interpret data. Use `chartXScale`/`chartYScale` domains when data ranges matter.
- Selection and scrubbing APIs differ by OS version (iOS 17+ introduces newer selection patterns);
  gate with availability and keep a non-interactive fallback on older targets.
- 3D/advanced chart APIs exist only on newer SDKs; verify availability at compile time and provide
  a 2D/table fallback rather than assuming support on the minimum OS.

## Accessibility and fallbacks

- Charts are visual; provide an accessible representation: labels/values per mark or an
  accessibility representation, plus a concise textual summary of key values/trends nearby.
- Support Dynamic Type in axis labels/annotations, sufficient contrast, and avoid color-only
  encoding; distinguish series with labels/patterns/shapes as well as color.
- For dense or small datasets, consider a table/list alternative; test VoiceOver traversal order
  and ensure interactive selection has a keyboard/accessibility equivalent.

## Performance

- Aggregate/downsample large datasets off the main actor; avoid formatting thousands of labels per
  frame. Cache parsed values and avoid recomputing in chart body during animations.
- Keep animations short and restricted to changed marks; measure scroll/update performance when
  charts appear inside scroll views. Release-build/device checks are required for performance
  claims.
