---
sessionId: session-261223-154006-fk81
---

# Requirements

### Overview & Goals
Resolve the Flutter analyzer, Android plugin, and localization diagnostics found in the warning audit, without suppressing diagnostics or changing app behavior. Keep the cleanup reviewable and compatible with the GymMane shared base; do not edit the separate GymMane checkout.

### Execution Gate
- Do not begin any delivery-plan stage until the current Jesselicious worktree is committed as-is. The latest status showed 68 changed entries (2 staged additions and 66 unstaged modifications), primarily period/Health UI, platform integration, tests, and translations.
- That checkpoint is a prerequisite supplied by the user, not implementation work in this plan. Keep the existing feature batch separate from warning cleanup; preserve the branch and user changes without resetting or discarding anything.

### Scope
- Address the audited 188 Dart analyzer infos: 182 deprecated-member diagnostics, 4 missing-curly-braces diagnostics, 1 single-quote preference, and 1 super-parameters suggestion. The Flutter 3.50.2 / Dart 3.14.2 design-widget dry run proposed 168 fixes across 167 files; inspect the broad migration before applying it and manually review anything it does not cover.
- Resolve Kotlin Gradle Plugin compatibility notices for `app_settings`, `file_picker`, `share_plus`, and `home_widget` through compatible official releases. For `home_widget`, wait for the upstream fix as selected; do not fork or replace the integration. If no official release is available, document that warning as an external blocker rather than hiding it or claiming a clean build.
- Remove all current untranslated-message and ICU plural warnings from the supported ARB catalogs. Preserve placeholders, plural meanings, and locale-specific grammar; keep no untranslated strings silently exempted as pending or beta.
- Preserve app behavior, supported Flutter/Dart constraints, widget integrations, settings/import/share behavior, and the current localization fallback contract where it is still intentionally needed for runtime locale selection.
- Compare touched shared paths with the GymMane source before changing them. Prefer mechanical, behavior-neutral API fixes; record any generally useful shared-core fix as an upstream contribution candidate without editing GymMane.

### Out of Scope
- Disabling analyzer rules, adding broad `ignore` comments, or filtering build/localization output to make the logs appear clean.
- Replacing the widget subsystem, maintaining a private `home_widget` fork, changing app features/data formats, or making unrelated dependency upgrades.
- Rewriting the design system beyond the officially surfaced deprecated API migration, or changing localized product meaning to satisfy a generator.
- Editing GymMane, pushing changes, or claiming the `home_widget` warning is fixed before an official compatible release exists.

# Technical Design

### Current Implementation
- The latest recorded analysis used Flutter 3.50.2 / Dart 3.14.2 and found 188 infos across 170 files: mostly Flutter design-widget deprecations. The design migration dry run proposed 168 edits across 167 files; this is broad enough to require staged review rather than blind application.
- `analysis_options.yaml` uses `flutter_lints/flutter.yaml`; do not change lint policy to hide diagnostics. `pubspec.yaml` and `pubspec.lock` define the Flutter package versions; Android plugin warnings come from `app_settings`, `file_picker`, `home_widget`, and `share_plus`.
- `lib/services/home_widget_bridge.dart`, Android widget providers, and iOS widget extensions use `home_widget` for shared storage/update/rendering behavior. The user selected waiting for an official upstream Kotlin configuration fix, not a local fork or replacement.
- `l10n.yaml` generates from `lib/l10n/app_en.arb` and the other `app_*.arb` catalogs. `flutter gen-l10n` reported 223 untranslated messages for most locales, 151 for Spanish, 193 for Vietnamese, and ICU plural-overlap warnings in Russian and Ukrainian. `test/i18n_test.dart` currently accounts for pending/beta key lists.

### Key Decisions
- Use the official Flutter design-widget migration as a reviewed API migration; retain existing app behavior and test coverage. Do not use global ignores or analyzer rule changes.
- Upgrade plugins only to official stable releases compatible with this app. Preserve `HomeWidgetBridge` and native widget contracts; wait for `home_widget` upstream support and treat its warning as unresolved if no release is available.
- Translate every current user-facing ARB message and remove ICU overlaps while preserving placeholders and locale-specific plural semantics. A successful generator run must not rely on the current pending/beta exemptions.
- Keep shared-code changes mechanical and product-neutral. Compare changed shared paths with GymMane and record possible upstream contributions; do not edit the GymMane checkout.

### Proposed Changes
Review the analyzer migration, apply and manually complete behavior-neutral Dart fixes, then update compatible official plugin releases and repair localization catalogs. Add verification that prevents pending-key lists or generator warnings from being mistaken for completion. If the official `home_widget` fix is not yet released, record the exact external blocker and do not claim the Android build is warning-clean.

### File Structure
- Analyzer fixes: existing `lib/**/*.dart`, `test/**/*.dart`, and `analysis_options.yaml` only if a real rule defect is found; do not weaken lint settings.
- Dependency fixes: `pubspec.yaml`, `pubspec.lock`, and only the call sites affected by official plugin API changes, including `lib/services/home_widget_bridge.dart` if required.
- Localization: `lib/l10n/app_*.arb`, generated localization output under `lib/l10n/`, `test/i18n_test.dart`, pending/beta key lists under `test/`, and `TRANSLATING.md` if the catalog workflow needs clarification.
- Android validation: existing Gradle/plugin configuration and widget integration only if an official dependency upgrade requires a compatibility adjustment; no private plugin copy or replacement bridge.

### Risks
- The design-widget migration spans many files; automated edits can change styling or behavior if an API has different defaults. Review by component family and run widget tests.
- Plugin upgrades may contain breaking Dart APIs, especially file selection and sharing. Keep the changes limited to affected call sites and retain existing import/share/settings behavior.
- The `home_widget` notice depends on a third-party release; no local fork or suppression is permitted by the selected approach, so a fully clean build may remain externally blocked.
- Completing thousands of locale/message combinations risks placeholder, plural, or meaning errors. Validate placeholder parity and ICU branches mechanically and review translated copy in context.
- Changes to common files can increase upstream merge conflicts. Keep fixes mechanical, document overlap, and avoid Jesselicious-only abstractions in GymMane-owned paths.

# Testing

### Validation Approach
- Run focused tests after each domain change, then `flutter test --no-pub`, `flutter analyze --no-pub`, `flutter gen-l10n`, and `flutter build apk --debug --no-pub`.
- Require zero analyzer diagnostics, zero untranslated-message/ICU generator warnings, and no Kotlin plugin warnings from packages whose official fixes are available. If `home_widget` has no official fixed release, report its warning as a blocker rather than suppressing it.
- Verify locale placeholder/plural parity, behavior preservation for affected settings/import/share/widget flows, `git diff --check`, and a scoped comparison of touched shared files against GymMane. Leave GymMane untouched.

### Key Scenarios
- Existing UI and behavior remain unchanged after replacing deprecated Flutter APIs, including affected widget defaults and interactions.
- Plugin dependency updates retain file picking, settings navigation, sharing, Android/iOS widget updates, and existing widget storage/rendering behavior.
- Every required translation exists in each supported locale; plural counts in Russian/Ukrainian select the intended branches without generator overlap warnings.
- Full tests, static analysis, localization generation, and Android debug build complete without new errors; any unresolved third-party warning is explicitly identified.

### Test Changes
- Update `test/i18n_test.dart` so missing translations cannot pass solely because keys appear in pending/beta lists; retain an explicit exemption only for a documented non-user-facing key, if one is proven necessary.
- Add focused localization checks for placeholder sets and representative plural boundaries, especially Russian and Ukrainian counts.
- Run existing file-picker, share, settings, and widget tests affected by dependency upgrades; add regressions only where API behavior changes.

# Delivery Steps

###   Step 1: Remove Dart analyzer diagnostics without suppressions
The Dart application has no remaining analyzer infos after reviewed, behavior-neutral Flutter API and style fixes.
- Compare affected shared source files with the GymMane counterpart before editing; keep common changes mechanical and record any useful upstream candidate without modifying GymMane.
- Review the `dart fix --dry-run --code=migrate_design_widgets` output in component-sized batches; apply only API substitutions that preserve layout and behavior, and manually address diagnostics not covered by the fixer.
- Resolve the four curly-brace findings, single-quote preference, and super-parameters suggestion; leave `analysis_options.yaml` intact unless a specific configuration defect is demonstrated.
- Run focused affected widget tests and `flutter analyze --no-pub`; verify the diagnostic count is zero rather than relying on `--no-fatal-infos`.

###   Step 2: Upgrade warning-producing plugins using official releases
Available official plugin updates remove their Kotlin compatibility notices without changing app-facing widget, settings, file-selection, or sharing behavior.
- Check stable releases for `app_settings`, `file_picker`, and `share_plus`; update `pubspec.yaml`/`pubspec.lock` and adapt only call sites affected by breaking API changes.
- Keep `lib/services/home_widget_bridge.dart`, Android widget providers, and iOS widget integrations on the official `home_widget` package; wait for an upstream Kotlin configuration fix and do not create a fork or replacement.
- Build Android and run settings, file import/export, sharing, and widget tests. If no fixed official `home_widget` release is available, record the precise remaining warning and upstream dependency as a blocker; do not suppress it or claim full warning clearance.

###   Step 3: Clear ARB untranslated-message and ICU warnings
All supported locale catalogs generate without untranslated-message or plural-overlap warnings, with placeholders and locale-specific meaning preserved.
- Complete every missing user-facing translation in `lib/l10n/app_*.arb`, including keys currently listed as pending or beta; retain a pending exemption only if it is proven not user-facing and documented.
- Correct Russian and Ukrainian ICU plural selectors to eliminate overlapping branches while preserving the correct locale-specific outputs for representative counts.
- Update `test/i18n_test.dart` and pending/beta key lists so missing strings cannot pass silently; generate localization accessors through `flutter gen-l10n` rather than manual edits.
- Run localization tests and check placeholder parity, plural branches, translated labels, and generator output across all supported catalogs.

###   Step 4: Verify the full cleanup and GymMane compatibility boundary
The cleanup is validated end-to-end, and shared-source edits are recorded as narrow, upstream-compatible deltas.
- Run the full Flutter suite, strict analyzer output review, localization generation, Android debug build, formatting check, and `git diff --check`.
- Confirm app settings, file-picker imports, sharing, and native widget behavior remain covered; inspect Android plugin warnings and distinguish fixed package releases from the externally blocked `home_widget` notice.
- Compare touched shared paths with GymMane and document any behavior-neutral changes suitable for upstream; do not edit the GymMane checkout or expand the work into unrelated synchronization.
- Report remaining external blockers and any unavailable platform validation explicitly; mark complete only when all locally resolvable diagnostics are clear.