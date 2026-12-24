---
sessionId: session-261223-154006-fk81
---

# Requirements

### Overview & Goals
Prioritize an upstream-aware localization audit and fix user-facing untranslated strings and ICU plural warnings with the smallest possible divergence from GymMane. Defer analyzer info-level diagnostics and Android plugin notices until the next upstream sync review; do not edit the separate GymMane checkout.

### Execution Gate
- The checkpoint prerequisite is satisfied: current work was committed as `6907772` on `feat/journal-device-cleanup-gymmane-sync`; Jesselicious was clean at the start of this task.
- Keep GymMane untouched, including its 11 pre-existing untracked `.archify/architecture-gymmane` artifacts. Preserve any subsequent user changes and do not reset or discard work.

### Scope
- Audit missing ARB translations against GymMane’s corresponding 22 locale catalogs before editing translations. Classify keys as shared, Jesselicious-only, intentionally beta/non-user-facing, or needing product clarification; identify whether GymMane already has suitable translated copy.
- For shared keys with matching meaning, reuse or align with GymMane’s translations where appropriate. Translate Jesselicious-only user-facing keys in isolated localization changes; preserve placeholders, plural meaning, and locale grammar. Do not let pending/beta lists silently exempt user-facing strings.
- Resolve Russian and Ukrainian ICU plural-overlap warnings with locale-correct forms and representative boundary tests.
- Keep app behavior, supported Flutter/Dart constraints, locale fallback behavior, and existing feature data unchanged. Review generated output rather than editing generated localization accessors manually.
- Defer the 188 analyzer info-level diagnostics and the Kotlin Gradle Plugin notices. Recheck them at the next GymMane sync; for `home_widget`, continue waiting for an official upstream fix rather than forking or replacing it.
- Keep GymMane read-only. Record shared translation differences that may be useful upstream, without modifying its catalogs.

### Out of Scope
- Fixing analyzer info-level diagnostics or changing analyzer rules as part of this localization-first task; do not suppress them either.
- Updating warning-producing plugins before the next upstream sync review, maintaining a private `home_widget` fork, or replacing the widget subsystem.
- Changing app features/data formats, broad design-system APIs, or localized product meaning merely to satisfy the generator.
- Editing GymMane, pushing changes, or claiming deferred analyzer/plugin notices are fixed.

# Technical Design

### Current Implementation
- The prior analyzer audit found 188 info-level diagnostics across 170 files, mostly Flutter design-widget deprecations; they are intentionally deferred because GymMane may resolve them upstream. No analyzer changes are in this task.
- Android builds reported Kotlin configuration notices for `app_settings`, `file_picker`, `home_widget`, and `share_plus`. The user selected waiting for official `home_widget` support; plugin notices are also deferred until the next sync review.
- `l10n.yaml` generates from `lib/l10n/app_en.arb` and 21 other locale catalogs. Both Jesselicious and GymMane currently have matching sets of 22 locale files, but no key-by-key upstream translation comparison has yet been completed.
- The prior generator audit reported 223 untranslated messages for most non-English locales, 151 for Spanish, 193 for Vietnamese, plus ICU plural-overlap warnings in Russian and Ukrainian. `test/i18n_test.dart` subtracts keys in `test/pending_translation_keys.txt` and `test/nutrition_beta_keys.txt`, so a passing test currently does not establish full translated coverage.

### Key Decisions
- Do not spend effort on info-level analyzer diagnostics or plugin notices before the next GymMane sync review; record their known status and re-evaluate against upstream then.
- Compare the catalogs first. Reuse upstream translations for semantically matching shared keys, isolate Jesselicious-only translation work, and do not treat “beta” as sufficient evidence that a visible string can remain untranslated.
- Remove silent pending/beta exemptions for user-facing keys. Keep an exemption only when source usage proves a key is not user-facing and the reason is explicitly documented; otherwise translate it or resolve the unused key safely.
- Preserve placeholders and locale-specific plural semantics; never alter product meaning simply to silence localization output. Keep GymMane read-only and record upstream contribution candidates.

### Proposed Changes
Start with a key-level comparison of all Jesselicious and GymMane locale catalogs, including keys currently exempted as pending or beta. Use that comparison plus source usage to classify the gaps before changing copy. Then align shared translations with GymMane, translate fork-specific user-facing messages, correct the Russian/Ukrainian plural overlaps, and strengthen localization tests so exemptions cannot hide user-visible gaps. Leave analyzer infos and plugin notices unchanged and document them for the next upstream sync review.

### File Structure
- Localization catalogs: `lib/l10n/app_*.arb`; compare against the corresponding GymMane locale catalogs without editing that repository.
- Localization tests and exemptions: `test/i18n_test.dart`, `test/pending_translation_keys.txt`, and `test/nutrition_beta_keys.txt`; `TRANSLATING.md` only if the workflow needs clarification.
- Generated localization output under `lib/l10n/` should be produced through `flutter gen-l10n`, not hand-edited.
- Do not change Dart analyzer settings, plugin dependencies, native widget integrations, or unrelated application code in this plan.

### Risks
- Many missing locale/message combinations increase the risk of placeholder, plural, or meaning errors; validate placeholders mechanically and review translations in context. Machine-generated or assistant-authored text still needs fluent-speaker review.
- GymMane may have different feature coverage or copy despite having the same locale file set; compare both key identity and message meaning rather than copying strings by key alone.
- Editing shared localization keys can create merge conflicts. Keep Jesselicious-only strings distinct where possible, prefer exact upstream translations for shared meanings, and make changes in reviewable locale batches.
- The deferred analyzer and plugin notices remain unresolved by design; do not represent the repository as fully warning-clean.

# Testing

### Validation Approach
- First produce and review a key-level crosswalk for the 22 locale catalogs in both repositories, including the pending and nutrition-beta key lists; source usage determines whether any key is genuinely non-user-facing.
- After localization edits, run focused localization tests, `flutter gen-l10n`, and the full Flutter suite. Verify locale/key parity, placeholder parity, representative Russian/Ukrainian plural boundaries, and `git diff --check`.
- Review analyzer and Android build output only as a baseline if needed; existing analyzer info-level and plugin notices are explicitly outside this task and must be reported, not suppressed or claimed fixed.
- Compare touched localization keys with GymMane and leave GymMane untouched.

### Key Scenarios
- Shared translations match GymMane when meaning and context match; Jesselicious-only user-facing keys receive complete translations.
- No user-facing string is skipped merely because it appears in a pending or beta list; any retained exception has a source-based non-user-facing justification.
- Russian/Ukrainian plural counts select intended locale-specific branches without generator overlap warnings.
- Existing runtime locale fallback and app behavior remain unchanged; deferred analyzer/plugin notices are documented as unresolved rather than represented as cleared.

### Test Changes
- Update `test/i18n_test.dart` so missing user-facing translations cannot pass solely because keys appear in pending/beta lists; document any source-proven exception.
- Add or extend focused checks for placeholder sets and representative plural boundaries, especially Russian and Ukrainian counts.
- Keep the localization test independent of GymMane’s working-tree artifacts; any comparison report should be an explicit, reviewable audit result rather than a runtime test dependency on the sibling checkout.

# Delivery Steps

### ✓ Step 1: Audit localization gaps against GymMane
A reviewed crosswalk identifies which untranslated messages are shared upstream, Jesselicious-only, or genuinely non-user-facing before any broad translation work begins.
- Compare English template keys, each of the 21 non-English Jesselicious catalogs, and the corresponding GymMane catalogs; record missing keys and translation status by locale.
- Include every key currently listed in `test/pending_translation_keys.txt` and `test/nutrition_beta_keys.txt`; inspect source usage and feature visibility before considering an exemption.
- Reuse upstream wording only when the feature, meaning, placeholders, and context match; identify Jesselicious-specific messages for isolated translation work.
- Leave both repositories unchanged during this audit and summarize the resulting key categories before proceeding to catalog edits.

### * Step 2: Resolve the classified localization gaps
User-facing localization gaps are fixed with the least GymMane divergence, and no pending/beta list hides a required translation.
- For semantically matching shared keys, align with the appropriate GymMane translation; keep changes to shared catalogs focused and reviewable.
- Translate Jesselicious-only user-facing messages in locale batches, preserving placeholders and product meaning; resolve any unclear copy rather than guessing.
- Correct Russian and Ukrainian ICU selectors while retaining locale-specific plural behavior.
- Remove or narrow pending/beta exemptions only after checking source usage; a visible beta feature still needs translation. Generate localization output with `flutter gen-l10n`.

###   Step 3: Tighten localization safeguards and verify
Localization tests and generation reliably detect missing user-facing messages, placeholder drift, and plural regressions.
- Update `test/i18n_test.dart` and pending/beta lists to reflect the audited key categories; only source-proven non-user-facing exceptions may remain documented.
- Run focused i18n tests and `flutter gen-l10n`; require no untranslated-message or ICU-overlap warnings for supported catalogs.
- Run `flutter test --no-pub` and `git diff --check`; review all changed keys against GymMane and confirm no upstream files or generated architecture artifacts were modified.
- Record remaining analyzer infos and plugin notices as deferred follow-ups for the next sync review, not as failures of this localization task.

###   Step 4: Record the upstream-compatible result
The localization delta is documented as small, reviewable, and suitable for future GymMane syncs or upstream contribution proposals.
- Record the compared GymMane revision, shared keys aligned, Jesselicious-only additions, retained exceptions with evidence, and any strings needing fluent-speaker review.
- Keep any future analyzer migration and plugin updates as separate sync-gated work; do not mix them into localization commits.
- Confirm GymMane remains untouched and report the existing analyzer/plugin warning baseline accurately; do not claim full warning clearance.