---
name: zann-ios
description: Use when writing or reviewing Swift/Apple-platform code.
---

# Zann iOS — Swift & iOS working standard

Zann's working standard for Swift on iOS/macOS. This file holds the house decisions: formatting defaults, naming, file organization, safety patterns, and a review checklist. Airbnb's lintable rule detail is bundled in `rules/` beside this file.

Use this skill whenever creating, editing, reviewing, or refactoring Swift. It is the default for Swift style decisions.

## When to Use

- Creating or editing any `.swift` file on iOS, macOS, watchOS, tvOS or visionOS.
- Reviewing a Swift diff or pull request for correctness, style, ownership, or lifecycle issues.
- Refactoring, renaming, or reorganizing Swift types, files, or target structure.
- Deciding between competing style rules in a Swift codebase.

Not for other platform ecosystems (platform-specific lifecycle and concurrency rules differ), not for pure Xcode project/signing operations, and not for runtime diagnosis that needs device telemetry.

Prefer modern SwiftUI state, observation (`@Observable`), navigation (`NavigationStack`), and structured concurrency conventions for work touching those areas; the sections below cover the lintable style.

## Architecture guidance

- For architecture and structure decisions (layer boundaries, state ownership, persistence/sync, module layout, MVVM + Clean Architecture micro features), load `zann-architecture`.
- For SwiftUI framework technique load `zann-swiftui`; for isolation, Sendable, task lifetime, cancellation, and Swift 6 migration load `zann-swift-concurrency`.
- The target repository's own architecture, tooling, and conventions win where they exist.

## Reading a rule

A bracketed lowercase hyphenated token like [`guards-at-top`] is a rule id; brackets elsewhere (for example `[weak self]` or `[T]`) are Swift syntax. The full text — rationale, examples, exceptions — is in the rule files bundled with this skill:

`rules/<rule-id>.md`

Read only the rule files the current task touches. Rules not summarized here cover both formatter-driven details (spacing, modifier order, wrapping, blank lines) and semantic rules (for example `anonymous-trailing-closures`, `omit-explicit-init`); consult `rules/` whenever a rule is not stated above. Enumerate the full catalog from the installed skill with `ls <skills-dir>/zann-ios/rules/`, open the generated topic index at `<skills-dir>/zann-ios/references/rule-index.md`, or run `python3 <skills-dir>/zann-ios/scripts/check-skill-refs.py`; the script prints every rule with no bracketed citation in this summary.

## References

- `references/api-design.md` — Apple-style Swift API design and naming: call-site clarity, role-based names and argument labels, side-effect/mutating pairs, API surface/availability/errors, and DocC-style documentation comments.
- `references/house-rules.md` — Zann house overrides and additions: 160-column width, collection-only trailing commas, single-line conditions, multi-line guard bodies; wins where it differs from the mirrored catalog.
- `references/rule-index.md` — generated topic index of every rule file (`rules/<rule-id>.md`); use it to find the relevant rule files before reading them.

## Precedence and settled conflicts

Where the house rules and the Airbnb rules disagree, this table records the settled decision. Do not re-open it per review.

| Topic | Decision |
|---|---|
| Repo tooling vs this skill | A repo's own SwiftFormat/SwiftLint config wins for pure formatting. With no tooling, this skill is the standard. |
| Line width | 160 columns hard (house override of the mirrored 100/130 guidance); details in `references/house-rules.md`. |
| Indentation | 2 spaces, no tabs. |
| Imports | One alphabetized block, attributes last alphabetized (`@_spi` before `@testable` by attribute name) [`alphabetize-and-deduplicate-imports`]. Do **not** insert a blank line before `@testable` unless repo tooling already enforces it. |
| MARK outside types | `// MARK: - TypeName`, `// MARK: - TypeName + ProtocolName`, or `// MARK: ProtocolName` when the extension immediately follows the type [`mark-types-and-extensions`]. |
| MARK inside type/extension bodies | Access-level sections only, in order Lifecycle, Open, Public, Package, Internal, Fileprivate, Private [`marks-within-types`]. No descriptive subsections there. `// MARK: - Description` is for top-level file sections only. |
| Multi-line closing parenthesis | On its own line [`long-function-invocation`]; no trailing comma on the call/declaration argument list (house override in `references/house-rules.md`). Keeping the closing paren with the final argument is the fallback only where repo formatting already produces it. |
| Trailing commas | Required on multi-line, multi-element array and dictionary literals only; never on function calls, parameter/argument lists, tuples, or single-line/single-element lists (house override of Airbnb's [`trailing-commas`]; details in `references/house-rules.md`). |
| Access control in extensions | Per declaration (`extension Foo { private func … }`); never `private extension` [`extension-access-control`]. |
| Extension grouping | One extension per protocol conformance is the house default. A single extension conforming to several related protocols with `// MARK: - TypeName + ProtocolA, ProtocolB` is acceptable [`mark-types-and-extensions`]. |
| Immutability | Airbnb's strict reading is the default: `map`/`compactMap`/`filter` instead of appending/removing [`prefer-immutable-values`]. Use a local mutable accumulator only when it is materially clearer or the copy cost matters, kept in a named helper. |
| `Void` | Omit `-> Void` on function declarations [`omit-function-void-return`] and closure expressions [`omit-closure-void-return`]; write `Void` in closure types [`favor-void-closure-return`]. Use `Void` not `()` as a type [`void-type`], and `()` not `Void()` as an instance [`void-instance`]. |
| `switch` over closed enum | Enumerate every case rather than using `default` [`switch-avoid-default`]. A `default` is acceptable when the branch should stay valid as cases are added (for example a derived `isRunning` property) or when listing cases is genuinely burdensome (for example an `Equatable` implementation). Use `@unknown default` for framework/open enums. |
| SwiftUI init | Internal stored properties for the synthesized memberwise init, but `@State`/dynamic properties stay `private` [`swiftui-synthesized-init`]. |
| Optional binding | Short-hand `if let value` / `guard let self else` [`prefer-if-let-shorthand`], [`upgrade-self`]. |

## Formatting

- Max 160 display columns (wide CJK/emoji count 2; ZWJ/modifier emoji sequences count once); 2 spaces per indent level (tab indentation fails; inline tabs count as 4 columns); no trailing whitespace, including on blank lines; newline at EOF, LF line endings [`column-width`], [`trailing-whitespace`], [`spaces-over-tabs`], [`newline-at-eof`]. `scripts/check-style.sh` enforces width/tabs/whitespace/CRLF/EOF plus one-line declaration/guard bodies and call-list trailing commas (heuristic); full 2-space indentation stays with the repo formatter. See `references/house-rules.md`.
- At most one consecutive blank line [`limit-consecutive-whitespace`]; no blank line at the start or end of a scope [`blank-line-at-start-or-end-of-scopes`]; blank lines around multi-line statements [`blank-lines-around-multiline-statements`].
- Opening brace on the same line [`whitespace-around-braces`]; `else` on the same line as `}`.
- Wrap function, initializer, subscript, and computed-property bodies onto multiple lines; a non-empty body never shares the declaration line [`wrap-single-line-declaration-bodies`]. Wrap `if`/`if`-expression bodies [`wrap-if-statement-bodies`] and `switch` case bodies [`wrap-switch-case-bodies`] onto multiple lines too.
- House guard-body rule: keep a single-line guard's condition and opening `else {` on one line, but put every non-empty `guard` body on its own indented lines (see `references/house-rules.md`). Do not write `guard let x else { return }`.
- Empty braces contain a single space: `init() { }`, never `init() {}` [`space-in-empty-braces`].
- Single-line closures carry one space inside each brace [`closure-brace-spacing`].
- One space around infix operators and `->`; no space before a colon, one after; no space inside collection brackets [`infix-operator-spacing`], [`colon-spacing`], [`no-space-inside-collection-brackets`].
- Keep single-line conditions on one line: `if arguments == [...] {` and `guard let x else {` must not break after the leading keyword. Only conditions that genuinely span multiple lines break after `if`/`guard` and indent continuation by 2 spaces [`multi-line-conditions`]; see `references/house-rules.md`. Multi-line guards put `else` on its own line [`wrap-guard-else`].
- No semicolons [`no-semicolons`]. Multi-line string literals indent content one level [`indent-multiline-string-literals`].
- Do not use `#imageLiteral` or `#colorLiteral`.

Xcode editor defaults matching this standard:

```bash
defaults write com.apple.dt.Xcode DVTTextEditorTrimTrailingWhitespace -bool YES
defaults write com.apple.dt.Xcode DVTTextEditorTrimWhitespaceOnlyLines -bool YES
defaults write com.apple.dt.Xcode DVTTextIndentTabWidth -int 2
defaults write com.apple.dt.Xcode DVTTextIndentWidth -int 2
defaults write com.apple.dt.Xcode DVTTextPageGuideLocation -int 160
```

## Naming

- UpperCamelCase for types and protocols, lowerCamelCase for everything else [`use-camel-case`].
- Acronyms all-caps, except at the start of a lowerCamelCase name: `URLValidator`, `urlValidator`, `userID` [`capitalize-acronyms`].
- Booleans read as assertions: `isLoading`, `hasPermission`, `isSpaceship` [`bool-names`].
- Event handlers are past-tense sentences: `didTapBookButton()` [`past-tense-events`].
- No Objective-C-style acronym prefixes [`avoid-class-prefixes`]; do not prefix types with the module name — the module already namespaces them.
- Name values for their role, not their type: `birthDate`, not `birthDateString`; `greeting`, not `greetingString`. Put the general concept before the qualifier: `titleMarginRight`.
- Noun protocols describe what something is (`Creature`); capability protocols use a consistent capability suffix such as `-able`/`-ible`/`-ing` (`Sendable`, `ProgressReporting`).
- Avoid `Controller` except for real view controllers; prefer `Manager`, `Service`, or a domain noun.
- Name tuple members; beyond roughly three fields, make a struct [`name-tuple-elements`].
- Descriptive generic parameter names (`Element`, `Key`) where helpful; short conventional names such as `T` are fine for simple helpers.
- Delegate methods take the unnamed source first and describe the event: `func namePickerView(_ namePickerView: NamePickerView, didSelectName name: String)`.

## API design and naming

For new or renamed APIs, argument labels, method pairs, API surface choices, and documentation
comments, read `references/api-design.md`: optimize for clarity at the call site, name by role not
type, use labels that complete the phrase, distinguish mutating-first/non-mutating pairs
(`sort`/`sorted`, `stripNewlines`/`strippingNewlines`, `formUnion`/`union`), choose the strictest
access that compiles (`private` over `fileprivate`, `public` only for intended client API), and
document declarations you add or change with `///` DocC comments for public/open API while keeping
existing docs synced (preserving the `doc-comments-before-declarations` exceptions for directives,
grouped-block comments, and local helpers). For OS/feature availability gating see `zann-swiftui`;
for isolation/cancellation semantics see `zann-swift-concurrency`; this reference owns
declaration-level API shape and annotations.

## General Swift style

- Omit inferable types on the right-hand side: `let host = Host()`, `return .success(value)` [`use-implicit-types`], [`infer-property-types`].
- Annotate empty collections instead: `var names: [String] = []`, `var lookup: [String: Int] = [:]`.
- Omit unnecessary `self` [`omit-self`]; omit unnecessary parentheses [`unnecessary-parens`]; omit `return` where the language allows [`omit-return`]; omit `get` in read-only computed properties [`redundant-get`].
- Omit `(_)` in enum-case patterns when the associated value is unused [`unnecessary-enum-arguments`]; name unused function parameters `_` [`unused-function-parameter-naming`] and unused closure parameters `_` [`unused-closure-parameter-naming`].
- Use the canonical shorthand for standard library types: `[T]`, `[K: V]`, `T?` instead of the full generic form [`standard-library-type-shorthand`].
- Prefer constructors over legacy `Make…` functions [`favor-constructors`].
- Prefer `if` expressions over ternaries for single-expression returns; ternaries are fine nested in another expression such as a SwiftUI modifier [`prefer-if-expressions-over-ternary-operators`].
- Prefer `for` loops over `forEach(…)`, unless it is the last link of a functional chain [`prefer-for-loop-over-forEach`].
- Use default parameter values where they clarify call sites.
- Omit redundant memberwise initializers [`omit-redundant-memberwise-init`]; don't write `internal` [`omit-internal-keyword`]; don't restate effects [`omit-redundant-typed-throws`] or `break` [`omit-redundant-break`].
- Prefer structural pattern matching over `if case` chains where a `switch` reads better [`prefer-switch-over-if-case`].
- Bind optionals inline when destructuring instead of intermediate `let`s [`inline-let-when-destructuring`].
- Opaque generic parameters (`some`) over verbose named generics [`prefer-opaque-generic-parameters`]; simplify generic constraints [`simplify-generic-constraints`].
- When extending bound generic types, use generic bracket syntax (`extension Collection<Planet>`, `extension [Planet]`) [`prefer-bound-generic-extension-shorthand`].
- Use `AnyObject` not `class` in protocol constraints [`use-anyobject`].
- Mutable static state is global mutable state: prefer `static let` or computed `static var` [`prefer-immutable-statics`].

## Safety, ownership, lifecycle

- Closures capturing an owner: `[weak self]` then `guard let self else { return }` [`upgrade-self`]. Avoid `unowned` captures [`unowned-captures`]; do not default to optional-chaining through the whole closure body.
- Initialize properties in `init`; avoid implicitly unwrapped optionals except `UIViewController.view` [`implicitly-unwrapped-optionals`].
- No slow or side-effectful work in `init` — no network, DB connections, or large disk reads. Expose an explicit `start()`/`load()` [`time-intensive-init`].
- Extract complex property observers and callback bodies into named methods [`complex-property-observers`], [`complex-callback-block`].
- Group guards at the top of a scope [`guards-at-top`]. Multi-binding form:

```swift
guard
  let account,
  let token,
  token.isValid
else {
  return
}
```

- When only presence matters, write `thing != nil` rather than binding it [`optional-nil-check`].
- Unrecoverable precondition: `precondition` or `fatalError()`; unexpected but recoverable: `assert` plus production logging [`preconditions-and-asserts`]. The upstream rule prefers `fatalError` when the failure message is dynamic, but current Swift may omit trap messages from crash reports: log the diagnostic with `os.Logger` before trapping instead of relying on the message text.
- Never `print`, `debugPrint`, or `dump` for diagnostics: use `os.Logger` or `swift-log` [`no-direct-standard-out-logs`].
- Do not use `#file` [`no-file-literal`]; `#filePath` is banned in production code, use `#fileID` [`no-filepath-literal`].
- Prefer a `#URL(_:)` macro over force-unwrapped `URL(string:)!` when the project provides one [`url-macro`].
- Avoid `@unchecked Sendable`; conform properly, or use `@preconcurrency import` for modules not yet updated [`unchecked-sendable`]. If it is genuinely unavoidable, add an explicit safety justification comment, the rule's lint suppression (`no_unchecked_sendable`), and a follow-up plan to remove it; never silence a concurrency diagnostic merely to make a migration look finished. For all concurrency escape hatches, `zann-swift-concurrency` owns the required invariant/suppression/removal-plan rules.
- Let the compiler synthesize `Equatable` when all properties are compared [`redundant-equatable-implementation`].

Concurrency and SwiftUI architecture: `zann-ios` owns Swift style/language rules; target repository conventions and `zann-architecture` own architecture and state ownership.

## Patterns and organization

- Default classes to `final` [`final-classes-by-default`]; prefer `static func` over `class func`, reserving `class` for overridable methods [`static-type-methods-by-default`].
- Access control as strict as possible: `private` over `fileprivate`, `public` over `open`, and no `public` members in internal types [`limit-access-control`].
- Avoid global functions [`avoid-global-functions`]. Private file-level constants live at file scope; public constants are `static` members of their owning type; caseless enums namespace constants and functions [`namespace-using-enums`].
- Automatic raw values for internal enums; define explicit values with a comment when mapping an external protocol/source or when values are persisted/serialized across binaries [`auto-enum-values`].
- One extension per protocol conformance by default; when a single extension conforms to several related protocols, use the multi-protocol MARK [`mark-types-and-extensions`] and declare the access level on each extension member [`extension-access-control`]. Descriptions of sections use `// MARK: - Description` at file top level.
- Imports minimal: no `Foundation` when an umbrella import already covers it; deduplicated and alphabetized [`alphabetize-and-deduplicate-imports`].
- Remove dead code, template placeholder comments, empty lifecycle methods, unused declarations, unnecessary view-builder annotations on single-expression bodies, redundant `else { EmptyView() }` branches, and redundant `Group` wraps [`redundant-viewbuilder`], [`redundant-swiftui-group`], [`redundant-empty-view`].
- Subsection ordering inside a section: nested types and type aliases, static properties, static properties with bodies, class properties with bodies, SwiftUI dynamic properties grouped by type, instance properties, instance properties with bodies, static methods, class methods, instance methods; computed properties and property observers go at the end of the same-kind group [`subsection-organization`]. Sort protocol-composition typealiases alphabetically [`sort-typealiases`].
- Doc comments precede declarations and precede attributes in the order those rules specify [`doc-comments-before-declarations`], [`doc-comments-before-attributes`].
- Keep chained calls compact, without blank lines between links [`remove-blank-lines-between-chained-functions`]. When a new property is initialized from a conditional, use a single `if`/`switch` expression instead of initializing in every branch [`prefer-conditional-assignment-to-control-flow`]. Return values directly instead of assigning to a variable that is immediately returned [`redundant-variable`].

## Testing

- Prefer Swift Testing for new suites; keep useful existing XCTest coverage [`prefer-swift-testing`].
- Test case names are raw-identifier sentences, no `test` prefix, display-name string omitted; suites are UpperCamelCase and structs where possible [`swift-testing-test-case-names`], [`prefer-struct-swift-testing-suites`], [`redundant-swift-testing-suite-macro`]. Raw-identifier test names require Swift 6.2/Xcode 26; on older toolchains use plain lowerCamelCase method names or `@Test("display name")`.
- Test cases `internal`, helpers `private` [`test-suite-access-control`].
- No `guard` in tests — use `try #require` / `try XCTUnwrap` [`avoid-guard-in-tests`]; no force unwraps [`avoid-force-unwrap-in-tests`].
- No expectation messages that merely restate the condition [`avoid-redundant-expectation-comments`]. Prefer throwing test methods over `try!` [`prefer-throwing-tests`], use `#expect(throws:)` for expected errors, and drop redundant effect annotations [`remove-redundant-effects-in-tests`]; no unnecessary lifetime extension [`avoid-extended-lifetime-in-tests`].
- Test contracts and failure paths, not private implementation details. Control time and scheduling rather than sleeping to win a race.

## Performance

- `count(where:)` (Swift 6.0+; fall back to `filter { }.count` on older toolchains) over `filter { }.count` [`count-where`]; `isEmpty` over `count == 0` [`is-empty`].
- `flatMap` over `map { }.reduce([], +)` [`prefer-flatmap`]; `contains` over `filter(…).isEmpty` / `first(where:) != nil` [`prefer-contains`]; `first(where:)` over `filter(…).first` [`prefer-first-where`].
- `min()` over `sorted().first` [`prefer-min-over-sorted`]; `lazy.map` when the chain collapses to a single result [`prefer-lazy-map`].
- Prefer Swift string APIs over `NSString` bridging, e.g. `String.replacing(_:with:)` (iOS 16/macOS 13+; use `replacingOccurrences(of:with:)` on older deployment targets) rather than Foundation's `replacingOccurrences(of:with:)`; keep `options:`/`range:` overloads on Foundation, and watch empty-search-string behavior [`prefer-swift-string-api`].

## Apple frameworks

- Constructors over `Make…` helpers, e.g. `NSRange(location:length:)` [`favor-constructors`].
- `CIFilterBuiltins` typed factories over `CIFilter(name:)` plus KVC [`cifilter-builtins`].
- Prefer the zero-argument `onChange(of:)` closure when neither the old nor the new value is used [`prefer-zero-argument-on-change`].
- When adding properties to `EnvironmentValues`, prefer the `@Entry` macro over a hand-written `EnvironmentKey` conformance where the toolchain supports it [`redundant-environment-key-implementation`].
- Simple stored-property attributes stay on the same line as the declaration; attributes with named arguments, or more than one unnamed argument, go on the previous line [`simple-stored-property-attributes-on-same-line`].
- Prefer `@ContentBuilder` over `@ViewBuilder` where the SDK provides `@ContentBuilder`; on older toolchains keep `@ViewBuilder` [`prefer-content-builder`].
- Do not wrap a single expression in a closure that is called immediately — inline it [`avoid-redundant-closures`].

## Review checklist

Before calling Swift work done:

- [ ] Every changed line is ≤ 160 display columns, 2-space indented, no trailing whitespace, LF newline at EOF.
- [ ] Names describe roles; acronym, boolean, event, and casing rules hold.
- [ ] New classes are `final`; access control is the strictest that still compiles.
- [ ] Closures capturing an owner use `[weak self]` + `guard let self`; no `unowned`.
- [ ] No blocking, I/O, or side-effectful work in `init`; no I/O on the main thread; no `print`.
- [ ] Closed-enum switches enumerate cases; a justified `default` is allowed, and framework enums use `@unknown default`.
- [ ] Imports minimal, alphabetized, deduplicated; attributes last (`@_spi` before `@testable`).
- [ ] Protocol conformances in focused, MARKed extensions with per-declaration access control.
- [ ] Dead code, template comments, and unused declarations removed.
- [ ] Failure paths and cancellation handled or explicitly reported; no silenced concurrency diagnostics.
- [ ] Formatting: declaration/property/guard bodies are multi-line, single-line conditions stay inline, and call/parameter lists have no trailing comma.
- [ ] Behaviour-changing flows have tests at the contract level; new suites use Swift Testing.
- [ ] Accessibility basics checked on changed UI: Dynamic Type, labels/reading order, contrast, touch targets, reduced motion. Report what was actually exercised.

## Verify before claiming done

Run the mechanical check first — it catches the class of mistakes the checklist cannot self-enforce. From the target repository, invoke the installed skill, where `<skills-dir>` is `~/.agents/skills` unless `--skills-dir` or `AGENT_SKILLS_DIR` was set:

```bash
bash <skills-dir>/zann-ios/scripts/check-style.sh <files-or-dirs>
```

Then build and test with the target project's documented commands (`xcodebuild` with `xcbeautify` for readable logs, or the repository's CI script). State which destination ran the tests. A simulator or emulator result is not device, thermal, background-execution, migration, or release-build proof; name what remains unverified instead of implying full coverage.

## Attribution

- Credit the bundled rule set to the Airbnb Swift Style Guide by name: its rule ids, URLs and archive links may appear in prose, frontmatter and scripts.
- Do not name the sibling style skill this standard was assembled from; refer to it only as "house style (abdhilabs)". The restriction covers SKILL.md, frontmatter, references and every script docstring — a case-insensitive grep for that name over this skill directory must stay empty.
