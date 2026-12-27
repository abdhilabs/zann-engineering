# Security and release readiness

Security comes from the architecture, manifest, build configuration, and logging discipline — not
only a permission prompt. Keep secrets out of the app and validate everything external.

## Secrets, storage, and logging

- Never embed API secrets, admin keys, signing secrets, or privileged credentials in APK/AAB
  resources, `BuildConfig`, assets, or source. The installed APK is not a safe place for a privileged
  secret; secrets belong on a backend or in platform keystore-protected storage for user/device
  credentials.
- Use the platform keystore/secure storage solution selected by the app for tokens; do not store
  tokens in plain SharedPreferences/DataStore/DB or logs. Keep sensitive content out of crash/
  analytics payloads and `Logcat`; release builds must not log payloads/tokens/identifiers.
- Decide backup policy deliberately (`android:allowBackup` and data-extraction rules for the target
  API): exclude sensitive/account data and caches; test restore behavior. Device storage is not
  inherently private.

## Components, intents, and network

- Declare `android:exported` explicitly for every activity/service/receiver/provider; export only
  components that must receive external intents. Protect internal components with permissions where
  appropriate. Validate all intent/deep-link data (ids, URLs, tokens) against an allow-list before
  acting.
- Use immutable `PendingIntent` flags (`FLAG_IMMUTABLE`/appropriate mutability) and explicit
  intents/clip data; avoid implicit broadcast leaks. Validate WebView URLs/config if the app uses
  WebView, keep JavaScript/file-access restricted, and never expose privileged JS bridges to
  untrusted content.
- Release builds must not allow cleartext HTTP traffic; use the network security configuration /
  explicit HTTPS endpoints, certificate policy, and timeouts. Verify auth token refresh is
  single-flight and never logs tokens; sign-out/account switch clears user-owned caches/queues.

## Permissions and privacy

- Request the minimum permissions needed for the feature, near the action that explains them, with
  denial/revocation handling. Declare background location, media, notification, exact alarm, and
  foreground-service types only when the product justifies them; verify target-SDK restrictions.
- Collect and retain only what the feature needs; document retention/deletion and honor delete/
  sign-out requests in local storage. Do not send identifiers/telemetry without consent/obligation
  policies.

## Build, R8, and release verification

- Verify release configuration separately from debug: minify/shrink resources/R8, ProGuard keep rules
  for reflection/serialization (especially DTO/entity models), signing config supplied outside the
  repo, versionCode/versionName scheme, and flavor/build-type behavior. Test a release build's
  startup/API path; debug-only assumptions hide R8/usesCleartextTraffic/backup issues.
- Store submission, signing, Play policy, privacy declarations, and staged rollout are release
  steps; a green local build or emulator run is not store acceptance. A staged rollout limits
  exposure only when someone monitors crash/ANR signals and can halt or roll forward.
- Document the exact verification scope in the handoff (unit/lint/release/emulator/device) and leave
  unverified store/device checks explicit.

```kotlin
// WRONG: API secret in BuildConfig, exported internal receiver, token in logs
android {
    buildConfigField("String", "API_KEY", "\"sk_live_example\"")
}
// AndroidManifest.xml: <receiver android:name=".SyncReceiver" android:exported="true" />
Log.d("Auth", "token=$token")

// RIGHT: only non-secret endpoints/base URLs vary by flavor, explicit component export,
// redacted logging that never records tokens/PII or request bodies in release
// AndroidManifest.xml: <receiver android:name=".SyncReceiver" android:exported="false" />
```

`SyncReceiver`, `API_KEY`, and `token` above are illustrative app-owned manifest/build/log values;
secrets belong server-side or in platform-protected storage, never in the build artifact.
