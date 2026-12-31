# Copy review checklist and examples

Use this before shipping copy or reviewing someone else's strings. Review in context: the same
sentence can be clear on a full screen and wrong in an alert or notification.

## Review pass

1. **Context**: Who reads this, on what device, in what state (first run, error, waiting, success),
   and what should they do next? Does the copy answer that?
2. **Voice/tone**: Does it match the project's voice and the moment's seriousness? Cut jokes,
   interjections, and all-caps in errors/destructive moments.
3. **Clarity**: Can a distracted person understand it on first read? Replace jargon/internal
   names, passive constructions, and ambiguous pronouns; read aloud.
4. **Action**: Do buttons/links name the action? Is the safe/default choice clear? Does an empty
   state offer a next step? Does an error offer recovery?
5. **Truthfulness**: Does it claim something the system has not confirmed (sent, saved, paid,
   synced)? Do docs/release notes match shipped behavior and platform availability?
6. **Consistency**: Same term for same concept? Same capitalization/punctuation pattern for each
   element type? Same button label for the same action across screens?
7. **People and inclusion**: Avoid `we` ambiguity, excessive possessives, gendered language,
   idioms, and culture-specific references; use plain, person-respecting wording.
8. **Localization/layout**: Resource-backed strings, named placeholders, plural rules, no
   fragment concatenation, enough room for translation expansion/RTL and large text; no meaning
   conveyed only by color/icon/image.
9. **Accessibility**: Labels/hints on controls and images; natural screen-reader phrasing;
   actionable error/empty states reachable by assistive technology and keyboard.
10. **Limits**: Character/label limits, truncation, notification/document lengths, and platform
    naming conventions checked; report what was not tested on a device/localization pass.

## Compact WRONG → RIGHT examples

Illustrative product copy; use the project's own terms and supported platforms.

```text
WRONG: Oops! We messed up. Try again?
RIGHT: Couldn't load your library. Check your connection and try again.

WRONG: Error 403
RIGHT: You don't have access to this workspace. Ask an owner for access.

WRONG: Click here to read our privacy policy.
RIGHT: Read our privacy policy.

WRONG: Your Favorites
RIGHT: Favorites

WRONG: Are you sure?
RIGHT: Delete this draft? It can't be recovered.

WRONG: Password invalid.
RIGHT: Choose a password with at least 8 characters.

WRONG: Nothing here!
RIGHT: No projects yet. Create a project to get started. [New Project]

WRONG: Sync failed. Data may be lost. Contact us.
RIGHT: Couldn't sync 3 changes. They're saved on this device and will retry when you're online.
```

## Review scope notes

- Flag placeholders, TODOs, unlocalized literals, and strings that mix UI copy with debug/error
  details.
- Mark legal/privacy, pricing, health/safety, and App Store claims for appropriate sign-off when
  you cannot verify them.
- If the same string appears in alerts, notifications, and docs, check each context—not just one.
