# blank-lines-before-comments

**Add a blank line before comments.** A blank line isn't needed before a comment at the start of a scope.

#### Why?

A blank line before a comment visually separates the code it describes from the preceding code.

```swift
// WRONG
func launchSpacecraft() {
  let destination = solarSystem.planets[0]
  // Refuel before departing for the next planet.
  spacecraft.refuel()
  spacecraft.launch(toward: destination)
}

// RIGHT
func launchSpacecraft() {
  let destination = solarSystem.planets[0]

  // Refuel before departing for the next planet.
  spacecraft.refuel()
  spacecraft.launch(toward: destination)
}
```

```swift
// WRONG
struct SolarSystem {
  /// The inner terrestrial planets
  let innerPlanets = [mercury, venus, earth, mars]
  /// The outer gas giants
  let outerPlanets = [jupiter, saturn, uranus, neptune]
  /// Minor dwarf planets in the asteroid belt and kuiper belt
  let dwarfPlanets = [ceres, pluto, eris]
}

// RIGHT
struct SolarSystem {
  /// The inner terrestrial planets
  let innerPlanets = [mercury, venus, earth, mars]

  /// The outer gas giants
  let outerPlanets = [jupiter, saturn, uranus, neptune]

  /// Minor dwarf planets in the asteroid belt and kuiper belt
  let dwarfPlanets = [ceres, pluto, eris]
}
```
