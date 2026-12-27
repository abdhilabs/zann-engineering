# Availability and API migration

## Availability gates

- Know the minimum deployment target before using any newer API. Wrap newer APIs with `#available`
  and provide a fallback that satisfies the same behavior/acceptance criteria.
- Prefer a small compatibility wrapper/modifier when availability branches repeat; keep the
  deployment target unchanged unless the product explicitly approves raising it.
- Do not ship an unavailable branch without testing the fallback on the minimum OS or a simulator
  running that OS. Availability checks prove compilation, not runtime behavior.

## Deprecations and SDK changes

- Hard-deprecated APIs: replace when touching the area, with tests covering behavior before/after.
- Soft-deprecated APIs: flag in review/follow-up and avoid mixing large migrations into unrelated
  features.
- Before replacing an API, confirm the replacement exists on all deployment targets and check
  behavioral differences (default styling, animations, accessibility).
- Record framework migrations that affect app-wide behavior or minimum OS in an ADR/decision note.

## Liquid Glass and new visual systems

See `references/liquid-glass-latest-apis.md` for Liquid Glass adoption, availability gating, and
fallbacks.

## Migration checklist

1. Inventory APIs used below/around the target OS with compiler warnings and search.
2. For each change, list old behavior, new API, fallback, and minimum OS.
3. Update previews/tests and accessibility labels; run light/dark/large text checks.
4. Keep unrelated refactors out of the migration; review diff for accidental minimum OS bump.
5. Report what was verified on which OS/simulator and what remains device-only.

## API verification

Framework APIs change across SDKs; when unsure whether an API exists or its availability, inspect
the SDK interface/compiler diagnostics or Apple documentation rather than guessing. This reference
states patterns, not a guarantee of availability for every SDK version.

## WRONG/RIGHT availability patterns

`LiquidGlassSurface`/`SolidSurface` are hypothetical wrapper names illustrating the pattern.

```swift
// WRONG: raises minimum OS silently or calls a newer API unguarded
LiquidGlassSurface() // hypothetical wrapper name; iOS 26-only API used in iOS 17 target

// RIGHT: #available gate with a tested fallback
if #available(iOS 26, *) {
  LiquidGlassSurface()
} else {
  SolidSurface() // hypothetical fallback view
}
```

```swift
// WRONG: duplicated availability branches scattered across files
if #available(iOS 17, *) {
  Image(systemName: "heart").symbolEffect(.bounce)
} else {
  Image(systemName: "heart")
}

// RIGHT: one shared compatibility view/modifier with a single gate
struct BounceSymbol: View {
  let name: String
  var body: some View {
    let image = Image(systemName: name)
    if #available(iOS 17, *) {
      image.symbolEffect(.bounce)
    } else {
      image
    }
  }
}
```

Soft-deprecated migration: isolate the replacement in its own change, add tests, and document
minimum OS/fallback rather than mixing behavior changes into an unrelated PR.

When adding a new API, state in the PR/report: minimum OS, fallback behavior, and what was
tested on which simulator/device OS.
