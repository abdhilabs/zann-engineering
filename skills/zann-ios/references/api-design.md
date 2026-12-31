# Apple-style Swift API design and naming

House defaults for writing Swift APIs the way Apple's API Design Guidelines describe them: clarity
at the call site first. Target repository conventions and the existing house rules in this skill
win where they are more specific. This reference supplements naming for new/refactored APIs,
argument labels, method pairs, properties, and public documentation comments.

## Clarity at the call site

- Clarity at the point of use is the primary goal; clarity beats brevity. Code should read like an
  English phrase without needing to look up the declaration.
- Name by role, not by type (`birthDate`, not `birthDateString`; `greeting`, not `greetingString`).
  Put the general concept before qualifiers (`titleMarginRight`).
- Avoid abbreviations that are not established terms of art; spell words out unless the shorter
  form is universally understood in the domain (`URL`, `HTTP`, `ID`).
- Include enough type information when the surrounding context does not carry it
  (`horizontalDistance` rather than an ambiguous `distance`).
- Do not document implementation details in the name; name the behavior or value the caller gets.

## Naming rules

- Types and protocols use UpperCamelCase; methods, properties, parameters, and enum cases use
  lowerCamelCase. Acronyms are all caps except when they begin a lowerCamelCase name (`URLSession`,
  `urlSession`, `userID`).
- Types are nouns (`Person`, `VideoPlayer`, `Score`). Protocols describe what something is or can
  do: capability protocols end in `-able`/`-ible` (`Equatable`, `ProgressReporting`); a protocol
  should not be named with a type suffix when it describes capability.
- Booleans read as assertions (`isEmpty`, `hasPrefix`, `isEnabled`); avoid `get` prefixes for
  properties; methods are verbs or verb phrases (`remove`, `contains`, `makeIterator`).
- Parameter labels complete the English phrase; do not repeat the parameter type in its label. Use
  prepositions to connect roles (`move(from:to:)`, `remove(at:)`, `replace(_:with:)`). Omit labels
  only when arguments cannot be meaningfully distinguished or when the label adds no information;
  keep labels otherwise for clarity and documentation.
- Event handler/delegate methods describe the event in past tense and take the source first:
  `func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent: Int)`.
- Match Swift/Apple conventions and the repository's existing vocabulary; use consistent terms for
  the same concept across properties, methods, errors, and docs. Do not prefix types with the
  module name or Objective-C class-style prefixes.

## Mutating and non-mutating pairs

- Name a mutating operation with a verb and its non-mutating counterpart with the `-ed`/`-ing`
  form or a noun where that reads naturally: `sort()` / `sorted()`, `reverse()` / `reversed()`,
  `append(_:)` (mutating) vs `appending(_:)` (non-mutating), `union(_:)` (noun-style operation).
- Methods that return a new value should not imply mutation; methods that mutate should not sound
  like queries. Avoid pairing a mutating method with a non-mutating one under the same name with
  ambiguous return usage; choose names that make the mutation explicit.
- Keep error handling and side effects visible in names/docs (`validate()`, `save()`,
  `loadIfNeeded()`); do not hide expensive work or thrown errors behind innocuous property access.
- Return types should be concrete when callers need them; use protocols/generics when the
  abstraction is genuinely part of the contract. Use default arguments instead of overload chains
  when defaults clarify call sites.

## Properties, types, and protocols

- Prefer `let`/computed properties over methods for simple, cheap, side-effect-free values; use
  methods when work is expensive, throwing, async, or mutates state.
- Give custom types a single clear responsibility and keep initializers explicit about required
  inputs; avoid public mutable stored properties that let callers bypass invariants.
- Use `struct`/`enum` for value semantics and `class` only when identity/shared mutation is
  required; use `enum`/`sealed` style empty cases (Swift `enum`) for closed sets of states or
  outcomes.
- Protocol requirements should describe capabilities, not concrete implementation steps. Prefer
  protocol extensions for shared behavior only when semantics are clear; avoid retroactive
  conformance that changes meaning globally.

## Documentation comments

- Every public/open declaration gets a `///` documentation comment: a one-line summary sentence
  ending with a period, then blank line and details when useful. Describe what the API does and
  when to use it, not how it is implemented.
- Document parameters (`- Parameter name: ...`) when their meaning, valid range, ownership, or
  invariants are not obvious; document `- Returns:` when the result needs explanation, `- Throws:`
  for each error condition, and `- Complexity:`/threading/availability requirements where relevant.
- State preconditions and side effects explicitly (must be called on main actor, consumes input,
  idempotent, throws cancellation). Keep doc comments in sync with names, labels, and behavior.
- For deprecations, use `@available(*, deprecated, renamed: ..., message: ...)` and document the
  migration; do not deprecate without a replacement path for callers.
- Write examples that compile logically and reflect the current API; avoid documenting unverified
  behavior or future plans as shipped API.

## Review checklist

- [ ] Does the declaration read clearly at the call site, with labels that complete the phrase?
- [ ] Are names role-based, non-abbreviated, consistent with the glossary, and free of type/module
      prefixes?
- [ ] Do mutating/non-mutating and throwing/async/expensive operations read correctly?
- [ ] Are public/open declarations documented with synced summary, parameters, returns, throws,
      and important invariants?
- [ ] Does the target repository style override any choice here, and are compatibility/deprecation
      paths preserved?
