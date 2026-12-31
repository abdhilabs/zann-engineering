---
name: zann-review
description: Use when reviewing a diff against a fixed point.
---

# Zann Review

Two-axis review of the changes since a fixed point the user supplies:

- **Standards** — does the change follow the repository's documented rules and the judgment-only
  smell baseline? (`references/smell-baseline.md`)
- **Spec** — does the change do what the originating issue/spec asked for?

Run both axes in parallel sub-agents with fresh context so neither sees the other's reasoning, then
aggregate their reports side by side. If the harness has no sub-agent tool, run two independent
sequential passes with only that axis's context.

## 1. Pin the fixed point

Whatever the user named is the fixed point: a commit SHA, branch, tag, `main`, `HEAD~5`. If none was
given, ask which ref to review against; do not guess.

Validate before spawning anything:

```bash
git rev-parse --verify "<fixed-point>^{commit}"
BASE=$(git merge-base "<fixed-point>" HEAD)
test -n "$BASE"
git diff "$BASE"
git ls-files --others --exclude-standard
git log "$BASE..HEAD" --oneline
```

A bad ref or empty merge-base fails visibly. An empty diff (including untracked files) stops here
with "nothing to review"; do not launch sub-agents. Read the contents of untracked files too — the
name list from `git ls-files --others` is not their content. If the working tree contains unrelated
edits, say so and ask whether to stash them or include them.

Skip generated, vendored, lock, and binary files unless the change itself is about them, and state
which paths were skipped. For very large diffs, group findings by file/area, report the
highest-signal findings first, and state what was not read in full.

## 2. Identify the spec source

Look in this order:

1. A spec path or spec text the user passed as an argument.
2. Issue references in commit messages (`#123`, `Closes #45`, GitLab `!67`, etc.) — fetch via the
   repository's tracker workflow/CLI if configured; do not invent issue contents.
3. A spec/PRD file under `docs/`, `specs/`, or `.scratch/` (when the repository uses it) matching
   the branch or feature.
4. Ask the user where the spec is.

If the user says there is no spec, skip the Spec pass and report `no spec available`; never infer
requirements from the implementation.

## 3. Identify the standards sources

Collect every file that documents how code should be written in this repository:

- `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `CODING_STANDARDS.md`, `CONTEXT.md`, `STYLE.md`,
  `STANDARDS.md`, `docs/adr/`, and similar files.
- Repository-specific instructions referenced there, including relevant Zann platform/architecture
  skills when the repository has no rule of its own.
- Formatter/linter configs (`.editorconfig`, SwiftLint/SwiftFormat, ktlint/detekt, ESLint, etc.) to
  note what tooling already enforces — do not re-review what a tool checks.

Repository documents and any Zann platform/architecture skills referenced by the repository are
documented rules (hard or judgment call per their source). The repository's documented rules always
override the smell baseline, and platform rules take precedence over baseline heuristics. Read
`references/smell-baseline.md` and pass its full text to the Standards pass: its smells are
judgment-only heuristics, never hard violations. The baseline is a deliberate subset — do not
extend it from memory during review.

## 4. Spawn both passes in parallel

Send both sub-agent calls together in one turn using the runner's parallel sub-agent/delegation
capability, each with a fresh context, the read-only guard, and the no-delegation guard repeated in
its prompt. Both passes read the untracked file contents, skip generated/vendored/lock/binary files
unless the change is about them (naming skipped paths), and state what they could not read in full.

**Standards prompt** includes:

- The fixed point, both diff commands, untracked file list, and commit list.
- The standards-source file list and the full smell baseline text.
- "Read-only: do not edit files. Do not invoke the review skill again or spawn additional agents;
  perform this review directly."
- Brief: "Read the standards sources, untracked file contents, and the diff. Report per file/hunk:
  (a) violations of a documented rule with the file and rule cited; (b) possible baseline smells
  with the smell name, the quoted hunk, and the suggested fix. Mark documented breaches as hard or
  judgment call per the source; baseline smells are always judgment calls. Skip anything tooling
  enforces. Under 500 words; if findings exceed that, keep the highest-signal findings with
  citations and list the remainder as short file:line bullets."

**Spec prompt** includes:

- The fixed point, both diff commands, untracked file list, commit list, and the spec path or
  fetched spec text.
- "Read-only: do not edit files. Do not invoke the review skill again or spawn additional agents;
  perform this review directly."
- Brief: "Read the spec, untracked file contents, and the diff. Report: (a) requirements missing or
  only partial; (b) behavior not requested (scope creep); (c) requirements that look implemented
  incorrectly. Quote the spec line for every finding. Under 500 words; if findings exceed that,
  keep the highest-signal findings with citations and list the remainder as short file:line
  bullets."

## 5. Aggregate, verify, and report

- Present the two reports under `## Standards` and `## Spec`, verbatim or lightly cleaned. Do not
  merge, rerank, or select a single overall winner: one axis passing must not hide the other failing.
- Every finding must carry a citation (standards file + rule, smell + quoted hunk, or spec line).
  Spot-check citations/hunks before presenting them as facts; if a source cannot be read, mark the
  finding unverified rather than inventing evidence.
- Run the repository's focused tests and relevant full suite when safe, plus `git diff --check` and
  `git status --short`; report commands and real results, separating pre-existing failures from
  regressions. Do not claim checks you could not run.
- End with a one-line summary: finding count per axis and the worst issue within each axis (or
  `no spec available`). Do not pick a winner across axes.
- Report findings first, then residual risk and next step. Keep the review pending until the user
  explicitly asks to apply fixes, publish, merge, or resolve it.

## Before presenting

- [ ] Fixed point validated; diff non-empty; untracked file contents read or explicitly skipped as
      generated/lock/binary with paths named.
- [ ] Each Standards/Spec finding carries a citation (file + rule, smell + hunk, or spec line) and
      citations/hunks were spot-checked.
- [ ] Reports remain separate under `## Standards` and `## Spec`; no merged ranking or single winner.
- [ ] Tests/lint/`git diff --check`/`git status --short` run where safe; unrun or unverified checks
      stated explicitly.
- [ ] Missing spec reported as `no spec available`, not inferred requirements.

## Why two axes

A change can pass one axis and fail the other:

- Code that follows every standard but implements the wrong thing → **Standards pass, Spec fail.**
- Code that does exactly what the issue asked but breaks repository conventions → **Spec pass,
  Standards fail.**

Separating the reports lets the user see both failures instead of a blended verdict.

## Working rules

- Fixed point comes from the user; never guess it and never start on a bad ref/empty diff.
- Repository standards override the smell baseline; smells are always labeled judgment calls.
- Missing spec means `no spec available`, not requirements invented from the diff.
- Sub-agent findings are hypotheses until citations are checked; no fabricated test, build, or
  spec results.
- Do not chase a clean verdict by rerunning in a loop: each fix adds new code and the smell half is
  judgment-based, so passes do not converge. Act on findings backed by a rule, quoted hunk, or spec
  line, then stop; when asked to re-review an applied fix, scope that pass to the changed hunks.
- Prefer reviewing in a fresh session; the authoring session carries the assumptions that shaped
  the diff and tends to confirm them.
- Review is read-only unless the user explicitly asks to apply fixes.
