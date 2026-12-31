---
name: zann-writing
description: Use when writing or editing product copy and docs.
---

# Zann Writing

Router for clear, human, Apple-style product writing: interface copy, errors, empty states,
onboarding, permissions, settings, documentation, release notes, and support content.

Target repository voice, terminology, and product truth win. When a project has no writing
standard, use this skill's defaults. This skill adapts Apple-style interface-writing principles
(voice/tone, clarity, action-oriented labels, localizable plain language); it does not copy Apple
marketing copy or claim features the product does not have.

## Workflow

1. Read the project's voice/tone notes, glossary/term list, capitalization convention per UI element
   type, localization constraints, and any existing copy for the same flow.
2. Identify the reader, their context/urgency, the device/input method, and the action you want
   them to take next.
3. Read only the task-routed reference below; rewrite or write against its rules and examples.
4. Check consistency with neighboring screens/docs, character limits, accessibility labels,
   localization expansion/RTL, and product truth.
5. Run the relevant copy checks and report what was verified; state anything unverified (device
   truncation, localization, VoiceOver pronunciation, legal/product sign-off).

## Route by task

Read the listed reference(s) before writing or reviewing that topic:

| Task | Reference |
| --- | --- |
| Voice, tone, capitalization, pronouns, punctuation, inclusive/localizable wording | `references/voice-and-tone.md` |
| Buttons, links, alerts, errors, empty/loading states, permissions, onboarding, settings, fields | `references/ui-copy.md` |
| Documentation, help/support, release notes, App Store copy, marketing vs product text | `references/docs-and-release.md` |
| Copy review pass, do/don't examples, accessibility/localization/truth checks | `references/review-checklist.md` |

## Non-negotiable rules

- Clear beats clever. Use plain words, short sentences, active voice, and fewer words when meaning
  survives; read it aloud and remove jargon, filler, and repeated context.
- Keep one app voice, but match tone to the moment: calm/direct for errors or destructive actions,
  warm/celebratory for success, neutral for settings/docs.
- Choose sentence case or title case per UI element type from the project style and apply it
  consistently; do not mix conventions in the same flow.
- Labels for buttons and links are verbs or descriptive phrases (`Send`, `Add to Library`, `Learn
  more about privacy`), never vague/cute labels or `Click here`.
- Match device language: `tap` on touch devices, `click` on pointer devices, `press` for hardware
  buttons/remote controls; never tell someone to use a gesture their device does not have.
- Avoid `we` when it hides who is responsible; prefer `Unable to load content` over `We're having
  trouble...`. Use possessives (`your`, `my`) sparingly and consistently; `Favorites` usually beats
  `Your Favorites`.
- Errors: place the message near the problem, state what happened, avoid blame/interjections
  (`Oops`, `Uh-oh`), and say exactly how to fix it (`Choose a password with at least 8 characters`,
  not `Invalid password`). Do not expose raw codes, stack traces, or implementation jargon.
- Empty states guide the next action (and offer a button/link when possible); loading/progress
  messages are truthful about whether work is pending, failed, or confirmed.
- Permission requests explain the benefit in the user's terms before the system prompt and provide
  a useful path after denial; never request a bundle of permissions with no context.
- Destructive actions state the consequence and irreversible part in the action label/confirmation;
  do not rely on color, icon, or position alone.
- Settings labels describe what the control does when on (the off state is inferred); text fields
  have clear labels plus hint/example text where formatting matters, with errors next to the field.
- Write inclusive, localizable text: no idioms, slang, gendered roles, or unexplained abbreviations;
  avoid concatenating translated fragments; leave room for longer translations and right-to-left
  layouts; localize dates, numbers, units, and names.
- Documentation and release notes describe shipped behavior in the reader's terms; do not invent
  features, metrics, guarantees, availability, or legal claims. Mark drafts and unverified claims.

## Before reporting done

- [ ] Copy matches the project's voice, terminology, capitalization, and product truth.
- [ ] Primary action/label, error/empty/loading, permission, and destructive paths reviewed where
      touched; messages tell the reader what happened and what to do next.
- [ ] Accessibility labels/hints and localization constraints checked (or marked unverified).
- [ ] Character/layout limits and longer-translation/RTL risks checked or stated as unverified.
