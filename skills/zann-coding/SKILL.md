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
6. Run focused verification, then the relevant build or full suite. If the native toolchain is unavailable here, run the closest real check (for example a Swift `-parse` check on a build guest), and state exactly which build/tests were not run rather than implying success.
7. Run `git diff --check` and report changed files, evidence, residual risk, and next step.
8. Commit follow-up changes as a new commit. Never amend an existing commit; force-push or history rewrite only when the user explicitly asks for it. Write the commit message as a plain technical statement about the code area and change; never name an external reviewer, agent, or helper persona in it. When unrelated edits already exist in the working tree, stage only the files that belong to this change. Before committing or pushing, inspect `git status --short` and `git diff`; if the tree contains unrelated edits, name their files and scope in the report (or ask whether to include them) instead of folding unexplained edits into a generic commit.

## Documentation and naming

- Name a change by its concept: a code reorganization is a **refactor** or **scoping** change; reserve "migration" for persisted schema or data changes.
- Keep one concept document per capability. Put platform mappings and related implementation notes in sections of that document unless the user asks for a separate file; when reorganizing docs, update titles and cross-references together.
- Mark proposed API shapes, POC bridges, and unexecuted checks explicitly; do not present unverified builds or tests as results.

Do not invent protocols, layers, bridges, conversions, APIs, or test results.
