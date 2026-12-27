---
name: zann-review
description: Use when reviewing a change or diff.
---

# Zann Review

1. Inspect the diff and identify the user-visible change.
2. Map changed files to the gap they close.
3. Check architecture, duplicate abstractions, and existing conventions.
4. Run focused tests and the relevant full suite.
5. Run `git diff --check` and inspect status.
6. Report findings first, then residual risk and next step.

Keep review pending until the user explicitly asks to publish, merge, or resolve it.
