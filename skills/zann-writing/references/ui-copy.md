# UI copy patterns

UI copy is functional writing. Every string should help someone understand the current state or
take the next step. Use the project's tone and terminology; examples here are illustrative.

## Buttons, links, and navigation labels

- Use a verb or verb phrase that names the outcome: `Send`, `Save Changes`, `Add to Library`,
  `Start Free Trial`, `Allow Notifications`.
- Avoid vague or cute labels (`Let's do it!`, `Go`, `OK` when a specific action fits) and avoid
  `Click here`; link text should make sense out of context for screen readers and scanning
  (`Learn more about privacy`).
- Keep destructive labels explicit:`Delete 3 Items`, `Discard Draft`; pair with a confirmation
  dialog when the action is irreversible or high-impact.
- Use short, scannable titles; secondary text explains consequences/details instead of stuffing
  everything into the button label.

## Alerts, confirmations, and destructive actions

- Alert title states the situation briefly and specifically (avoid `Error`, `Warning`, or raw
  codes as the only title). Body explains the consequence and available choices.
- Buttons use concrete action labels (`Delete`, `Keep`, `Allow Once`, `Not Now`) rather than
  `Yes`/`No`; put the safe/cancel choice first on touch and make the destructive choice visually
  distinct but still accessible.
- Confirm irreversible actions with what will be lost/charged and whether it can be undone; do not
  rely on a generic `Are you sure?`.
- Success messages confirm what actually happened (`Invitation sent`) — do not claim delivery or
  payment confirmation the system has not observed.

## Errors, validation, and recovery

- Put the message next to the field/problem when possible; move focus/label context to it.
- State what happened and the fix: `Choose a password with at least 8 characters` beats
  `Invalid password`; `That email isn't registered. Check the spelling or create an account.`
- Avoid blame (`You entered an invalid date`) and interjections (`Oops!`); do not expose error
  codes, stack traces, or internal service names. If a code is required for support, put it in
  secondary/collapsible detail, not the headline.
- For failures people cannot fix, offer a useful next step (`Try again`, `Contact Support`,
  `Open Settings`) and preserve their work when possible.
- Validation hints belong before submission or beside the field; don't wait until the end of a
  form to reveal a simple format rule.

## Empty, loading, and progress states

- Empty states: say what is empty, why it is useful to fill, and give one clear action button/link.
  Example: `No projects yet` / `Create a project to organize your work.` / `New Project`.
- Do not put critical information only in an empty state; empty states are temporary and can
  disappear when content arrives.
- Loading copy is truthful: `Loading…` or progress context, not fake percentages; keep layout
  stable so content does not jump. For long work, say what is happening and whether it continues
  after leaving the screen.
- Partial/queued/offline states say what is pending and when it will sync; never label unconfirmed
  local work as saved remotely.

## Permissions, onboarding, and privacy

- Explain the benefit in the person's terms before showing a system permission prompt (`Allow
  notifications to get reminders when a task is due`), tied to the action that triggers it. Do not
  ask for unrelated permissions at launch.
- Handle denial: show the fallback you can offer and, when the platform allows, explain how to
  change it in Settings.
- Onboarding should focus on the first useful action, not a feature tour; skip it for returning
  users and keep copy short enough for small screens and large text.
- Privacy/permission strings must accurately describe what data is used and why; avoid vague
  reassurance or claims that cannot be verified.

## Settings and text fields

- Settings labels are short nouns/verbs that match how people think about the feature (`Sync over
  Cellular`, `Show Notifications`). The description explains what happens when the setting is on;
  the off state is inferred unless an exception matters.
- If a setting lives somewhere hard to find, link/button directly to it rather than describing
  its location in prose.
- Text fields: clear label, hint/placeholder that shows format (`name@example.com`) rather than
  repeating the label; validate inline and keep text entry comfortable with large fonts/keyboards.
- Do not use placeholder text as the only label; it disappears after typing and can confuse
  assistive technology.

## Notifications and time-sensitive messages

- Notifications interrupt; use them only for time-sensitive, important information, and make the
  reason clear in the title/body. Do not send marketing content through transactional
  notifications.
- Match urgency: critical issues state the problem and action; reminders include the task/time and
  can be acted on from the notification where appropriate.
- Respect notification permission and quiet hours; do not request permission at first launch with
  no context.

## Accessibility and localization for UI strings

- Every image/icon that conveys meaning needs a localized label; decorative images are hidden from
  assistive technology. Button/icon-only controls need accessible labels beyond the glyph.
- Screen-reader labels should read naturally: avoid punctuation-only labels, raw identifiers, and
  cryptic abbreviations. Ensure focus/reading order matches visual order.
- Keep strings resource-backed and plural/locale-aware; avoid hardcoded concatenation, date formats,
  currency symbols, and left/right references. Design for long translations, large Dynamic Type,
  and RTL mirroring.
