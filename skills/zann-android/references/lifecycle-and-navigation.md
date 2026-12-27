# Lifecycle, process death, navigation, and permissions

Android can recreate or kill the process at any time. State ownership must match that reality:
configuration changes recreate the UI, process death destroys everything in memory, and deep links
may arrive during cold start.

## ViewModel and saved state

- A `ViewModel` survives configuration changes (rotation, locale, theme) but not process death. Keep
  UI state in the ViewModel; keep only small restorable values in `SavedStateHandle` (selected id,
  draft text, filter, route state).
- Large data is re-fetched from the repository/store after process death; never put large blobs or
  full models into `SavedStateHandle` or `rememberSaveable`. Persist durable drafts in the data
  layer when the product promises recovery.
- Do not store `Activity`/`View`/`Context` references in a ViewModel or singleton. If an
  application-scoped dependency truly needs `Context`, obtain `applicationContext` through DI at the
  composition root; never reach into an Activity from a repository.
- ViewModel factories/`viewModel()` must receive dependencies from DI/composition root. Avoid
  constructing repositories directly in `init` without an injectable path for tests.

## Compose and lifecycle

- Collect UI state with `collectAsStateWithLifecycle` at the screen root; for custom observers use
  `LifecycleEventObserver`/`repeatOnLifecycle` and remove observers in `onDispose`.
- `LaunchedEffect` is tied to composition/keys and cancels on key change or disposal; use it for
  load-on-appear and combine with ViewModel state rather than starting duplicate network calls on
  every recomposition.
- `DisposableEffect` cleans up listeners, callbacks, and camera/location resources. Never register a
  listener without removing it on dispose.
- Permission launchers and activity results belong to composable/Activity lifecycle owners;
  do not store launcher callbacks in a ViewModel that outlives the UI.
- Handle configuration changes (font scale, dark mode, locale, multi-window size) by recomputing
  layout/resources from state; restore scroll/selection with `rememberSaveable` where needed.

## Navigation and deep links

- Use the repository's navigation solution and version (verify type-safe routes/arguments against
  the navigation library version). Keep route arguments small ids/values; obtain destination
  dependencies from DI/owner.
- Keep navigation controllers/back stack at the UI/app layer, not inside domain/repository code.
- One-shot navigation/snackbar events must survive recomposition and configuration changes: model
  them as state or consumed messages (or the repository's established event pattern), not as a
  zero-replay `SharedFlow` that may have no active collector when the event fires.
- Deep links/intents are untrusted input: parse, allow-list, and validate ids/paths before mutating
  navigation state; check authentication/authorization before revealing protected destinations.
- Handle back explicitly: use `BackHandler`/`OnBackPressedDispatcher` with the correct lifecycle
  owner, keep back decisions out of ViewModels, and verify nested navigation/cancel flows against
  the project's activity/compose versions. Support predictive back only where the target SDK and
  navigation stack do; test back/gesture behavior rather than assuming.
- Define behavior for links arriving cold, during login, or inside an existing flow (replace,
  append, or reset the back stack) and test restoration after process death. Persist only what is
  needed to restore; avoid keeping tokens/sensitive query values in saved state.

## Permissions

- Request runtime permissions near the action that explains their purpose, after checking whether
  the permission is already granted. Do not request a bundle of permissions at app launch.
- Treat denial as a first-class path: explain the fallback, allow retry when the platform permits
  re-requesting, and direct to settings for permanent denial. Check API-level behavior and manifest
  declarations for the module's `targetSdk`; background location, notifications, media, and exact
  alarm permissions have version-specific rules.
- Handle permission revocation while the app is running; re-check before using the capability and
  never crash on a denied/revoked permission.

```kotlin
// WRONG: state lost on process death, Activity context captured, unvalidated deep link
class DetailViewModel(activity: Activity) : ViewModel() {
    val activityContext = activity
    var selectedId: Long? = null
    fun open(link: Uri) { selectedId = link.getQueryParameter("id")?.toLong() ?: 0 }
}

// RIGHT: small saved state, app-scoped dependency, auth + allow-list validation
class DetailViewModel(
    savedStateHandle: SavedStateHandle,
    private val repository: DetailRepository,
) : ViewModel() {
    val selectedId: StateFlow<Long?> = savedStateHandle.getStateFlow("selectedId", null)

    fun open(link: Uri, session: Session) {
        if (!session.isAuthorized) return // queue the route or show login, then retry
        if (link.host?.lowercase() !in allowedHosts) return
        if (link.pathSegments.firstOrNull() != "detail") return
        val id = link.getQueryParameter("id")?.toLongOrNull() ?: return
        if (id > 0) savedStateHandle["selectedId"] = id
    }

    private companion object {
        val allowedHosts = setOf("app.example.com")
    }
}
```

`DetailRepository`, `DetailViewModel`, `Session`, and `allowedHosts` are illustrative; use the
project's navigation/DI libraries, authenticated route policy, and validation rules.
