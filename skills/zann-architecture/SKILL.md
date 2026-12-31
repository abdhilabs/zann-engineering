---
name: zann-architecture
description: Use when making architecture or structure decisions.
---

# Zann Architecture

Working standard for application architecture decisions in any repository: layer boundaries,
state ownership, persistence and sync, provider seams, testing, module boundaries, and
decision records.

`references/mvvm-clean-architecture.md` owns the shared cross-pattern standard: invariants,
boundaries, module layout, micro features, layer patterns, state/lifecycle,
persistence/network/sync, external providers, DI, testing, verification, checklists, and
decision records. The other references are pattern-specific implementation guides that rely on
those shared rules.

Pattern guides:

- `references/mvvm-clean-architecture.md` — shared cross-pattern standard + MVVM + Clean Architecture.
- `references/tca-ios.md` — The Composable Architecture (TCA) for Apple-platform projects.
- `references/mvi-clean-architecture.md` — MVI + Clean Architecture (Android-first with iOS mapping).
- `references/networking.md` — Moya-style API abstraction + app-owned `NetworkService` without Moya/Alamofire.
- `references/sockets-websockets.md` — realtime sockets and WebSocket protocol patterns.

## When to Use

- Designing a new feature, module, or screen flow, or refactoring the structure of an existing one.
- Deciding where state, persistence, networking, or a third-party provider belongs.
- Splitting modules or defining micro feature boundaries.
- Reviewing a change that crosses layers or changes a stored-data, sync, or provider contract.

Platform-specific style, rules, and tooling live in the platform skills (`zann-ios` for Swift/iOS
and `zann-android` for Kotlin/Android). When a platform skill is not installed, follow the target
repository's own platform conventions. This skill is the entry point for the architecture guides
above.

The target repository's own architecture, tooling, and conventions win where they exist. Record
what applies in the project's `AGENTS.md`.

## Proposals and reuse-first changes

When proposing a new capability or API surface, argue from reuse first:

- Try extending the existing method or type before adding a new one. A new type is justified only
  when the existing contract encodes an assumption that must change (ownership model, lifecycle,
  public exposure of internal models) — state that assumption and what would break for current
  callers.
- Prefer parameterizing an existing view, engine, or view model with an injected environment or
  adapter over building a parallel implementation; duplicating a large existing surface drifts on
  every future change.
- Each new public type needs a one-line reason against its closest existing alternative plus its
  compatibility cost. Types internal to the design stay internal.
- A proposal or sample-implementation deliverable ends with a change-rationale section answering
  "why not extend X?" for each new type, and a tradeoff table (choice, why, cost/alternative).
- Do not add a `Non-goals` section to a proposal for this user: it lists options the reader cannot
  act on. State concrete constraints and exclusions inline where they affect the chosen design.
- When the requester says to treat an existing helper or prototype as nonexistent, omit it from
  the design entirely; cite it only as a documented constraint or defect, never as the
  foundation of the new contract.
