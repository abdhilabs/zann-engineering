# use-implicit-types

**Don't include types where they can be easily inferred.**

 

```swift
// WRONG
let sun: Star = Star(mass: 1.989e30)
let earth: Planet = Planet.earth

// RIGHT
let sun = Star(mass: 1.989e30)
let earth = Planet.earth

// NOT RECOMMENDED. However, since the linter doesn't have full type information, this is not enforced automatically.
let moon: Moon = earth.moon // returns `Moon`

// RIGHT
let moon = earth.moon
let moon: PlanetaryBody? = earth.moon

// WRONG: Most literals provide a default type that can be inferred.
let enableGravity: Bool = true
let numberOfPlanets: Int = 8
let sunMass: Double = 1.989e30

// RIGHT
let enableGravity = true
let numberOfPlanets = 8
let sunMass = 1.989e30

// WRONG: Types can be inferred from if/switch expressions as well if each branch has the same explicit type.
let smallestPlanet: Planet =
  if treatPlutoAsPlanet {
    Planet.pluto
  } else {
    Planet.mercury
  }

// RIGHT
let smallestPlanet =
  if treatPlutoAsPlanet {
    Planet.pluto
  } else {
    Planet.mercury
  }

// WRONG: Static members don't need an explicit type when it can be inferred from context.
var planet: Planet {
  Planet.earth
}

launchSpaceship(toward: Planet.mars)
spaceship.style = SpaceshipStyle.futuristic

// RIGHT
var planet: Planet {
  .earth
}

launchSpaceship(toward: .mars)
spaceship.style = .futuristic

// RIGHT: Initializers can be written with either the full type name or `.init`.
func makeSun() -> Star {
  Star(mass: 1.989e30)
}

// ALSO RIGHT
func makeSun() -> Star {
  .init(mass: 1.989e30)
}
```
