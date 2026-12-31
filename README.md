# Zann

Zann is my personal coding-agent working standard — the set of skills I load every day for coding, reviewing, and architecture work across repositories.

It gives an agent a consistent default for implementation discipline, review, Swift/Apple-platform practice, Kotlin/Android practice, SwiftUI, Swift concurrency, architecture, and product writing when the target repository does not define its own. Repository-specific rules and conventions always take precedence.

## Skills

- `zann-coding` — implement the smallest correct change.
- `zann-review` — two-axis review against a fixed point: Standards (repo rules + smell baseline) and Spec.
- `zann-writing` — product copy and docs in the Apple idiom: voice/tone, UI copy, errors/empty states, documentation, release notes, and review checklist.
- `zann-workflow` — choose the feature, bug-fix, or review loop.
- `zann-ios` — Swift/Apple-platform working standard with its 145-rule style catalog and check scripts.
- `zann-architecture` — architecture working standard with references for MVVM + Clean Architecture, TCA (iOS), MVI + Clean Architecture, networking, and sockets/WebSockets.
- `zann-swiftui` — SwiftUI working standard: state mechanics/environment, composition/layout, navigation, lists/images/performance, animation/accessibility, availability, charts, macOS windowing, documents/WebKit, Liquid Glass, profiling, large displays, and localization.
- `zann-swift-concurrency` — Swift Concurrency working standard: isolation/actors, Sendable boundaries, tasks/cancellation, streams/continuations, testing, and Swift 6 migration.
- `zann-android` — Kotlin/Android working standard: Kotlin style, Compose UI/state, coroutines/Flow, lifecycle/navigation, persistence/background work, accessibility/resources, testing/tooling, security/release, and performance.

## Daily workflow

I keep these skills linked into my agent's skills directory and use them as my default baseline:

1. Start with `zann-coding` and `zann-workflow` to choose the implementation, bug-fix, or review loop.
2. Pull in `zann-ios` for Swift/Apple-platform style and checks, `zann-android` for Kotlin/Android style, Compose, lifecycle, coroutines/Flow, persistence/background, resources/accessibility, testing, security, and performance rules, `zann-swiftui` for SwiftUI technique, `zann-swift-concurrency` for isolation/Sendable/task rules, `zann-architecture` for structure and state-ownership decisions, and `zann-writing` for user-facing copy, docs, and release notes.
3. Finish with `zann-review` on the diff, keeping evidence and verification limits explicit.

Target repository conventions and `zann-architecture` own architecture and state ownership; each platform skill owns its platform technique (`zann-ios`, `zann-android`, `zann-swiftui`, `zann-swift-concurrency`).

## Install

From a target repository:

```bash
/path/to/zann/setup/install.sh
```

Preview the plan, then apply without the prompt:

```bash
/path/to/zann/setup/install.sh --yes
```

Use an explicit target when running from elsewhere:

```bash
/path/to/zann/setup/install.sh \
  --yes \
  --workspace /path/to/project \
  --skills-dir ~/.agents/skills
```

`--skills-dir` defaults to `$AGENT_SKILLS_DIR` when that variable is set, otherwise `~/.agents/skills`.

Prerequisites: `bash` and `python3`; the installer uses `python3` to write the `AGENTS.md` block, and the skill scripts require it too. `skills/zann-ios/scripts/sync-catalog.sh` also needs `curl`, `unzip`, and `diff`.

The installer:

- symlinks every skill directory under `skills/` into the skills directory (by default `~/.agents/skills`);
- adds a marked Zann block to `AGENTS.md` while preserving existing instructions;
- is safe to run repeatedly;
- validates prerequisites and refuses to overwrite real skill directories or files.

## Use

Start Codex, OpenCode, Claude Code, or Pi from the target repository. The runner reads `AGENTS.md` and discovers skills from its configured skills directory.

Pass `--skills-dir` (or set `AGENT_SKILLS_DIR`) to the directory your runner reads. Runner locations differ: for example, Claude Code uses `~/.claude/skills` or a project `.claude/skills`; check your runner's documentation for its exact path. For Hermes, link or copy every skill directory under `skills/` into `~/.hermes/profiles/<name>/skills/`.

Run the style check from the target repository through the installed skill, where `<skills-dir>` is your configured skills directory (`~/.agents/skills` by default):

```bash
bash <skills-dir>/zann-ios/scripts/check-style.sh <files-or-dirs>
```

The skills keep behavior consistent; the runner remains responsible for executing the task.

## Repository layout

```text
skills/                          agent skills (SKILL.md plus references/, rules/, scripts/ where needed)
  zann-coding/                   implementation procedure
  zann-review/                   two-axis standards and spec review procedure
  zann-writing/                  Apple-style product writing reference set
  zann-workflow/                 task-loop selection
  zann-ios/                      145-rule Swift style catalog, checker, and rule index
  zann-architecture/             MVVM, TCA, MVI, networking, and sockets references
  zann-swiftui/                  SwiftUI reference set
  zann-swift-concurrency/        Swift concurrency reference set
  zann-android/                  Kotlin/Android reference set and mechanical style checker
setup/install.sh                 installer and AGENTS.md integration
templates/agent-instructions.md  managed repository instruction block
tests/test_install.sh            installer end-to-end test
docs/maintenance.md              maintenance and verification notes
```

## License

MIT — see [LICENSE](LICENSE).
