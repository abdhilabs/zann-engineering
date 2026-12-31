# Zann skills maintenance

## zann-ios rule catalog

`skills/zann-ios/rules/` mirrors the published Airbnb Swift rule archive; the archive URL lives in `skills/zann-ios/scripts/sync-catalog.sh`. Keep the mirror and `skills/zann-ios/SKILL.md` in step.

- Re-sync the mirror:

```bash
bash skills/zann-ios/scripts/sync-catalog.sh
```

  Downloads the archive into a temporary directory and diffs it against `rules/`. Exit 0 means the
  mirror is current. If upstream changed, replace the whole `rules/` directory (delete rule files
  removed or renamed upstream, copy every fresh file), update the rule count in `README.md` when it
  changed, and re-run the reference check below.
- Generate and check the rule topic index after changing `rules/`:

```bash
python3 skills/zann-ios/scripts/build-rule-index.py
python3 skills/zann-ios/scripts/build-rule-index.py --check
```

  `references/rule-index.md` is generated; do not edit it by hand. The installer test runs `--check`.
  The generator annotates rules with Zann house overrides (`references/house-rules.md`); change the
  override map in `build-rule-index.py` when a house rule overrides a mirrored rule.

- Check SKILL.md rule ids:

```bash
python3 skills/zann-ios/scripts/check-skill-refs.py
```

  Exits 1 when a bracketed rule id has no matching `rules/<id>.md`. It also lists the catalog rules
  that no bracketed id in `SKILL.md` cites. A bracketed id in the skill text is a contract with the
  rules directory and must always resolve.
- Rule files are mirrored verbatim, including upstream filename typos (for example
  `single-propery-per-line.md`). Do not correct them locally.
- Read a rule file before summarizing it. A summary written from the id alone invents content:
  [`redundant-environment-key-implementation`] is about the `@Entry` macro,
  [`avoid-redundant-closures`] is about single-expression closures that are called immediately,
  [`redundant-viewbuilder`] is about dropping `@ContentBuilder`, and [`prefer-swift-string-api`] is
  specifically `replacing(_:with:)`.
- When a patch replaces a block of bullets, re-read the block afterwards and confirm every bullet in
  the old text is still represented. The swap is literal — a line the replacement omits vanishes with
  no error.
- Attribution: the Airbnb guide is named; the other merged upstream Swift style guide stays unnamed
  everywhere in the repository — `SKILL.md`, script docstrings, comments. To enforce it without
  spelling the name in the repository, run the installer test (opt-in) with the name in an
  environment variable: `ZANN_BANNED_NAME='<name>' bash tests/test_install.sh`; it fails if that
  string appears in any repository file outside `.git`. Mirrored `rules/` files stay verbatim: if
  the scan flags a mirrored rule, report it rather than rewriting that rule locally, or record an
  explicit exception. The check is opt-in because the repository does not store the name; run it
  in any CI/release checklist where the environment can supply it.

## SwiftUI and concurrency reference skills

`skills/zann-swiftui/` and `skills/zann-swift-concurrency/` contain compact `SKILL.md` summaries
(task routing plus non-negotiable rules) and focused `references/*.md` topic files.

The installer iterates every `skills/*/` directory and requires `SKILL.md`; do not hard-code skill
names there. The test checks frontmatter, name tokens, and references dynamically for every skill,
but a few fixture assertions still target concrete `zann-ios`/`zann-architecture` content and need
updating when those files change.

When adding or removing a `skills/*/` directory, update the skill bullets (and Use routing text, if
applicable) in `README.md` and the installed template; the installer test fails if a skill name
token is absent from `README.md` or `templates/agent-instructions.md`. Keep each `SKILL.md` linked
to every `references/*.md` file; the installer test checks that every reference is mentioned in its
skill's `SKILL.md`, every mentioned reference exists, and reference-to-reference links resolve. The
installer test scans raw text of reference files and treats any bare `*.md` token as a reference
cross-link; only `SKILL.md`, `README.md`, `AGENTS.md`, and `references/...` paths are exempt. Do
not mention other `.md` filenames in reference files, even inside code spans; keep real cross-links
as `references/...` paths.

The platform skills (`zann-ios`, `zann-android`, `zann-swiftui`, `zann-swift-concurrency`) each
state their own scope and defer architecture/state ownership to `zann-architecture` and target
repository conventions. `tests/test_install.sh` checks each self-scope statement and the shared
architecture clause, so platform skills do not need to repeat one cross-platform ownership
sentence. Structural tests do not judge semantic consistency; review skill/reference prose manually
against these rules during maintenance.

## Android reference skill

`skills/zann-android/` is a router with focused `references/*.md` files covering Kotlin style,
Compose UI and state, coroutines/Flow, lifecycle/navigation, persistence/background work,
resources/accessibility, testing/tooling, security/release, and performance. It also has a
mechanical Kotlin style checker (`scripts/check-style.sh`) for width/tab/whitespace/EOF checks and
the same router/reference/self-scope checks as the other reference skills.

`skills/zann-review/` is a process skill; structural tests check its frontmatter and reference
links, not its prose behavior. Review the two-axis contract manually when changing it.

`skills/zann-ios/references/api-design.md` is hand-maintained; keep its boundaries deliberate:
it owns declaration-level API shape and annotations, `zann-swiftui` owns OS/feature availability
gating technique, and `zann-swift-concurrency` owns isolation/cancellation semantics. Update all
three when a boundary moves, and review prose manually since tests only check structure/links.

## Verification

Run the installer test after changing the installer, the instruction template, or skill layout:

```bash
bash tests/test_install.sh
```

The test also validates skill frontmatter (name matches directory, `Use ...` description ≤60
characters), skill-name tokens in README/template, bidirectional router/reference coverage,
reference cross-links, canonical precedence sentence parity, and installed `AGENTS.md` block parity
with `templates/agent-instructions.md`.

When handing changes over for review, show `git diff` and state what was verified and what was not.
