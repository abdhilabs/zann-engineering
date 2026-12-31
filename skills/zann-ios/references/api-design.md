# Apple-style Swift API design and naming

House defaults for writing Swift APIs the way Apple's public API Design Guidelines, DocC guidance,
and open-source Swift practice describe them: clarity at the call site first. Target repository
conventions and the existing house rules in this skill win where they are more specific. This
reference supplements naming for new/refactored APIs, argument labels, method pairs, properties,
API surface, and documentation comments.

## Clarity at the call site

- Clarity at the point of use is the primary goal; clarity beats brevity. Code should read like an
  English phrase without needing to look up the declaration.
- Include the words needed to avoid ambiguity; omit needless words. Name by role, not by type
  (`birthDate`, not `birthDateString`; `greeting`, not `greetingString`). Put the general concept
  before qualifiers (`titleMarginRight`).
- Avoid abbreviations that are not established terms of art; spell words out unless the shorter
  form is universally understood in the domain (`URL`, `HTTP`, `ID`).
- Include enough type information when surrounding context does not carry it
  (`horizontalDistance` rather than an ambiguous `distance`).
- Prefer methods/properties over free functions except when there is no obvious `self`, the
  function is an unconstrained generic, or established domain notation favors function syntax.
- Use familiar, precise terminology consistently; do not invent synonyms for the same concept
  across methods, properties, errors, and documentation.

## Naming rules

- Types and protocols use UpperCamelCase; methods, properties, parameters, and enum cases use
  lowerCamelCase. Acronyms are all caps except when they begin a lowerCamelCase name (`URLSession`,
  `urlSession`, `userID`); omit type-name prefixes in Swift-only APIs unless the repository needs
  Objective-C interoperability.
- Types are nouns (`Person`, `VideoPlayer`, `Score`). Protocols describe what something is or can
  do: capability protocols use a consistent suffix such as `-able`/`-ible`/`-ing` (`Equatable`,
  `ProgressReporting`); avoid a type suffix in a capability protocol name.
- Booleans read as assertions (`isEmpty`, `hasPrefix`, `isEnabled`); avoid `get` prefixes for
  properties; methods are verbs or verb phrases (`remove`, `contains`, `makeIterator`).
- Argument labels complete the call phrase:
  - Label the first argument when it forms a prepositional phrase or adds role meaning
    (`removeBoxes(havingLength: 12)`, `move(from:to:)`, `remove(at:)`).
  - Omit the first label when it completes the base-name phrase (`addSubview(view)`) or for
    value-preserving conversions (`RGBColor(cmykColor)`).
  - Label remaining arguments (including defaulted ones) according to their role; do not repeat
    type names in labels (`replace(_:with:)`).
- Event handler/delegate methods describe the event in past tense and take the source first:
  `func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int)`.
- Match repository vocabulary and Swift conventions; do not prefix types with the module name or
  Objective-C class-style prefixes for Swift-only code.

## Side effects, mutating pairs, and methods

- Name side-effect-free operations as noun phrases and side-effecting operations as imperative
  verbs. Methods that return a new value should not imply mutation; methods that mutate should not
  sound like queries.
- Mutating/non-mutating pairs (mutating first):
  - Imperative verb + past participle: `sort()` / `sorted()`, `reverse()` / `reversed()`.
  - Verb with a direct object uses `-ing` for the non-mutating version:
    `stripNewlines()` / `strippingNewlines()`, `append(_:)` / `appending(_:)`.
  - Noun-described operations use `form` for the mutating version: `formUnion(_:)` / `union(_:)`,
    `formIntersection(_:)` / `intersection(_:)`.
- Prefer a property for a simple, O(1), side-effect-free value; use a method when work is
  expensive/non-O(1), throwing, async, or mutates state. Document complexity when a computed
  property is not O(1).
- Keep error handling and side effects visible in names/docs (`validate()`, `save()`,
  `loadIfNeeded()`); do not hide expensive work, mutation, or thrown errors behind innocuous
  property access.
- Avoid opaque Boolean flags at call sites: prefer a labeled option/enum or separate methods; if a
  Boolean parameter is necessary, label it so the call reads clearly (`render(animated:)`, not an
  unexplained positional `true`). Use natural prepositions for labels (`for` for purpose/scope/
  target, `with` for an accompanying value/collaborator, `from`/`to` for source/destination) and
  keep them consistent with existing APIs.
- Avoid ambiguous overloads and overloads differing only by return type. Prefer default arguments
  for common optional choices; add overloads when call forms are semantically distinct and clearer.
- Use `consuming`/`borrowing` parameter modifiers only when ownership/copy behavior matters and the
  toolchain supports them; document own/borrow effects instead of annotating gratuitously. Apply
  `@discardableResult` only when ignoring the result is intentionally safe, never to hide a
  meaningful success/failure signal.

## Types, protocols, and API surface

- Use `struct`/`enum` for value semantics and `class` only when identity/shared mutation is
  required; use `enum` for closed sets of states or outcomes.
- Give types a single clear responsibility; keep initializers explicit about required inputs and
  avoid public mutable stored properties that let callers bypass invariants.
- Use protocols for real substitution/abstraction/customization points; prefer concrete types when
  they communicate the contract more clearly. Document protocol requirements as capabilities, and
  avoid retroactive conformances/extensions that change meaning globally.
- Use generics when relationships between input/output types matter and constrain them to actual
  requirements. Use `some P` for a hidden single concrete implementation and `any P` when runtime
  polymorphism/existential is needed.
- Swift defaults to `internal` when no access modifier is written; do not rely on that default for
  intent. Choose the strictest access that compiles (`private` over `fileprivate`, avoid `public`
  members in internal types), use `package` for cross-module collaboration inside one Swift
  package, and make only intended client API `public`; keep signature types at least as accessible
  as the declaration. Public API is a long-lived contract: prefer additive evolution and
  compatibility shims over abrupt signature changes.
- For binary-distributed SDKs/libraries with library evolution enabled, use `@frozen`,
  `@usableFromInline`, and `@inlinable` deliberately and only under the repository's
  library-evolution policy: they affect ABI/resilience and can prevent future changes. Do not add
  them speculatively to app-only modules.
- Annotate declaration-level availability with `@available`; deprecate before removal with a
  useful `message` and, where applicable, `renamed:` replacement guidance. Provide migration paths
  for callers. OS/feature availability gating and fallback paths belong to `zann-swiftui`'s
  availability-and-migration reference; isolation, `Sendable`, task lifetime, and cancellation
  semantics belong to `zann-swift-concurrency`.
- Prefer `throws` for fallible operations so callers use `try`/`catch`; use `Result` when the
  success/failure value must be stored, passed, or composed as data; use typed throws
  (`throws(MyError)`, Swift 6+) only when a deliberately narrow error contract is required and
  supported by the toolchain/language mode (not tied to an OS deployment target). Preserve
  meaningful error distinctions.

## Documentation comments

- Document declarations you add or change; every public/open declaration should have a `///`
  documentation comment. Preserve the repository's doc-comment exceptions (compiler directives,
  grouped-block comments, and local helpers do not need duplicate comments). Start with a concise
  standalone summary sentence (ideally around 150 characters), then a blank line and discussion
  when context is useful. Describe what the API does, when to use it, and its returned/accessed
  value, not its implementation; keep existing comments synced with names, labels, and behavior.
- Use DocC/Swift Markdown structure: `- Parameters:` (nested list) or one `- Parameter name:` entry
  per parameter, `- Returns:`, `- Throws:`; use each structured section at most once. Document
  parameters using their internal names, and document non-O(1) computed-property complexity.
- Use inline backticks for symbols/code and fenced blocks with a lowercase language tag (`swift`)
  for examples. Use a `Note`/`Important` aside only for genuinely consequential constraints or
  hazards (lifetime/invariant/resume rules); do not turn every detail into a warning.
- State preconditions, isolation/threading requirements, ownership, and side effects explicitly
  (must be called on main actor, consumes input, idempotent, throws cancellation). Keep comments
  synchronized with names, labels, and behavior.
- For deprecations, use `@available(*, deprecated, renamed: ..., message: ...)` and document the
  migration. Keep examples compiling against current APIs; never document unverified behavior or
  future plans as shipped behavior.

## Formatting and organization boundary

- Apple has no single mandatory Swift formatting style; `swift-format` is an official configurable
  tool and its defaults are not universal Apple policy. Follow the repository's formatter/lint
  config and header conventions; Zann's 160-column/two-space house rules are separate house
  overrides in this skill.
- For larger types, keep stored properties/initializers easy to find and group members into
  logical extensions by role; test features at the abstraction level nearest the code. MARK
  headings, file layout, and license banners are repository conventions, not Swift-wide rules.

## Review checklist

- [ ] Does the declaration read clearly at the call site, with labels that complete the phrase?
- [ ] Are names role-based, non-abbreviated, consistent with the glossary, and free of unnecessary
      type/module prefixes?
- [ ] Do side-effect, mutating/non-mutating, throwing/async/expensive operations read correctly,
      with noun operations using `form` for mutation?
- [ ] Is API surface minimal and intentional (access control, availability/deprecation, error
      modeling, `some`/`any`, protocol vs concrete, default args vs overloads)?
- [ ] Is changed/public API documented as appropriate, with synced summary, structured parameters/
      returns/throws, invariants, and DocC formatting, respecting doc-comment exceptions?
- [ ] Does the target repository style override any choice here, and are compatibility/deprecation
      paths preserved?
