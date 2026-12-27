# blank-lines-around-multiline-statements

**Separate multi-line statements from adjacent statements at the same indentation level with a blank line.** Individual properties before multi-line statements can stay grouped with the following statement.

#### Why?

Similar to adding [blank lines between scopes](https://swift.airbnb.tech/#newline-between-scope-siblings), blank lines make it easier to distinguish individual statements when reading a function.

```swift
// WRONG
func exploreSolarSystem() {
  let planets = findPlanets(
    orbiting: star,
    within: searchRadius,
  )
  // Find any planets with atmospheres
  for planet in planets {
    guard planet.hasAtmosphere else { continue }
    // Scan the atmosphere and record any planets with potential for life
    let atmosphere = scanAtmosphere(of: planet)
    if atmosphere.isBreathable {
      recordDiscovery(planet)
    }
  }
  reportDiscoveries()
}

// RIGHT
func exploreSolarSystem() {
  let planets = findPlanets(
    orbiting: star,
    within: searchRadius,
  )

  // Find any planets with atmospheres
  for planet in planets {
    guard planet.hasAtmosphere else { continue }

    // Scan the atmosphere and record any planets with potential for life
    let atmosphere = scanAtmosphere(of: planet)
    if atmosphere.isBreathable {
      recordDiscovery(planet)
    }
  }

  reportDiscoveries()
}
```

A single-line variable declaration can stay together with the following statement when that statement uses the variable and has no leading comment.

```swift
// RIGHT
var totalMass = 0.0
for planet in planets {
  totalMass += planet.mass
}

report(totalMass)
```
