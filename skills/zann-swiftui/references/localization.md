# Localization

## Strings and formatting

- Route every user-facing string through string catalogs/localized keys; no concatenated translated
  fragments. Use format strings with positional arguments and plural rules; SwiftUI `Text` with a
  `LocalizedStringKey` localizes literals automatically, but dynamically built strings need
  explicit `String(localized:)`/catalog keys.
- Use localized date/number/currency formatting APIs and the user's locale/time zone. Avoid
  hardcoded date formats, decimal separators, or English month/day names.
- Handle parameterized accessibility labels and alerts carefully; localize button titles too.
  Don't put user-facing text in domain/data error codes — map error codes to localized messages in
  presentation.

## Layout and scripts

- Test with pseudo-localized and long-translation strings; layouts must expand/scroll rather than
  clip. Avoid fixed-width buttons/labels that assume English length.
- Support right-to-left layouts: use leading/trailing, not left/right, and verify mirrored icons and
  gesture directions where relevant. Test RTL on key screens.
- Names, addresses, and numbers may have different script/format rules; avoid assuming Latin text or
  single-word names.
- Images containing text should be localized or replaced with localized overlays; App Store
  metadata/screenshots may need localized assets separately.

## Testing and workflow

- Enable pseudolocalization/String Catalog review and run the changed flow in at least one long
  translation and one RTL locale on simulator if available.
- Add tests for plural/format selection on model/formatter helpers; UI tests can assert key labels
  exist in localized bundles.
- Keep default/source strings meaningful and unique: String Catalog source-string keys are the
  source text; for programmatic keys define a key type/constants rather than scattering raw keys.
  Don't use English literals as arbitrary identifiers for non-display logic.
