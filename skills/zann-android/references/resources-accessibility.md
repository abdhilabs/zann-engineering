# Resources, accessibility, localization, and layout adaptation

Default Android layouts must work with large fonts, RTL languages, TalkBack, dark/dynamic color,
and varied window sizes. Treat these as acceptance criteria, not polish.

## Resources and localization

- All user-visible text lives in `strings.xml` with `stringResource`/`pluralStringResource` in
  Compose (or `getString`/`getQuantityString` in Views); never concatenate translated sentences or
  hardcode UI strings in Kotlin. Use format placeholders and positional arguments for reordering.
- Use `<plurals>` for counts and locale-aware formatters (`NumberFormat`, `DateFormat`/java.time
  formatters with locale) rather than manual separators/date math. Keep formatting near the UI/
  presentation layer; domain models hold typed values.
- If `minSdk` is below 26 and code uses `java.time`, verify the module enables core library
  desugaring (`isCoreLibraryDesugaringEnabled` plus the declared desugar dependency) before relying
  on those APIs; otherwise use the project's supported date/time API.
- On `targetSdk` 35+ edge-to-edge is enforced: enable it deliberately (`enableEdgeToEdge()` where the
  activity library provides it) and consume system-bar/IME insets; verify behavior against the
  module's `targetSdk` and Compose/activity versions.
- Use start/end APIs (`padding(start = ..., end = ...)` in Compose, start/end margin attributes in XML,
  `Start`/`End` alignment) instead of left/right so RTL mirrors correctly. `absolutePadding` is the
  direction-agnostic, non-mirroring variant; use it only when intentionally absolute. Test with a
  pseudo-locale or RTL locale and long translations.
- Resource names are descriptive snake_case grouped by feature/component; avoid generic names like
  `title` that collide across screens. Keep content descriptions, error messages, and actions in
  resources too.
- Colors/typography come from the theme/Material tokens (or app design tokens); support dark theme
  and dynamic color where the app opts in. Do not hardcode hex colors or raw font sizes in
  composables except for explicit brand exceptions.

## Typography, touch targets, and semantics

- Use `MaterialTheme.typography`/semantic text styles and `sp`; text must wrap, ellipsize with a
  meaningful rule, or scroll at large font scale. Avoid fixed-height containers around text.
- Minimum touch target is 48dp on Android; Material components provide it. For custom clickable
  rows, expand the clickable/contentShape area to the whole row and keep visual padding inside.
- Decorative images have `contentDescription = null`; meaningful images/icons have concise
  localized descriptions. Functional icons need labels/roles; don't rely on color alone to convey
  state.
- Use heading semantics/roles where supported (`semantics { heading() }`, `Role.Button`, `Role.Tab`)
  and logical reading order. Merge descendants for composite controls when appropriate; avoid
  duplicate announcements from nested clickables.
- Custom canvas/gesture components need explicit semantics, accessible actions, keyboard/D-pad/
  TalkBack alternatives, and visible focus/pressed states.

## Window insets and adaptive layout

- Draw edge-to-edge deliberately: consume window insets with `Scaffold` content padding or
  `WindowInsets` modifiers, apply IME insets so inputs/buttons stay reachable, and keep content
  clear of system bars/cutouts. Test gesture navigation and landscape.
- Use adaptive layouts (WindowSizeClass, `ListDetailPaneScaffold`/alternative established patterns,
  or constraint-based composables) for tablets, foldables, and landscape; do not lock orientation
  to fake phone-only compatibility unless the product explicitly requires it.
- Avoid fixed widths/heights and hardcoded screen dimensions for content; use responsive
  constraints and minimum touch/size rules. Support multi-window resizing without clipping or
  losing state.
- Scrollable screens must remain usable when the keyboard opens and at largest font scale; test
  content with long labels and error text.

```kotlin
// WRONG: hardcoded color, fixed 40dp target, icon-only button with no accessible label
IconButton(onClick = onDelete, modifier = Modifier.size(40.dp)) {
    Icon(Icons.Default.Delete, contentDescription = null, tint = Color.Red)
}

// RIGHT: resources, semantic style, 48dp+ row target, explicit button role and action label
Row(
    modifier = Modifier
        .fillMaxWidth()
        .clickable(
            onClickLabel = stringResource(R.string.delete_item),
            role = Role.Button,
            onClick = onDelete,
        )
        .padding(horizontal = 16.dp, vertical = 12.dp),
    verticalAlignment = Alignment.CenterVertically,
) {
    Icon(
        imageVector = Icons.Default.Delete,
        contentDescription = null, // row text already describes the action
        tint = MaterialTheme.colorScheme.error,
    )
    Text(
        text = stringResource(R.string.delete_item),
        style = MaterialTheme.typography.bodyLarge,
    )
}
```

`onDelete` and resource ids above are illustrative app-owned values.
