# Liquid Glass, latest APIs, and deprecations

## Liquid Glass and new visual systems

- Adopt Liquid Glass/new material systems (iOS 26+ where available) only when product/design
  explicitly requests them; otherwise keep the existing visual language. Gate every new API with
  `#available` and provide a fallback for older deployment targets.
- Prefer system-provided glass containers/styles over manually recreating glass effects; verify
  readability, contrast, and legibility over content in light/dark/high-contrast and increased
  transparency settings.
- Respect reduce transparency and reduce motion: provide solid/less-motion fallbacks.
- Check performance on older devices; glass/material effects can be expensive in scroll lists or
  large surfaces. Do not assume visual parity across OS versions.
- SDK APIs for new visual systems are version-specific; inspect compiler/SDK availability rather
  than copying snippets without gates. Record minimum-OS implications if adoption is app-wide.

## Latest APIs and soft deprecations

See `references/availability-and-migration.md` for deprecation/migration policy, availability
wrappers, and SDK verification steps.
