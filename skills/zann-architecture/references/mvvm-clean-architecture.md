# MVVM + Clean Architecture

This is the MVVM + Clean Architecture working standard for application work in any repository.
It is part of the working standard carried into a project, not a framework a project has to
adopt: use it when a repository has no established architecture, and let the target repository's
own architecture, tooling, and conventions win where they already exist. Platform style, runtime
APIs, and tooling follow the platform skills (`zann-ios` for Swift/iOS and `zann-android` for
Kotlin/Android) and the target repository's own platform conventions.

Record what applies in the project's `AGENTS.md`: the layers actually present, the state owner
for each flow, the persistence promise, and the verification commands. Do not copy folders that a
feature does not use.

## Invariants

- Acknowledged work survives relaunch.
- A retry or replay does not repeat a user-visible side effect unless the operation is safe to
  repeat.
- Each piece of state has one owner and one lifetime.
- Domain rules do not depend on UI, storage, networking, or a framework.
- External providers sit behind an explicit seam selected by configuration.

## Boundaries

- **Presentation** owns views, feature state, and user intent. It does not own storage,
  network calls, or business rules.
- **Domain** owns entities, value types, repository contracts, use cases, and rules. It imports
  no UI, persistence, networking, or third-party framework, and never imports Data models or
  concrete repositories.
- **Data** implements the domain's contracts. Local and remote sources are separate when their
  failure modes differ; a repository combines them when the caller should not know the
  difference. DTO, request/response, and ORM types never leave Data; map them to domain
  entities at the boundary.
- **Composition root** creates concrete dependencies once per launch or per signed-in session.
  Nothing else constructs repositories, stores, or API clients.
- **Use cases** orchestrate several repository calls and business rules; a screen never
  coordinates several data sources itself.
- **Feature boundaries** keep a feature module importing shared domain/common/design modules,
  never another feature's View or ViewModel internals.
- Introduce a contract when a boundary is replaced in tests, swapped between local and remote,
  or shared by more than one implementation. One implementation with no test need does not need
  a protocol.
- Use cases are optional. Add one when an operation involves several boundaries, has a rule
  worth naming, or needs isolated tests. A single repository call does not need a wrapper.

## Modules and project layout

Start with one app target. Split into local modules/packages when at least one of these is true:

- repeated full rebuild or test feedback is slowing the team;
- a component has a distinct owner or release cadence;
- a boundary is reused by another target or product, not merely expected to be;
- a stable contract must be enforced by the compiler across teams.

Once modules are justified (or when the project already has them), use this layout:

```text
App/
  <App>.swift                @main entry; installs the composition root before showing UI
  CompositionRoot.swift      registers data sources, repositories, use cases, ViewModels
  RootView.swift             owns root navigation state and tab/stack composition
  Router.swift               maps navigation destinations to destination views
Modules/
  Domain/
    Models/                  domain entities, value types, enums (no Data/framework types)
    Contracts/               repository + service contracts consumed by use cases
    UseCases/
      <Capability>/          use case per non-trivial operation (protocol only at a swap/test boundary)
    Errors/                  typed domain errors shared across features (when needed)
  Networking/
    Transport/               APITarget, HTTPMethod, HTTPTask, NetworkService, NetworkError, config
    Realtime/                WebSocket/socket connection state machine + message codec (when needed)
    Tests/                   transport/contract tests
  Data/
    APIs/                    endpoint definitions per feature/backend (conform to APITarget)
    DataSources/Remote/      remote data source(s); protocol only at a swap/test boundary
    DataSources/Local/       local data source(s); protocol only at a swap/test boundary
    Models/Requests/         request payloads
    Models/Responses/        decoded response models
    Mappers/                 response/entity -> domain model mapping
    LocalServices/           database/container setup
    Repositories/            repository implementations
  Common/
    Navigation/              navigation state owner + destination enum
    Localization/            localized string lookup/formatting helpers
    Extensions/              small platform extensions (Date/String/collection/etc.)
    Utilities/               pure dependency-free helpers
    Logging/                 structured logger facade (no PII/secrets)
  DesignSystem/
    Tokens/                  colors, spacing, typography, radii
    Theme/                   light/dark theme mapping
    Resources/               shared assets, icons, fonts
  UI/
    Components/              shared generic controls, rows, cards
    States/                  loading/error/empty state views
    Layouts/                 shared layout containers
    Modifiers/               shared view modifiers
  <Feature>/
    Views/                   screens + feature-local components
    ViewModel/               ViewModel protocol + implementation
    Models/                  presentation-only UI models
Tests/
  Fixtures/                  JSON or in-memory fixtures
  Helpers/                   async/reactive waiting helpers, test builders
  <Feature>Tests/            unit/integration tests
<Widget or Extension>/       extension target when the app ships one
```

A single-target app maps the same folders inside the app target. Every module package has a tests
target and the app's deployment target. A feature module depends on `Domain`, `Common`, `UI`,
`DesignSystem`, and the DI framework only where the platform requires DI annotations — not on
`Data`, `Networking`, or the composition-root container. The app/composition root constructs
dependencies and injects them into features.

Dependency direction:

```text
App (composition root) -> feature modules, Data, Networking, Domain, UI, DesignSystem, Common
<Feature>              -> Domain, UI, DesignSystem, Common (+ platform DI annotations if required)
Data                   -> Domain, Networking
Networking             -> Foundation/platform frameworks only (no Domain, Data, or UI imports)
Domain                 -> platform-standard value types only; no UI, networking, persistence, Data, or third-party framework imports
Common                 -> platform frameworks only; navigation state, localization, extensions, utilities, logging
DesignSystem           -> tokens, themes, assets; no Domain/Data/Networking/Common/feature imports
UI                     -> DesignSystem (+ Common utilities); no Domain/Data/Networking/feature imports
```

If an existing codebase lets Domain import Data models or concrete repositories, treat it as
recorded debt: do not extend it into new modules without a decision record.

## Micro features

A micro feature is one user-visible capability with its own module boundary, state owner, and
tests — usually one to three screens. It owns presentation (`Views/`, `ViewModel/`) and
presentation-only models; shared entities, contracts, use cases, data implementations, tokens,
and reusable UI primitives stay in the shared layer modules. Split a module when the capability
has its own owner, state lifecycle, or test surface — not for every widget.

Good micro feature boundaries:

- `Feed` — paginated list, refresh, loading/empty/error states.
- `Search` — query input, debounce, results, empty/error states.
- `Detail` — single item view from a route parameter, share/deep-link entry.
- `Bookmarks` — saved-items list and remove action.
- `ProfileEdit` — form state, validation, save result.
- `AuthLogin` — credential form, validation, session handoff.

A reusable capability without its own screen (for example a favorite toggle shown in rows and
detail) stays a use case + ViewModel capability instead of becoming an empty screen module. Keep
cross-feature flows (`Feed` → `Detail`) routed by the app layer; features expose destinations,
not calls into another feature's views.

Example tree for one micro feature:

```text
Modules/
  FeatureBookmarks/
    <package manifest>         Swift package manifest or Gradle module build file
    Sources/FeatureBookmarks/
      Views/BookmarksView.swift
      Views/Components/BookmarkRow.swift
      ViewModel/BookmarksViewModel.swift
    Tests/FeatureBookmarksTests/BookmarksViewModelTests.swift
  Domain/Sources/Domain/
    Models/Bookmark.swift
    Contracts/BookmarksRepository.swift
    UseCases/Bookmarks/SyncBookmarksUseCase.swift
  Data/Sources/Data/
    APIs/BookmarksAPI.swift
    DataSources/Remote/BookmarksRemoteDataSource.swift
    DataSources/Local/BookmarksLocalDataSource.swift
    Models/Responses/BookmarkResponse.swift
    Mappers/BookmarkMapper.swift
    Repositories/BookmarksRepositoryImpl.swift
```

Naming convention: presentation module `Feature<Capability>`, ViewModel `<Capability>ViewModel`,
use case `<Verb><Entity>UseCase` (only where a rule or multi-source operation merits one),
repository `<Entity>Repository` (contract in Domain) / `<Entity>RepositoryImpl` (Data), response
`<Entity>Response`, local entity `<Entity>Entity`. Group use cases by capability folder inside
Domain so a slice stays discoverable.

## Layer implementation patterns

### Domain

- Entities are value types (`struct`/`enum`) with no persistence attributes or frame types.
- Define a use case only when an operation has a rule worth naming, combines several repository
  calls, or needs isolated tests; a single repository call does not need a wrapper. When a use
  case is justified, add a protocol only if a boundary needs substitution/testing (for example a
  test double or alternate implementation); otherwise a concrete type is enough. One `execute(...)`
  entry point is sufficient, with repository contracts injected through `init`.
- Use cases return the platform's async/reactive type (Combine publisher or `async throws` on
  iOS; `Flow` or `suspend` on Android). Do not mix two async styles in new code without a stated
  migration boundary.
- Domain models contain no Data/DTO/persistence types and no mapper extensions over Data types;
  mapping from responses/entities to domain models lives in `Data/Mappers`.

### Data

- Model each source as a concrete type, adding a protocol only when a test or swap boundary needs
  substitution: remote calls the injected `NetworkServicing` from the `Networking` module; local
  uses the database/file cache or store.
- Endpoint definitions (`<Feature>API`) and DTO/request/response models live in Data; `Networking`
  stays generic transport with no feature-specific endpoints or DTOs.
- Return typed domain errors from repositories rather than leaking transport, decoder, or
  database error types into features.
- Map response/entity models to domain models in `Data/Mappers` (one mapper type or extension
  set over Data types); keep UI strings and presentation derivations out of Data.

### Feature module

**ViewModel**

- Define a protocol for the ViewModel only when the DI container resolves it by protocol or tests
  replace it; otherwise a concrete type is enough. Keep the implementation free of UI framework
  view types.
- Inject use cases (or smaller services) through `init`. Never construct a repository, data
  source, or API client inside a ViewModel.
- Represent each async operation's state with one state type (`ViewState<T>`-style:
  idle/loading/success/failure/empty) in reactive codebases, exposed as observable state; in
  modern observation use the platform's observable type (`@Observable` on iOS 17+/macOS 14+;
  `StateFlow` on Android; `ObservableObject` on earlier iOS targets) with explicit state fields.
- Start work from explicit intent methods; when input changes, guard against stale results with a
  request generation, query token, or session id instead of letting an older response win.

**View**

- The app/composition root constructs the ViewModel and injects its dependencies through the
  initializer; the feature never resolves from the composition-root container and the view never
  builds its own dependencies.
- Render the ViewModel's state directly (loading, error with retry, empty, content). Keep
  transient presentation-only values (expanded row, focused field) in view-local state.
- Call ViewModel intent methods from user actions; do not put business rules or network calls in
  the view body or modifier closures.
- Use the shared navigation state and destination enum in `Common`; append a destination or
  invoke the navigator instead of constructing destination views inside the feature. The app
  layer maps destinations to concrete views.

### Common, UI, and DesignSystem

- `Common` owns shared navigation state and destination enum, localization helpers, small
  platform extensions, pure utilities, and the structured logging facade — non-visual and
  generic. It imports only platform frameworks, never Domain, Data, Networking, UI, DesignSystem,
  or feature types. It does not own feature state, business rules, or reusable views; if a
  helper needs Domain types it belongs in Domain or the owning feature.
- `DesignSystem` owns the visual language only: semantic tokens (colors, spacing, typography,
  radii), light/dark theme mapping, and shared assets/fonts. It imports only the platform UI
  framework and assets — never Domain, Data, Networking, Common, or feature types. Features use
  semantic tokens (`Color.surfacePrimary`), not raw hex values or ad-hoc spacing numbers.
- `UI` owns reusable, feature-agnostic presentation components built on DesignSystem: generic
  controls, rows, cards, loading/error/empty state views, layout containers, and shared
  modifiers. Components take plain values or closures — never Domain entities, ViewModels, or
  repositories — and own no application state. Previews render from sample inputs.
- Feature-specific rows/composables that bind domain or feature presentation types stay in the
  feature's `Views/Components/`; promote a component to `UI` only after a second feature needs it
  (or it is clearly product-wide). Features must not duplicate tokens, primitives, or state views
  that belong to DesignSystem/UI.

## State, lifecycle, and navigation

- One owner per state scope: a feature model owns its screen state; an app-level model owns
  session, account, and navigation state that outlives a feature.
- Derive what can be derived from owned state instead of storing duplicate copies; screens keep
  presentation-only state, not a second copy of server or repository data, and notifications are
  not a cross-screen state bus.
- Tasks started by a feature belong to that feature and are cancelled when it goes away.
  A `Task` created imperatively still needs explicit ownership.
- UI state mutation stays on the platform's main actor/thread. Values crossing concurrency
  boundaries must be safe to transfer under the platform's concurrency model.
- Navigation is state, not a side effect inside a view body. Deep links validate input and
  destination access before mutating navigation state.
- Account switch or sign-out clears in-memory feature state and cancels its tasks; pending work
  is either committed under the right owner or discarded with an explicit rule.

## Persistence, network, and sync

Define these together, not per screen:

- **Durable write**: what is persisted before the UI reports success, and where.
- **Queue ownership**: who owns queued work, what account it belongs to, and what happens on
  sign-out.
- **Retries**: bounded attempts, stable operation identifiers, idempotent handlers where the
  server may receive a request without the client receiving the response.
- **Conflicts**: choose a rule per field or record (server-wins only where losing local work is
  acceptable). Never let last-write-wins silently discard user edits.
- **Deletion**: tombstones or an explicit delete operation; absence of a record is not always a
  delete.
- **Schema migration**: versioned, forward-only steps with a tested upgrade path and a
  recovery rule for a damaged store that does not destroy the only copy.
- **Offline scope**: state per feature what stays usable, what queues, and what is unavailable.
  Pending work is never labelled remotely confirmed.

Network code distinguishes "request failed", "response unknown", and "server rejected". Only
the last one is a definitive user-visible failure; the middle one needs an idempotent retry or
reconciliation path.

## External providers

Any replaceable dependency — storage, auth, analytics, payments, model or vector service,
message queue, third-party API — sits behind one project-owned interface selected by
configuration in the composition root.

- Implement one working adapter, not speculative ones. State in the decision record which
  providers are actually supported.
- Keep secrets out of the binary and out of logs. Use platform key storage and the approved
  handling path for privileged credentials.
- Do not claim configurability that does not exist; the seam and the implemented adapter are
  the supported surface.

## Composition root and dependency injection

- Register data sources, repositories, use cases, and ViewModels in one composition root using
  the project's DI container (or explicit factories), with explicit lifetimes: data sources,
  repositories, and use cases usually transient/factory; ViewModels scoped to their screen.
- The app entry installs registrations once before the root view renders.
- Views resolve by protocol or receive the dependency from their parent; tests override
  registrations with stubs or construct the ViewModel/use case directly with test doubles.
- Avoid static singletons that bypass DI for new code (network client, store, session). The
  composition root creates any app-wide single instance once with immutable configuration and
  injects it through a protocol; features and data sources never reach a static `.shared`.
  Legacy `.shared` singletons can be wrapped behind a protocol and registered at the composition
  root.

## Testing

Test contracts on both sides of each boundary; avoid asserting private implementation details.

| Area | Default test | Evidence it provides |
|---|---|---|
| Domain rules and value types | Unit tests (platform's current framework for new suites) | Correctness of rules, edge cases, failure branches |
| Repository with persistence | Integration test against a real temporary store | Durable writes, migrations, conflict and deletion behavior |
| Repository with network | Contract test against a stub transport or recorded responses | Decoding, error classification, retry and idempotency handling |
| Feature state owner | Unit test with a test double for repository contracts | State transitions, cancellation, stale-result protection |
| UI | Focused UI or snapshot tests for critical flows | Wiring and visible feedback; not full behavior proof |

- Replace remote/local data sources with stubs through DI overrides or initializer injection;
  drive them with JSON fixtures or in-memory values.
- For reactive streams use a publisher/Flow test helper; for async use expectations or the
  platform's async test support. Control time and scheduling instead of adding sleeps.
- Cover the interrupted path (background, termination, denied permission) as deliberately as the
  happy path. Preserve existing test coverage; do not rewrite suites solely for style.
- A migration or storage-format change is verified from an old-format fixture, not only a
  fresh install.

## Verification and done

- Domain and repository behavior is covered by tests that fail when the invariant breaks.
- The changed flow is exercised in the built app on a simulator, emulator, or device; state
  which destination ran it.
- Simulator results do not prove device performance, background execution, thermal behavior,
  disk migration, or release build configuration.
- Extension targets (widgets, share, watch) reuse the same shared Domain/Data modules where
  possible instead of copying feature models.
- CI runs the declared build and test destination and keeps that destination aligned with the
  project's supported OS versions.
- "Done" is an observable behavior with evidence, not compilation alone.

## Adding a feature (checklist)

1. Create `<Feature>` module package (only when module splitting is justified per "Modules"; a
   single-target app uses a feature folder inside the app target) with a tests target and sibling
   dependencies (`Domain`, `UI`, `DesignSystem`, `Common`; platform DI annotations only if
   required).
2. Add domain entities/value types and, where justified, a use case (protocol only if a swap/test
   boundary needs it).
3. Add repository/data source methods with request/response models and domain mappers; keep
   remote/local concerns in `Data`.
4. Add `<Feature>ViewModel` with an initializer-injected use case set and one explicit state per
   async operation.
5. Build views that render that state, send intents, and navigate through the shared navigator/
   destination enum.
6. Register new data sources, repositories, use cases, and the ViewModel in the composition root
   with deliberate lifetimes.
7. Add stubs/fixtures and tests for the use case and ViewModel success/failure/edge paths.
8. Link the screen from the app's root/router; update extension targets only if they consume the
   same data through shared modules.

## Adoption checklist

Answer these in the project's `AGENTS.md` or a short decision record:

1. Which layers exist today, and where is the composition root?
2. Who owns state for each main flow, and when is it created and cancelled?
3. What work is durable before the UI confirms it, and who owns queued work?
4. What happens on retry, duplicate delivery, and conflict?
5. What is the migration and damaged-store recovery rule?
6. Which providers are behind seams, and which are still hardcoded?
7. What tests protect the contracts, and which commands run them?
8. What is verified on simulator/emulator versus device before release?

## Non-goals and pitfalls

- A protocol, use case, repository, bridge, or conversion layer per type; protocols only at a
  test or swap boundary.
- A module per feature before build time or ownership demands it.
- A global app state object or service locator; singletons reached through `.shared` from
  feature code.
- Views keeping a second copy of server state, or using notifications as a cross-screen state
  bus.
- Widgets/extensions duplicating feature models and ViewModels instead of sharing a Domain/Data
  module.
- Persisted stores without schema migration, account isolation, or a recovery rule for damage.
- Abstraction for an imagined second provider; write the seam, one adapter.
- Replacing the target project's working conventions with this document.

## Decision records

Write a short ADR when a choice is costly to reverse or constrains future changes: storage
engine or schema format, sync and conflict policy, module split across teams, minimum OS
version, external provider boundary, or a shared cross-platform layer. Record context,
alternatives, consequences, and the condition that would reopen the decision.

## Style

Follow the target repository's linter/formatter configuration (SwiftLint/SwiftFormat on iOS,
ktlint/detekt on Android). Where the repository has no formatter policy, the platform skill's
rules apply (`zann-ios` for Swift, `zann-android` for Kotlin/Android); when no platform skill is
installed, follow the repository's own conventions.
