# Zann iOS house rules and overrides

These are Zann house policies where the bundled Airbnb-derived catalog either differs or has no
equivalent. Files under `rules/` stay mirrored verbatim; where an override below names a rule id,
the house rule wins.

## Line width

- Maximum 160 display columns (wide CJK/emoji count 2; ZWJ/modifier emoji sequences count once;
  inline tabs count 4 columns).
- 2 spaces per indentation level, no tabs in indentation, no trailing whitespace (including on blank
  lines), LF endings, newline at EOF.
- Overrides the mirrored `column-width` rule (Airbnb 100-column default and 130 lint threshold).
- Configure repo formatting/lint tooling to 160 when a project has no competing standard.

## Trailing commas and closing parentheses

- Required on multi-line, multi-element array and dictionary literals.
- Never on function calls, parameter/argument lists, tuples, or single-line/single-element lists.
  Overrides the mirrored `trailing-commas` rule, which also required them on calls/declarations.
- A multi-line call/declaration keeps its closing `)` on its own line (`long-function-invocation`)
  without a trailing comma before it. Keeping `)` with the final argument remains only a fallback
  where repo formatting already produces it.

## Conditions and guard bodies

- Keep single-line conditions on one line: `if arguments == [...] {` and `guard let x else {` must
  not break after the leading keyword. This clarifies `multi-line-conditions`; only conditions that
  genuinely span multiple lines break after `if`/`guard` and indent continuation by 2 spaces.
- Multi-line guards put `else` on its own line (`wrap-guard-else`).
- House guard-body rule (no mirrored catalog equivalent): keep a single-line guard's condition and
  opening `else {` on the same line, but put every non-empty guard body on its own indented lines.

  WRONG:
  `guard let x else { return }`

  RIGHT:
  `guard let x else {`
  `  return`
  `}`

## Empty braces

- Empty braces contain a single space: `init() { }`, never `init() {}` (`space-in-empty-braces`).
