## Zann Engineering Contract

Read the target repository's existing instructions first. Then use the Zann skills for coding, review, and workflow guidance.

- Use `zann-coding`, `zann-workflow`, and `zann-review` for implementation, workflow, and review guidance.
- Target repository conventions and `zann-architecture` own architecture and state ownership; `zann-ios` owns Swift style/language rules; `zann-swiftui` owns SwiftUI view, navigation, layout, and availability technique; `zann-swift-concurrency` owns isolation, Sendable, task lifetime, and cancellation semantics; `zann-android` owns Kotlin/Android language, UI, lifecycle, coroutines/Flow, persistence/background, resources/accessibility, testing, security, and performance technique.
- Preserve existing architecture and vocabulary.
- State the gap before changing code.
- Use the smallest correct change.
- Verify with focused tests, relevant build/typecheck, and `git diff --check`.
- Report changed files, evidence, residual risk, and next step.
- Never expose secrets or perform deploy, publish, merge, destructive, or financial actions without approval.
