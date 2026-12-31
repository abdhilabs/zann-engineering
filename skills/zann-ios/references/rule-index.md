# Rule index

Generated from `rules/*.md`; do not edit by hand. Regenerate with
`python3 <skills-dir>/zann-ios/scripts/build-rule-index.py`.

| Rule | Summary |
| --- | --- |
| [`alphabetize-and-deduplicate-imports`](../rules/alphabetize-and-deduplicate-imports.md) | Alphabetize and deduplicate module imports within a file. |
| [`anonymous-trailing-closures`](../rules/anonymous-trailing-closures.md) | Prefer trailing closure syntax for closure arguments with no parameter name. |
| [`attributes-on-prev-line`](../rules/attributes-on-prev-line.md) | Place attributes for functions, types, and computed properties on the line above the declaration. |
| [`auto-enum-values`](../rules/auto-enum-values.md) | Use Swift's automatic enum values unless they map to an external source. |
| [`avoid-class-prefixes`](../rules/avoid-class-prefixes.md) | Avoid Objective-C-style acronym prefixes. |
| [`avoid-extended-lifetime-in-tests`](../rules/avoid-extended-lifetime-in-tests.md) | Avoid using `withExtendedLifetime` in unit tests. |
| [`avoid-force-unwrap-in-tests`](../rules/avoid-force-unwrap-in-tests.md) | Avoid force-unwrapping in unit tests. |
| [`avoid-global-functions`](../rules/avoid-global-functions.md) | Avoid global functions whenever possible. |
| [`avoid-guard-in-tests`](../rules/avoid-guard-in-tests.md) | Avoid `guard` statements in unit tests. |
| [`avoid-redundant-closures`](../rules/avoid-redundant-closures.md) | Avoid single-expression closures that are always called immediately. |
| [`avoid-redundant-expectation-comments`](../rules/avoid-redundant-expectation-comments.md) | In Swift Testing, avoid expectation message strings that trivially restate the expectation condition without adding additional context. |
| [`blank-line-after-multiline-switch-case`](../rules/blank-line-after-multiline-switch-case.md) | Insert a blank line following a switch case with a multi-line body. |
| [`blank-line-at-start-or-end-of-scopes`](../rules/blank-line-at-start-or-end-of-scopes.md) | Omit blank lines at the top and bottom of scopes. |
| [`blank-lines-around-multiline-statements`](../rules/blank-lines-around-multiline-statements.md) | Separate multi-line statements from adjacent statements at the same indentation level with a blank line. |
| [`blank-lines-before-comments`](../rules/blank-lines-before-comments.md) | Add a blank line before comments. |
| [`bool-names`](../rules/bool-names.md) | Name booleans like `isSpaceship`, `hasSpacesuit`, etc. |
| [`capitalize-acronyms`](../rules/capitalize-acronyms.md) | Acronyms in names (`ID`, `URL`, etc) should be all-caps except when it’s the start of a name that would otherwise be lowerCamelCase, in w... |
| [`cifilter-builtins`](../rules/cifilter-builtins.md) | Prefer CIFilter's typed factory methods (via `CIFilterBuiltins`) over the string-based `CIFilter(name:)` initializer and KVO `setValue(_:... |
| [`closure-brace-spacing`](../rules/closure-brace-spacing.md) | Closures should have a single space or newline inside each brace. |
| [`colon-spacing`](../rules/colon-spacing.md) | Colons should always be followed by a space, but not preceded by a space. |
| [`column-width`](../rules/column-width.md) | Each line should have a maximum column width of 100 characters. **Zann house override: 160 columns — see [house-rules.md](house-rules.md).** |
| [`complex-callback-block`](../rules/complex-callback-block.md) | Extract complex callback blocks into methods to reduced nestedness. |
| [`complex-property-observers`](../rules/complex-property-observers.md) | Extract complex property observers into methods. |
| [`count-where`](../rules/count-where.md) | Prefer using `count(where: { ... |
| [`doc-comments-before-attributes`](../rules/doc-comments-before-attributes.md) | Place doc comments for a declaration before any attributes or modifiers. |
| [`doc-comments-before-declarations`](../rules/doc-comments-before-declarations.md) | Use doc comments (`///`) instead of regular comments (`//`) before declarations within type bodies or at the top level. |
| [`else-on-same-line`](../rules/else-on-same-line.md) | Else statements should start on the same line as the previous condition's closing brace, unless the conditions are separated by a blank l... |
| [`extension-access-control`](../rules/extension-access-control.md) | Specify the access control for each declaration in an extension individually. |
| [`favor-constructors`](../rules/favor-constructors.md) | Use constructors instead of Make() functions for NSRange and others. |
| [`favor-void-closure-return`](../rules/favor-void-closure-return.md) | Favor `Void` return types over `()` in closure declarations. |
| [`final-classes-by-default`](../rules/final-classes-by-default.md) | Default classes to `final`. |
| [`guards-at-top`](../rules/guards-at-top.md) | When validating preconditions at the start of a scope, prefer using `guard` statements over `if` statements. |
| [`implicitly-unwrapped-optionals`](../rules/implicitly-unwrapped-optionals.md) | Prefer initializing properties at `init` time whenever possible, rather than using implicitly unwrapped optionals. |
| [`indent-multiline-string-literals`](../rules/indent-multiline-string-literals.md) | Indent the body and closing triple-quote of multiline string literals, unless the string literal begins on its own line in which case the... |
| [`infer-property-types`](../rules/infer-property-types.md) | Prefer letting the type of a variable or property be inferred from the right-hand-side value rather than writing the type explicitly on t... |
| [`infix-operator-spacing`](../rules/infix-operator-spacing.md) | Infix operators should have a single space on either side. |
| [`inline-let-when-destructuring`](../rules/inline-let-when-destructuring.md) | When destructuring an enum case or a tuple, place the `let` keyword inline, adjacent to each individual property assignment. |
| [`is-empty`](../rules/is-empty.md) | Prefer using `isEmpty` over comparing `count` against zero. |
| [`limit-access-control`](../rules/limit-access-control.md) | Access control should be at the strictest level possible. |
| [`limit-consecutive-whitespace`](../rules/limit-consecutive-whitespace.md) | Limit consecutive whitespace to one blank line or space, excluding indentation. |
| [`long-function-declaration`](../rules/long-function-declaration.md) | Separate [long](https://swift.airbnb.tech/#column-width) function declarations with line breaks before each argument label, and before th... |
| [`long-function-invocation`](../rules/long-function-invocation.md) | [Long](https://swift.airbnb.tech/#column-width) function calls should also break on each argument. **Zann house override: closing paren own line, no trailing comma in call/declaration lists — see [house-rules.md](house-rules.md).** |
| [`long-ternary-operator-expressions`](../rules/long-ternary-operator-expressions.md) | [Long](https://swift.airbnb.tech/#column-width) ternary operator expressions should wrap before the `?` and before the `:`, putting each... |
| [`long-typealias`](../rules/long-typealias.md) | [Long](https://swift.airbnb.tech/#column-width) type aliases of protocol compositions should wrap before the `=` and before each individu... |
| [`mark-types-and-extensions`](../rules/mark-types-and-extensions.md) | Each type and extension which implements a conformance should be preceded by a `MARK` comment. |
| [`marks-within-types`](../rules/marks-within-types.md) | Use `// MARK:` to separate the contents of type definitions and extensions into the sections listed below, in order. |
| [`modifier-order`](../rules/modifier-order.md) | Use consistent ordering for modifiers. |
| [`modifiers-on-same-line`](../rules/modifiers-on-same-line.md) | Place modifiers for a declaration on the same line as the rest of the declaration. |
| [`multi-line-array`](../rules/multi-line-array.md) | Multi-line arrays should have each bracket on a separate line. |
| [`multi-line-conditions`](../rules/multi-line-conditions.md) | Multi-line conditional statements should break after the leading keyword. **Zann house clarification: single-line conditions stay inline — see [house-rules.md](house-rules.md).** |
| [`multi-line-expression-braces`](../rules/multi-line-expression-braces.md) | The opening brace following a multi-line expression should wrap to a new line. |
| [`name-tuple-elements`](../rules/name-tuple-elements.md) | Name members of tuples for extra clarity. |
| [`namespace-using-enums`](../rules/namespace-using-enums.md) | Use caseless `enum`s for organizing `public` or `internal` constants and functions into namespaces. |
| [`newline-at-eof`](../rules/newline-at-eof.md) | Files should end in a newline. |
| [`newline-between-scope-siblings`](../rules/newline-between-scope-siblings.md) | Declarations that include scopes spanning multiple lines should be separated from adjacent declarations in the same scope by a newline. |
| [`newline-between-subsections`](../rules/newline-between-subsections.md) | Add empty lines between property declarations of different kinds. |
| [`no-direct-standard-out-logs`](../rules/no-direct-standard-out-logs.md) | Prefer dedicated logging systems like [`os_log`](https://developer.apple.com/documentation/os/logging) or [`swift-log`](https://github.co... |
| [`no-file-literal`](../rules/no-file-literal.md) | Don't use `#file`. |
| [`no-filepath-literal`](../rules/no-filepath-literal.md) | Don't use `#filePath` in production code. |
| [`no-semicolons`](../rules/no-semicolons.md) | Avoid using semicolons. |
| [`no-space-inside-collection-brackets`](../rules/no-space-inside-collection-brackets.md) | There should be no spaces inside the brackets of collection literals. |
| [`no-spaces-around-function-parens`](../rules/no-spaces-around-function-parens.md) | For function calls and declarations, there should be no spaces before or inside the parentheses of the argument list. |
| [`omit-closure-void-return`](../rules/omit-closure-void-return.md) | Omit `Void` return types from closure expressions. |
| [`omit-explicit-init`](../rules/omit-explicit-init.md) | Omit explicit `.init` when not required. |
| [`omit-function-void-return`](../rules/omit-function-void-return.md) | Omit `Void` return types from function definitions. |
| [`omit-internal-keyword`](../rules/omit-internal-keyword.md) | Omit the `internal` keyword when defining types, properties, or functions with an internal access control level. |
| [`omit-redundant-break`](../rules/omit-redundant-break.md) | Omit redundant `break` statements in switch cases. |
| [`omit-redundant-memberwise-init`](../rules/omit-redundant-memberwise-init.md) | Omit redundant memberwise initializers. |
| [`omit-redundant-typed-throws`](../rules/omit-redundant-typed-throws.md) | Omit redundant typed `throws` annotations from function definitions. |
| [`omit-return`](../rules/omit-return.md) | Omit the `return` keyword when not required by the language. |
| [`omit-self`](../rules/omit-self.md) | Don't use `self` unless it's necessary for disambiguation or required by the language. |
| [`optional-nil-check`](../rules/optional-nil-check.md) | Check for nil rather than using optional binding if you don't need to use the value. |
| [`past-tense-events`](../rules/past-tense-events.md) | Event-handling functions should be named like past-tense sentences (e.g. |
| [`preconditions-and-asserts`](../rules/preconditions-and-asserts.md) | Handle an unexpected but recoverable condition with an `assert` method combined with the appropriate logging in production. |
| [`prefer-bound-generic-extension-shorthand`](../rules/prefer-bound-generic-extension-shorthand.md) | When extending bound generic types, prefer using generic bracket syntax (`extension Collection<Planet>`), or sugared syntax for applicabl... |
| [`prefer-conditional-assignment-to-control-flow`](../rules/prefer-conditional-assignment-to-control-flow.md) | When initializing a new property with the result of a conditional statement (e.g. |
| [`prefer-contains`](../rules/prefer-contains.md) | Prefer using `contains` over `filter(_:).isEmpty`, `first(where:) != nil`, and `range(of:) != nil`. |
| [`prefer-content-builder`](../rules/prefer-content-builder.md) | Prefer `@ContentBuilder` over `@ViewBuilder`. |
| [`prefer-first-where`](../rules/prefer-first-where.md) | Prefer using `first(where: { ... |
| [`prefer-flatmap`](../rules/prefer-flatmap.md) | Prefer using `flatMap { ... |
| [`prefer-for-loop-over-forEach`](../rules/prefer-for-loop-over-forEach.md) | Prefer using `for` loops over the functional `forEach(…)` method, unless using `forEach(…)` as the last element in a functional chain. |
| [`prefer-if-expressions-over-ternary-operators`](../rules/prefer-if-expressions-over-ternary-operators.md) | Prefer `if` expressions over ternary operators for single-expression return values. |
| [`prefer-if-let-shorthand`](../rules/prefer-if-let-shorthand.md) | When unwrapping an optional, prefer reusing the existing identifier rather than introducing a new one. |
| [`prefer-immutable-statics`](../rules/prefer-immutable-statics.md) | Prefer immutable or computed static properties over mutable ones whenever possible. |
| [`prefer-immutable-values`](../rules/prefer-immutable-values.md) | Prefer immutable values whenever possible. |
| [`prefer-lazy-map`](../rules/prefer-lazy-map.md) | Prefer `lazy.map` over `map` when the chain reduces to a single result (`joined(separator:)`, `min`, `max`, `reduce`, `contains`, etc). |
| [`prefer-min-over-sorted`](../rules/prefer-min-over-sorted.md) | Prefer using `min()` over `sorted().first`. |
| [`prefer-opaque-generic-parameters`](../rules/prefer-opaque-generic-parameters.md) | Prefer using opaque generic parameters (with `some`) over verbose named generic parameter syntax where possible. |
| [`prefer-struct-swift-testing-suites`](../rules/prefer-struct-swift-testing-suites.md) | Prefer defining Swift Testing suites as `struct`s. |
| [`prefer-swift-string-api`](../rules/prefer-swift-string-api.md) | Prefer the standard library `String` `replacing(_:with:)` API over Foundation's `replacingOccurrences(of:with:)`. |
| [`prefer-swift-testing`](../rules/prefer-swift-testing.md) | Prefer [Swift Testing](https://developer.apple.com/documentation/testing) over XCTest for new test suites. |
| [`prefer-switch-over-if-case`](../rules/prefer-switch-over-if-case.md) | Prefer exhaustive `switch` statements over `if case ... |
| [`prefer-throwing-tests`](../rules/prefer-throwing-tests.md) | Prefer throwing tests to `try!`. |
| [`prefer-zero-argument-on-change`](../rules/prefer-zero-argument-on-change.md) | Prefer the zero-argument SwiftUI `onChange(of:)` closure when neither the old value nor the new value is used. |
| [`redundant-backticks`](../rules/redundant-backticks.md) | Omit backticks around identifiers unless required by the language. |
| [`redundant-empty-view`](../rules/redundant-empty-view.md) | In SwiftUI view builders, omit redundant `else { EmptyView() }` branches. |
| [`redundant-environment-key-implementation`](../rules/redundant-environment-key-implementation.md) | Prefer using the `@Entry` macro to define properties inside `EnvironmentValues`. |
| [`redundant-equatable-implementation`](../rules/redundant-equatable-implementation.md) | Prefer using a generated Equatable implementation when comparing all properties of a type. |
| [`redundant-get`](../rules/redundant-get.md) | Omit the `get` clause from a computed property declaration that doesn't also have a `set`, `willSet`, or `didSet` clause. |
| [`redundant-swift-testing-suite-macro`](../rules/redundant-swift-testing-suite-macro.md) | Omit the Swift Testing `@Suite` macro unless providing configuration like `@Suite(.serialized)`. |
| [`redundant-swiftui-group`](../rules/redundant-swiftui-group.md) | Omit SwiftUI `Group` wrappers where redundant, and prefer `@ContentBuilder` over `Group` where equivalent. |
| [`redundant-variable`](../rules/redundant-variable.md) | Avoid defining variables that are then returned immediately. |
| [`redundant-viewbuilder`](../rules/redundant-viewbuilder.md) | Omit `@ContentBuilder` when it is not required. |
| [`remove-blank-lines-between-chained-functions`](../rules/remove-blank-lines-between-chained-functions.md) | Remove blank lines between chained functions. |
| [`remove-redundant-effects-in-tests`](../rules/remove-redundant-effects-in-tests.md) | Remove redundant `throws` and `async` effects from test cases. |
| [`return-arrow-spacing`](../rules/return-arrow-spacing.md) | Place a space on either side of a return arrow for readability. |
| [`simple-stored-property-attributes-on-same-line`](../rules/simple-stored-property-attributes-on-same-line.md) | Place simple attributes for stored properties on the same line as the rest of the declaration. |
| [`simplify-generic-constraints`](../rules/simplify-generic-constraints.md) | Prefer defining simple generic constraints in the generic parameter list rather than in the where clause. |
| [`single-line-comments`](../rules/single-line-comments.md) | Comment blocks should use single-line comments (`//` for code comments and `///` for documentation comments), rather than multi-line comm... |
| [`single-line-expression-braces`](../rules/single-line-expression-braces.md) | The opening brace following a single-line expression should be on the same line as the rest of the statement. |
| [`single-propery-per-line`](../rules/single-propery-per-line.md) | Only define a single property or enum case per line. |
| [`sort-typealiases`](../rules/sort-typealiases.md) | Sort protocol composition type aliases alphabetically. |
| [`space-in-empty-braces`](../rules/space-in-empty-braces.md) | Include a single space in an empty set of braces (`{ }`). |
| [`spaces-over-tabs`](../rules/spaces-over-tabs.md) | Use 2 spaces to indent lines. |
| [`standard-library-type-shorthand`](../rules/standard-library-type-shorthand.md) | For standard library types with a canonical shorthand form (`Optional`, `Array`, `Dictionary`), prefer using the shorthand form over the... |
| [`static-type-methods-by-default`](../rules/static-type-methods-by-default.md) | When defining type functions in classes, prefer `static func` over `class func`. |
| [`subsection-organization`](../rules/subsection-organization.md) | Within each top-level section, place content in the following order. |
| [`swift-testing-test-case-names`](../rules/swift-testing-test-case-names.md) | In Swift Testing, name test cases as sentences using raw identifiers, rather than using lowerCamelCase. |
| [`swiftui-synthesized-init`](../rules/swiftui-synthesized-init.md) | For internal SwiftUI views, prefer using the synthesized memberwise init by defining internal properties rather than private properties. |
| [`switch-avoid-default`](../rules/switch-avoid-default.md) | When switching over an enum, generally prefer enumerating all cases rather than using the `default` case. |
| [`test-suite-access-control`](../rules/test-suite-access-control.md) | In test suites, test cases should be `internal`, and helper methods and properties should be `private`. |
| [`time-intensive-init`](../rules/time-intensive-init.md) | Avoid performing any meaningful or time-intensive work in `init()`. |
| [`trailing-commas`](../rules/trailing-commas.md) | Add a trailing comma after the last element of multi-line, multi-element comma-separated lists. **Zann house override: array/dictionary literals only; never calls/params/tuples — see [house-rules.md](house-rules.md).** |
| [`trailing-whitespace`](../rules/trailing-whitespace.md) | Trim trailing whitespace in all lines. |
| [`unchecked-sendable`](../rules/unchecked-sendable.md) | Prefer to avoid using `@unchecked Sendable`. |
| [`unnecessary-enum-arguments`](../rules/unnecessary-enum-arguments.md) | Omit enum associated values from case statements when all arguments are unlabeled. |
| [`unnecessary-parens`](../rules/unnecessary-parens.md) | Omit unnecessary parentheses. |
| [`unowned-captures`](../rules/unowned-captures.md) | Avoid using `unowned` captures. |
| [`unused-closure-parameter-naming`](../rules/unused-closure-parameter-naming.md) | Name unused closure parameters as underscores (`_`). |
| [`unused-function-parameter-naming`](../rules/unused-function-parameter-naming.md) | Name unused function parameters as underscores (`_`). |
| [`upgrade-self`](../rules/upgrade-self.md) | Bind to `self` when upgrading from a weak reference. |
| [`url-macro`](../rules/url-macro.md) | If available in your project, prefer using a `#URL(_:)` macro instead of force-unwrapping `URL(string:)!` initializer. |
| [`use-anyobject`](../rules/use-anyobject.md) | Use `AnyObject` instead of `class` in protocol definitions. |
| [`use-camel-case`](../rules/use-camel-case.md) | Use UpperCamelCase for type and protocol names, and lowerCamelCase for everything else. |
| [`use-commas-in-and-conditions`](../rules/use-commas-in-and-conditions.md) | In conditional statements (`if`, `guard`, `while`), separate boolean conditions using commas (`,`) instead of `&&` operators. |
| [`use-implicit-types`](../rules/use-implicit-types.md) | Don't include types where they can be easily inferred. |
| [`void-instance`](../rules/void-instance.md) | Avoid using `Void()` as an instance of `Void`. |
| [`void-type`](../rules/void-type.md) | Avoid using `()` as a type. |
| [`whitespace-around-braces`](../rules/whitespace-around-braces.md) | Braces should be surrounded by a single whitespace character (either a space, or a newline) on each side. |
| [`whitespace-around-comment-delimiters`](../rules/whitespace-around-comment-delimiters.md) | Include spaces or newlines before and after comment delimiters (`//`, `///`, `/*`, and `*/`) |
| [`wrap-guard-else`](../rules/wrap-guard-else.md) | Add a line break before the `else` keyword in a multi-line guard statement. **Zann house addition: non-empty guard bodies are multi-line — see [house-rules.md](house-rules.md).** |
| [`wrap-if-statement-bodies`](../rules/wrap-if-statement-bodies.md) | Wrap `if` statement and `if` expression bodies onto multiple lines. |
| [`wrap-multiline-conditional-assignment`](../rules/wrap-multiline-conditional-assignment.md) | Add a line break after the assignment operator (`=`) before an `if` or `switch` expression, and indent the following `if` / `switch` expr... |
| [`wrap-single-line-declaration-bodies`](../rules/wrap-single-line-declaration-bodies.md) | Wrap function and property bodies onto multiple lines. |
| [`wrap-switch-case-bodies`](../rules/wrap-switch-case-bodies.md) | Wrap switch case bodies onto multiple lines. |
