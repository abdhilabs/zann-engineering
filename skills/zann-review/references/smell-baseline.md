# Smell baseline

Judgment-only heuristics for the Standards axis, drawn from the generic refactoring code-smell
vocabulary. This is a deliberate 11-smell subset; do not extend it from memory during review.

- **Repository rules override.** If a documented repository or platform-skill standard endorses
  what a smell would flag, suppress the smell finding.
- **Always a judgment call.** Report each as a labelled heuristic ("possible Feature Envy"), never
  as a hard violation. Tooling-enforced style is skipped; do not re-report formatter/linter errors.
- **Match the diff, cite the hunk.** Each finding names the smell, quotes the relevant hunk, and
  suggests the fix below.
- **Spec-dependent concerns stay on the Spec axis.** Speculative Generality is intentionally omitted
  here because the Standards pass has no spec to judge whether abstraction is premature; the Spec
  axis reports unrequested scope instead.

## Names and boundaries

- **Mysterious Name** — a function, variable, or type whose name does not reveal what it does or
  holds. Fix: rename it to match its responsibility; if no honest name exists, simplify the design
  first.
- **Duplicated Code** — the same logic shape appears in more than one hunk or file in the change.
  Fix: extract the shared shape and call it from both places.
- **Feature Envy** — a method reaches into another object's data more than its own. Fix: move the
  method onto the data it envies, or pass the needed value explicitly.
- **Data Clumps** — the same group of fields or parameters travels together repeatedly. Fix: bundle
  them into one type that carries the invariant.
- **Primitive Obsession** — a primitive or string stands in for a domain concept that deserves its
  own type. Fix: introduce a small domain type with validation/operations.
- **Message Chains** — long `a.b().c().d()` navigation couples the caller to a path through
  objects. Fix: hide the walk behind one method on the first object.

## Structure and change

- **Repeated Switches** — the same `switch`/`if` cascade on the same type recurs across the change.
  Fix: use polymorphism or one shared mapping.
- **Shotgun Surgery** — one logical change requires scattered edits across many files in the diff.
  Fix: gather what changes together into one module/owner.
- **Divergent Change** — one file or module is edited for several unrelated reasons. Fix: split so
  each module changes for one reason.
- **Middle Man** — a class or function mostly delegates onward without adding behavior. Fix: remove
  it and call the real target directly.
- **Refused Bequest** — a subclass or implementer ignores/overrides most of what it inherits. Fix:
  replace inheritance with composition or a narrower contract.
