# prefer-switch-over-if-case

- **Prefer exhaustive `switch` statements over `if case ... else` statements.**

#### Why?

Switch statements are the canonical way to exhaustively switch over an enum. An `if case .. else` statement is also handling all cases, but lacks the full exhaustiveness checking of switch statements (for example, that a `default:` case is unreachable if the switch statement explicitly switches over all of the enum's cases).

```swift
// WRONG
if case let .success(planet) = scanResult {
  catalog(planet)
} else {
  resumeScanning()
}

// RIGHT
switch scanResult {
case .success(let planet):
  catalog(planet)
default:
  resumeScanning()
}
```
