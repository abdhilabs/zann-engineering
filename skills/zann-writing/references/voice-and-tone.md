# Voice, tone, and style

Apple-style product writing is plain, specific, and human. It sounds like a thoughtful person
helping someone finish a task — not marketing copy, not a system log, not a robot.

## Voice and tone

- **Voice is constant; tone moves with context.** Define the app's voice from its audience and
  values (trustworthy for banking, playful for a game, calm for health). Keep that voice across
  screens, help, notifications, and store copy.
- **Tone matches what the person is doing.** Errors and destructive confirmations are direct and
  serious. Success and milestone messages can be warm. Routine settings/help stay neutral and
  efficient. Do not use playful tone for a failed payment or data loss.
- **Write for the reader, not about the system.** Name the action or outcome the person cares
  about. Prefer `Unable to save your changes` over `Transaction rollback failed (code 500)`.
- **Keep a shared term list.** Decide the word for each core concept (for example `workspace` vs
  `team`) and reuse it in UI, help, release notes, and support; synonyms create doubt. Update the
  list when a feature introduces a new concept.

## Clarity and structure

- Use short sentences and concrete verbs. One idea per sentence; one main action per screen/alert.
- Put the important information first. In an alert/empty state, lead with the outcome or problem,
  then the next step.
- Cut words that do not change meaning (`in order to`, `please note that`, repeated labels), but do
  not remove necessary context, consequences, or recovery steps.
- Prefer everyday words over jargon and internal names: `sign in` over `authenticate`, `storage is
  full` over `ENOSPC`. If a technical term is unavoidable, explain it once in plain language.
- Read the copy aloud. If it sounds like a legal notice, a ticket title, or a robot, rewrite it.

## Capitalization, punctuation, and grammar

- Pick a capitalization convention per element type and document it in the project style:
  sentence case is usually friendlier and easier to scan; title case reads more formal. Apply the
  chosen convention consistently across buttons, titles, labels, alerts, settings, and docs.
- Use the project's punctuation rules consistently. In sentence-case labels/headings, do not add
  periods to fragments; complete sentences in alerts/errors may end with punctuation if the project
  style does.
- Use active voice with a clear actor when it matters (`Choose a password`, not `A password must be
  chosen`). Passive voice is fine when the actor is unknown or irrelevant.
- Avoid `we`/`our` when it obscures who acts or sounds like an apology; prefer neutral outcomes
  (`Unable to load content`). Use `I`/`my` or `you`/`your` according to one consistent perspective;
  do not switch between them mid-flow.
- Use possessives sparingly: `Favorites` is shorter and cleaner than `Your Favorites`.
- Avoid exclamation panels, all caps, and interjections in errors (`Oops`, `Uh-oh`) — they can feel
  dismissive when something went wrong.
- Use numerals for values/actions where scannable, spell out when the project style requires; match
  the locale's number, date, time, and unit conventions rather than hardcoding US formats.

## Inclusive and localizable language

- Prefer neutral, person-first wording and avoid gendered job titles, idioms, slang, puns, and
  culture-specific references that do not translate cleanly.
- Do not build sentences by concatenating translated fragments. Use full strings with named
  placeholders and plural rules; keep placeholder meaning clear to translators.
- Leave expansion room (German/French can be materially longer) and support right-to-left
  mirroring; avoid text baked into images.
- Do not use color, shape, or icon alone to convey meaning; the words must still make sense with
  images disabled or read by a screen reader.
- Device wording: `tap` on iPhone/iPad/Apple Watch/visionOS touch surfaces, `click` on Mac pointer
  input, `press` for hardware buttons/remote controls, and `select` when the input method may
  vary. Do not describe a gesture a device does not support.

## Tone examples

Snippets are illustrative product copy and support English-language examples only.

```text
WRONG: Oops! Something went wrong. Please try again later. (Error 5001)
RIGHT: Unable to load your library. Check your connection and try again.

WRONG: We couldn't save that! Let's do it again!
RIGHT: Couldn't save changes. Check your connection and try again.

WRONG: Click the + button to add a new item.
RIGHT (iPhone): Tap Add to create a new item.
RIGHT (Mac): Click Add to create a new item.
```
