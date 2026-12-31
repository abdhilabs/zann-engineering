---
name: zann-workflow
description: Use when starting a coding task.
---

# Zann Workflow

## Feature

Follow `zann-coding`: understand context, inspect boundaries, state the gap, implement the smallest
correct change, verify, and report changed files, evidence, residual risk, and next step.

## Bug fix

Reproduce the symptom, state the root-cause hypothesis, add a regression test, apply the smallest
correct fix, and rerun broader verification. Report changed files, evidence, residual risk, and next
step.

## Proposal document

Start from the requested base branch (default `develop` when directed) and create a dedicated docs
branch. Draft the proposal in English under `docs/proposals/` with the contract, iOS/Android
implementation where applicable, compatibility and rollout, edge cases, and verification limits.
Ask `@scribe` for a read-only review (save the review under the handover directory), fix every
blocking/high finding, and re-review until it returns PASS before committing and pushing.

Keep the contract and examples as small as the requirement allows: omit a `Non-goals` section
unless requested (state exclusions inline where they affect behavior), use the application's
canonical mechanism in examples (for example localization keys rather than new-client-only raw
text), and remove speculative option grammar (positional arguments, format objects) when the user
asks to simplify. Reconcile proposal wording with the final implementation (context source,
marker mechanism, token grammar) before the final push.

Iterative edits belong in the proposal/implementation commits, not a trail of tiny commits: when
the user asks to fix commit history, squash proposal revisions into one docs commit and code,
tests, and samples into one implementation commit from the base branch, then force-push with
`--force-with-lease` only after explicit instruction.

## Review

Follow `zann-review` for the two-axis Standards/Spec review contract and its fixed-point and
verification rules; keep findings separate and pending until the user asks to apply fixes or
publish.

Use the target repository's conventions before these defaults.
