# prefer-zero-argument-on-change

**Prefer the zero-argument SwiftUI `onChange(of:)` closure when neither the old value nor the new value is used.**

#### Why?

The two-argument closure makes the reader check whether the old or new value matters. When neither is used, the zero-argument closure is shorter and makes that clear.

```swift
// WRONG
PlanetList(planets: planets)
  .onChange(of: planets) { _, _ in
    starMap.refresh()
  }

// RIGHT
PlanetList(planets: planets)
  .onChange(of: planets) {
    starMap.refresh()
  }

// ALSO RIGHT: The closure uses the new value
TextField("Search planets", text: $query)
  .onChange(of: query) { _, newQuery in
    results = galaxy.planets(matching: newQuery)
  }

// ALSO RIGHT: The closure compares the old and new values
Text(altitude.formatted())
  .onChange(of: altitude) { oldValue, newValue in
    isClimbing = newValue > oldValue
  }
```
