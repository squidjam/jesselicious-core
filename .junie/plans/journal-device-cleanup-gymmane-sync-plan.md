---
sessionId: session-261223-154006-fk81
---

# Requirements

### Overview & Goals
The localization audit and fixes in Steps 1–4 are complete. The active phase is now a practical GymMane sync: refresh low-touch shared code from upstream, preserve Jesselicious-specific behavior as isolated overlays where that meaningfully reduces conflicts, and port upstream features that are absent here. Keep GymMane as the shared base so future syncs and upstream contribution proposals remain straightforward.

### Execution Gate
- Begin from the clean Jesselicious checkpoint `3edb4a4` on `feat/journal-device-cleanup-gymmane-sync`; verify the live refs before editing.
- Use GymMane's latest available local `main`/release as the source baseline, currently recorded as `v2.9.0` / `782a9960eac14ac7009f43ea1987556c5fada6d7`, compared from common `v2.5.0` / `de325c94d4bb5bcc8461bb52754b66494a2c229c`. Do not fetch or assume a newer remote revision without confirming it is needed.
- Keep GymMane untouched, including its 11 pre-existing untracked `.archify/architecture-gymmane` artifacts. Preserve any subsequent user changes and do not reset, discard, stage, or commit work unless explicitly requested.

### Scope
- Inventory meaningful GymMane changes since the common version baseline and compare each relevant behavior with current Jesselicious code. Use the existing handoff matrix as a lead, not as proof of exhaustive parity.
- For a substantial Jesselicious feature or deliberate fork behavior, first use the refreshed GymMane base and put Jesselicious behavior on top in a feature slice/package when a stable boundary reduces coupling and merge conflicts. If isolation is not practical or would add more churn, port/adapt the feature with the smallest necessary divergence.
- For shared code with only small or incidental Jesselicious edits, adopt GymMane's implementation and remove those local differences. Retain intentional branding, privacy/safety behavior, data compatibility, and documented product decisions; do not blindly overwrite them.
- Where Jesselicious has no equivalent feature, port GymMane's implementation with only required app identity, localization, platform, persistence, and adapter adjustments.
- Keep already-intentional exclusions excluded: no Tuya/Silvergear integration and no standalone openScale/weight-only CSV/ZIP importer. Preserve manual weight, Health Connect, Jesselicious backups, and other explicitly retained behavior.
- Keep supported Flutter/Dart constraints, app identity, serialized user data, permissions, and locale fallback behavior intact unless the upstream feature requires a reviewed compatibility change.
- Update the handoff with each classified batch, decisions, validation, and any contribution candidates. Keep the GymMane checkout read-only.

### Out of Scope
- Reintroducing intentionally removed Tuya/Silvergear or openScale/weight-only CSV/ZIP functionality.
- A wholesale Git merge or broad package extraction without a demonstrated feature-boundary benefit.
- Changing app identity/branding to GymMane, rewriting stored user data, or altering Jesselicious product decisions merely to match upstream.
- Editing GymMane, pushing changes, or committing without an explicit request.
- Opportunistically fixing deferred analyzer info diagnostics or plugin notices unless the reviewed upstream delta directly resolves them; continue waiting for an official `home_widget` Kotlin fix rather than forking/replacing it.

# Technical Design

### Current Implementation
- GymMane's common release baseline is `v2.5.0` (`de325c94`); its current locally reviewed release is `v2.9.0` (`782a9960`). The recorded delta is 149 commits and 988 changed paths, so the existing handoff's feature-level matrix is not a complete path-by-path review.
- Jesselicious already contains selected GymMane adaptations, fork-specific features, and modularization seams such as `packages/jesselicious_training`, health adapters, and journal analysis. Verify actual current structure and behavior before relying on any prior handoff claims.
- Some decisions must survive upstream alignment: localized Jesselicious identity, local journal/mood/period features, food scanner privacy, Health Connect behavior, and removal of the rejected device/scale imports.
- Localization Steps 1–4 are complete: current catalogs have generated coverage, the Russian/Ukrainian plural warnings were addressed, and analyzer info diagnostics/plugin notices remain deferred for upstream review. Assistant-authored translations still require fluent-speaker review.

### Key Decisions
- Make change ownership and conflict risk the decision criteria: isolate only substantial Jesselicious behavior with a clear contract; avoid package extraction for small edits.
- Treat minor Jesselicious changes in shared code as candidates to restore to GymMane's exact current behavior. Before removing any local change, prove it is incidental rather than a deliberate product, privacy, safety, compatibility, or data-preservation requirement.
- Refresh the common/shared implementation before layering fork behavior on top. For absent features, port upstream behavior directly and adapt only true host/platform seams.
- Keep intentional exclusions and app identity explicit so a mechanical upstream port cannot silently reintroduce them.
- Apply in small feature batches with focused regression tests; preserve an auditable source SHA and record any divergence or unresolved risks in the handoff.
- Defer general analyzer infos/plugin notices and leave GymMane read-only.

### Proposed Changes
Verify the source and checkpoint refs, then build a feature/path crosswalk from the common GymMane release through the latest reviewed source. Classify each relevant change as (a) substantial Jesselicious feature to modularize or minimally port, (b) lightly modified shared code to restore/adopt upstream, (c) absent feature to port, (d) already equivalent/adapted, or (e) intentionally excluded/not mobile scope. Execute shared-base refreshes before overlays and absent-feature ports, in reviewable batches. Validate each batch and update `gymmane_sync_handoff.md`; do not change GymMane or push.

### File Structure
- Primary plan: `.junie/plans/journal-device-cleanup-gymmane-sync-plan.md`; status is tracked by top-level Delivery Step headings.
- Comparison and delivery record: `gymmane_sync_handoff.md`; keep source/target revisions, feature classifications, excluded behavior, and validation current.
- Shared app code, feature slices/packages, platform adapters, locale catalogs, tests, and generated outputs may be changed only as required by a classified upstream batch. Use generators for generated localization output.
- Keep `.codebase-memory`/architecture artifacts and unrelated user changes untouched; do not modify GymMane paths or use its untracked review artifacts as inputs.

### Risks
- A 149-commit/988-path delta is too broad for blind merge or a single unreviewed patch; group changes by behavior and preserve a source-to-target mapping.
- Restoring small local edits can remove a required Jesselicious fix if intent is not checked; retain deliberate identity, privacy, safety, compatibility, and data decisions.
- Modularization can add unnecessary abstraction or itself increase merge conflicts; require a stable contract and measurable isolation benefit, otherwise use a minimal direct port.
- Native, Health Connect, Wear, notification, and media features require platform-specific validation; passing Dart tests alone cannot establish device parity.
- Deferred analyzer/plugin notices and fluent-speaker translation review remain open; do not report them as resolved by the sync.

# Testing

### Validation Approach
- Verify local branch/working-tree state, common baseline, GymMane `main`/tag, and checkpoint before changing code; do not fetch or edit GymMane as part of this verification.
- For each batch, compare the affected upstream and Jesselicious code, run focused tests, check data/API compatibility, and inspect the diff for accidental app identity or excluded-feature changes.
- After all batches, run the focused test suites and full `flutter test --no-pub`; run relevant generation/build checks where the installed SDK/toolchain permits and `git diff --check`.
- Review final change classifications against GymMane and verify its source tree remains untouched, including its 11 pre-existing untracked artifacts.
- Record blocked tests, device checks, deferred infos/plugin notices, and any remaining feature gaps accurately in the handoff.

### Key Scenarios
- A substantial Jesselicious feature remains intact above the refreshed upstream base, isolated only where the boundary reduces future conflict.
- Low-touch shared code matches GymMane unless evidence supports a deliberate fork deviation; intentionally removed product features do not return.
- An upstream feature with no Jesselicious equivalent is ported with only necessary app/platform adaptation and has focused behavior coverage.
- Persisted data, Jesselicious branding, locale behavior, and existing user opt-ins remain compatible.
- GymMane stays read-only and the handoff clearly distinguishes implemented, partial, missing, excluded, and unverified behaviors.

### Test Changes
- Add/update tests only for changed behavior and preserved compatibility contracts; do not add runtime tests that depend on the sibling GymMane checkout.
- Use upstream tests/fixtures as reference where useful, but adapt them to Jesselicious identity, persistence, and platform contracts.
- Retain the completed localization safeguards and plural regression tests; do not reopen those changes unless the upstream port directly exposes a regression.

# Delivery Steps

### ✓ Step 1: Audit localization gaps against GymMane
A reviewed crosswalk identifies which untranslated messages are shared upstream, Jesselicious-only, or genuinely non-user-facing before any broad translation work begins.
- Compare English template keys, each of the 21 non-English Jesselicious catalogs, and the corresponding GymMane catalogs; record missing keys and translation status by locale.
- Include every key currently listed in `test/pending_translation_keys.txt` and `test/nutrition_beta_keys.txt`; inspect source usage and feature visibility before considering an exemption.
- Reuse upstream wording only when the feature, meaning, placeholders, and context match; identify Jesselicious-specific messages for isolated translation work.
- Leave both repositories unchanged during this audit and summarize the resulting key categories before proceeding to catalog edits.

### ✓ Step 2: Resolve the classified localization gaps
User-facing localization gaps are fixed with the least GymMane divergence, and no pending/beta list hides a required translation.
- For semantically matching shared keys, align with the appropriate GymMane translation; keep changes to shared catalogs focused and reviewable.
- Translate Jesselicious-only user-facing messages in locale batches, preserving placeholders and product meaning; resolve any unclear copy rather than guessing.
- Correct Russian and Ukrainian ICU selectors while retaining locale-specific plural behavior.
- Remove or narrow pending/beta exemptions only after checking source usage; a visible beta feature still needs translation. Generate localization output with `flutter gen-l10n`.

### ✓ Step 3: Tighten localization safeguards and verify
Localization tests and generation reliably detect missing user-facing messages, placeholder drift, and plural regressions.
- Update `test/i18n_test.dart` and pending/beta lists to reflect the audited key categories; only source-proven non-user-facing exceptions may remain documented.
- Run focused i18n tests and `flutter gen-l10n`; require no untranslated-message or ICU-overlap warnings for supported catalogs.
- Run `flutter test --no-pub` and `git diff --check`; review all changed keys against GymMane and confirm no upstream files or generated architecture artifacts were modified.
- Record remaining analyzer infos and plugin notices as deferred follow-ups for the next sync review, not as failures of this localization task.

### ✓ Step 4: Record the upstream-compatible result
The localization delta is documented as small, reviewable, and suitable for future GymMane syncs or upstream contribution proposals.
- Record the compared GymMane revision, shared keys aligned, Jesselicious-only additions, retained exceptions with evidence, and any strings needing fluent-speaker review.
- Keep any future analyzer migration and plugin updates as separate sync-gated work; do not mix them into localization commits.
- Confirm GymMane remains untouched and report the existing analyzer/plugin warning baseline accurately; do not claim full warning clearance.

### ✓ Step 5: Lock the current sync baseline and invariants
Confirm the live source/target refs and preserve the current working-tree and GymMane artifacts before applying the new sync strategy.
- Jesselicious branch `feat/journal-device-cleanup-gymmane-sync` is at `3edb4a4544fc61ce53372c2fd8bc2106608b931d`, 45 commits after common baseline `de325c94d4bb5bcc8461bb52754b66494a2c229c`.
- GymMane `main`, `origin/main`, and tag `v2.9.0` all resolve to `782a9960eac14ac7009f43ea1987556c5fada6d7`; `v2.5.0` resolves to the common baseline. No fetch was needed.
- Jesselicious was clean before this plan edit; the current plan-file modification is intentional. GymMane remains on `main` with 11 pre-existing untracked `.archify/architecture-gymmane` artifacts.
- Record any mismatch or user worktree changes in this plan before proceeding; do not discard or overwrite them.
- Keep the 11 pre-existing GymMane `.archify/architecture-gymmane` artifacts untouched.

### ✓ Step 6: Classify upstream changes by ownership and conflict risk
The existing feature matrix and the new sync-policy section classify the relevant runtime delta without treating path overlap as permission to overwrite local code.
- Confirmed 149 upstream commits / 988 paths since `v2.5.0`; 229 changed paths overlap with Jesselicious changes, which span 1,766 paths. This is path-level scope only, not a line-by-line audit of every asset and generated file.
- Classified the documented feature groups as adapted/present, Jesselicious overlay, low-touch shared-base candidates, missing/partial upstream ports, deliberate exclusions, or non-mobile/separate review.
- Reviewed representative low-churn hunks in `share_sheet.dart`, `moments_screen.dart`, `ruler_picker.dart`, `medal.dart`, `quick_tiles.dart`, and Android widget layouts; their current local differences are deliberate branding, palette, or platform-channel choices, not safe wholesale reverts.
- Corrected the workout-share entry: PNG sticker/recap export exists, but GymMane's rendered MP4 and Instagram Story bridge are missing and belong in a focused port.
- Keep per-hunk review as part of each implementation batch; do not generalize the reviewed examples to the other 229 overlapping paths.

### ✓ Step 7: Refresh lightly modified shared code from GymMane
Representative low-churn shared paths were reviewed and intentional Jesselicious changes were retained; a missing shared sheet-scroll primitive was adopted without changing app identity or data.
- Ported upstream `SheetScroll`/`ScrollFade` into `lib/widgets/ui_kit.dart` and adopted it in `AppSheet` and `lib/screens/share_sheet.dart`, retaining Jesselicious colors and branding.
- Reviewed `share_sheet.dart`, `moments_screen.dart`, `ruler_picker.dart`, `medal.dart`, `quick_tiles.dart`, and Android widget layouts; sampled local deltas were deliberate branding, palette, or platform-channel choices, not safe wholesale reverts. Other overlapping paths still require hunk-by-hunk review when touched.
- Added `test/sheet_scroll_test.dart`; both overflow/fade tests pass. The phone home-screen comparison confirmed mood/period/readiness cards are Jesselicious overlays; it is not a performance benchmark.
- `flutter analyze --no-pub` remains at the existing 188 informational diagnostics with no errors; `git diff --check` passes.

### * Step 8: Layer Jesselicious features and port missing upstream features
Meaningful Jesselicious features remain as maintainable overlays, while upstream-only features are brought over with minimal necessary adaptation.
- Kept the Jesselicious PNG sticker editor and added animated MP4 capture, save/share, and optional Instagram Story handoff under `lib/features/workout_video_share/` with Android adapters; preserved PNG behavior, branding, opt-in action, and private cache staging.
- Added the type-first preference and `RulerUnit` conversion to the shared picker; only session reps/loads opt in, and persisted workout values continue through existing unit adapters. Manual bodyweight precision and stored format are unchanged.
- Added and passed focused tests for video protocol/frame cancellation, ruler modes/unit conversion, settings persistence, and sheet scrolling. Full Flutter tests pass (1,489 passed, 3 skipped); analysis has no errors and retains 188 deferred infos; Android debug build succeeds.
- Video encoding, gallery playback, Instagram Story handoff, and the ruler UI have not been exercised on the phone; the earlier home-screen comparison does not validate these features.
- Still pending: progression/warm-up modes, meal Health Connect export, pressure screen, training-day boundary, muscle detail picker, widget/annual/seasonal/medal updates, and safe notification replay. Port these in isolated batches; use `jesselicious_training` where its existing contract fits, otherwise preserve the smallest necessary seam.
- Keep GymMane read-only, preserve intentionally excluded Tuya/Silvergear and openScale/weight-only CSV/ZIP paths, and modularize only when a stable boundary reduces real coupling/conflict.

###   Step 9: Validate and record the sync result
Focused and full validation establish which upstream behavior is implemented, and the handoff becomes an accurate guide for the next sync.
- Run feature-focused tests, localization generation/tests if affected, full Flutter tests, relevant builds, and `git diff --check` as available.
- Review all touched code against the pinned source and the classification; confirm no GymMane files/artifacts changed and no unclassified changes slipped in.
- Update `gymmane_sync_handoff.md` with source SHAs, ported/restored/overlaid/excluded items, architecture rationale, tests, unresolved work, and upstream contribution candidates.
- Report remaining device validation and deferred analyzer/plugin notices accurately; do not push or commit without explicit authorization.