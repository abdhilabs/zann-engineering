---
name: zann-coding
description: Use when implementing or changing code.
---

# Zann Coding

1. Read repository instructions and relevant project context.
2. Inspect existing code and equivalent abstractions.
3. State the exact gap the change closes.
4. Preserve existing architecture and vocabulary.
5. Implement the smallest correct change.
6. Run focused verification, then the relevant build or full suite.
7. Run `git diff --check` and report changed files, evidence, residual risk, and next step.
8. Commit follow-up changes as a new commit. Never amend an existing commit; force-push or history rewrite only when the user explicitly asks for it.

Do not invent protocols, layers, bridges, conversions, APIs, or test results.
