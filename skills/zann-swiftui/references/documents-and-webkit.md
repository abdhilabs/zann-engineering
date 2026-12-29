# Documents and WebKit integration

## Document-based apps

- Document apps read/write user files through document types (`FileDocument`/`ReferenceFileDocument`
  patterns). Any newer `Document` protocol APIs require newer SDK/deployment support: verify
  availability at compile time and gate with fallbacks; record the pattern choice for the minimum OS.
- All file I/O belongs off the main actor with progress/cancellation; report read/write errors with
  recovery options. Never silently overwrite or truncate a file on failure.
- Handle autosave/conflict behavior explicitly: coordinate external file changes, version conflicts,
  and undo support. Preserve edits on interruption; write atomically where possible.
- Use file importer/exporter for user-selected files; handle security-scoped URLs correctly and
  release access when done. Validate type/size before loading.

## UIKit interop

- Wrap UIKit views/controllers with `UIViewRepresentable`/`UIViewControllerRepresentable`; let the
  coordinator own delegates/callbacks and inject dependencies instead of reading globals.
- When a UIKit controller comes from a factory handle, retain the handle in the Coordinator and
  call its teardown from `dismantleUIViewController`. Treat identity-defining inputs (page ids,
  configuration) as fixed for that representable's lifetime and refresh only callbacks in
  `updateUIViewController`; changing an identity input needs a new SwiftUI identity, not in-place
  mutation.
- Implement `updateUIView`/`updateUIViewController` narrowly (diff before mutating) to avoid loops
  or reloading on unrelated state changes; cancel tasks/observers on dismantle where available.
- Prefer SwiftUI when it meets the interaction, accessibility, and performance needs; choose UIKit
  for a control/interaction SwiftUI does not cover well or when embedding existing UIKit screens.
  Preserve Dynamic Type, focus, and VoiceOver behavior across the bridge.

## WebKit in SwiftUI

- Wrap `WKWebView` in `UIViewRepresentable`/`NSViewRepresentable` with a coordinator owning
  `WKNavigationDelegate`/`WKUIDelegate` and script message handlers.
- Restrict navigation to allowed origins/schemes; validate every message/URL crossing the bridge.
  Do not inject credentials, tokens, or private data into web content; keep cookies/auth handling
  explicit and testable.
- Treat web content as an independent failure surface: handle load failures, TLS/auth challenges,
  JavaScript errors, and web content process termination with retry/fallback UI.
- Avoid recreating the web view on unrelated SwiftUI state changes; separate identity and update
  logic so scrolling/state updates don't reload content unexpectedly.
- Test on device with real network conditions and accessibility settings; simulator behavior may
  differ for cookies, certificates, and process termination.
