# Documentation, release notes, and external copy

Documentation and external copy should sound like the same product as the UI, but task-oriented:
people arrive with a question and want to finish quickly. Use plain, specific language and preserve
product truth.

## Help, support, and product documentation

- Lead with the user's goal or question (`Set up iCloud sync`, `Why isn't my photo uploading?`),
  then the steps. Keep headings scannable and sentence case unless the project style says otherwise.
- Write task-oriented steps: one action per step, imperative verb first, numbered for sequences.
  Put prerequisites before actions and expected results/verification after them.
- Use consistent terms from the product glossary; link to related help inline with descriptive link
  text (`Learn how to restore a backup`), never `Click here`.
- Include recovery paths: what happens on failure, how to undo, where to get help, and what the
  user can safely do next. State permissions, costs, or data deletion clearly before the action.
- For developer documentation: show complete, copyable commands/examples, name required versions
  and platforms, distinguish required vs optional steps, and explain errors with causes/fixes.
  Do not document behavior you have not verified or invented APIs.

## Release notes and what's new

- Start with the user-visible benefit or fix (`Faster photo loading`, `Fix an issue where edits
  could disappear after relaunch`), not internal tickets or vague `bug fixes and improvements`.
- Keep notes short and scannable; group by feature/fix when there is a lot. Be honest about scope:
  do not claim availability on platforms/devices the release does not cover.
- Mention required actions (sign in again, download assets, update OS) and migration/reset
  consequences before people update. Do not use release notes to hide breaking changes.
- Avoid unverifiable superlatives and unshipped promises; mark planned items separately (roadmap)
  and label beta/preview status clearly.

## App Store / product-page copy

- Lead with the main value proposition in concrete terms; follow with the proof/examples that fit
  the product. Match the product's real capabilities and audience; do not impersonate another
  product's voice.
- Screenshots/captions and description must agree with the shipped UI. State subscription,
  in-app purchase, privacy, and permission realities clearly; do not make legal or data-use claims
  without review.
- Keep metadata localized and consistent with the in-app term list; respect platform character
  limits and avoid keyword stuffing or claims that need substantiation.
- Use the same voice as the UI, but be more explanatory: marketing can be warmer/benefit-led;
  instructional text stays concrete and action-oriented.

## Support replies and notification/email copy

- Reply in the same language/tone and reference the person's actual situation; acknowledge the
  problem, give the next step, and set expectations without promising unverified outcomes.
- Never ask for passwords, full card numbers, or one-time codes over support channels; direct
  people to secure in-app/account settings.
- Transactional emails/notifications should say what happened, what is needed, and where to act;
  keep legal/unsubscribe requirements where required and avoid dark-pattern phrasing.
- Incident/status messages: state impact, what is being done, what people can do now, and when to
  expect the next update; correct earlier information candidly when it changes.

## Truth and evidence checklist

- Every feature/behavior claim matches a shipped or explicitly labeled preview path; cite the
  version/platform when relevant.
- No invented metrics, ratings, customer quotes, security guarantees, or accessibility claims.
- Dates, prices, availability, and compatibility are verified from current sources; label
  localization review and legal/product sign-off as unverified when not performed.
- If copy depends on placeholder data or a design that changed, update all related screens/docs/
  store text together and note what was not reviewed.
