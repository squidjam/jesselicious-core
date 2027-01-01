# Jesselicious Period Feature Port Tracking

This document tracks the two intentionally different deliverables: preserving the advanced period-care experience in Jesselicious and reducing Jesselicious to its maintainer-approved period-aware training scope.

## Baseline and Scope

- Jesselicious feature baseline: `C:\Projects\Jesselicious.worktrees\period-tracking-port`, branch `feat/period-tracking-port`, commit `a34794a`.
- Jesselicious comparison baseline: `origin/main` at `782a996`.
- Advanced Jesselicious worktree: `C:\Projects\jesselicious-core.worktrees\period-tracking-advanced`, branch `feat/period-tracking-advanced`, based on Jesselicious `afc00f2`.
- Jesselicious's baseline locale inventory is 22 ARB files: `ar`, `bn`, `de`, `en`, `es`, `fa`, `fr`, `hi`, `id`, `it`, `ja`, `ko`, `nl`, `pl`, `pt`, `ru`, `tr`, `uk`, `ur`, `vi`, `zh`, and `zh_Hant`. No locale file was added by the feature branch. Jesselicious's `TRANSLATING.md` documents English fallback for missing entries.
- The advanced Jesselicious worktree retains daily period wellbeing, product profiles/events and measured readings, fullness estimates/reminders, cycle-aware wellbeing/workout insights, calendar markers, and Progress charts.
- Jesselicious's reduced scope is an off-by-default General setting, manual or read-only Health Connect period dates, a separately opt-in future-date estimate, gated Home period cards and optional training advisory, subtle logged-period calendar cues, and Progress comparisons of existing workout performance. Home does not show a separate period-status banner. Workout-end energy/sleep remains workout-specific and unchanged.

## Stage Log

### Step 1 — Advanced worktree and scoped snapshot

- Created the linked worktree from Jesselicious `afc00f2` on `feat/period-tracking-advanced`.
- Snapshot allowlist: `lib/l10n/app_en.arb`, `lib/l10n/app_localizations.dart`, `lib/l10n/l10n.dart`, `lib/models/period.dart`, `lib/screens/period_calendar_screen.dart`, `lib/screens/progress_screen.dart`, `lib/state/period_state.dart`, `lib/services/period_insights.dart`, `lib/services/period_product_timer.dart`, `lib/services/tracking_reminder.dart`, `lib/widgets/period_insights_card.dart`, `lib/widgets/period_product_timer_card.dart`, `test/checkin_test.dart`, `test/period_calendar_test.dart`, `test/period_insights_test.dart`, and `test/period_product_timer_test.dart`.
- Jesselicious-specific showcase artifacts and unrelated dirty Jesselicious files were excluded from the snapshot.
- Validation: all 16 transferred feature files hash-match the source checkout; no unrelated files were transferred; and the original checkout's period/showcase status remained unchanged. `git diff --check` succeeded in the advanced worktree. No tests were run during this stage.

### Step 2 — Preserve and validate advanced Jesselicious feature

- Status: done.
- Added a Progress chart card with phase and cycle-day views for daily energy/sleep and workout-session energy/sleep/duration; values remain separate and charts display observation counts and association-only copy.
- `flutter gen-l10n` succeeded. English and Vietnamese include the feature strings; the other 20 locales retain Jesselicious/Jesselicious fallback behavior with 69 untranslated feature messages each.
- `flutter test test/period_insights_test.dart test/period_calendar_test.dart test/period_product_timer_test.dart test/checkin_test.dart`: 29 passed. `flutter analyze --no-fatal-infos` on 17 affected files exited 0 with no errors/warnings and 11 existing deprecation infos. `git diff --check` passed.
- Test output included non-fatal `path_provider.getApplicationCacheDirectory` missing-plugin warnings; no Android build was run in this stage.

### Step 3 — Restore Jesselicious locale, identity, and build boundaries

- Status: done.
- The localization directory retains the `origin/main` inventory (52 files including the original 22 ARBs); all 21 non-English ARBs match `origin/main`. Only `app_en.arb` contains feature additions, and `healthPeriodSources` now says “Jesselicious log.”
- `flutter gen-l10n` succeeded using the repository workflow. The generated Spanish class uses English fallback for new strings, including “Jesselicious log · Health Connect”; existing missing-message counts and Russian/Ukrainian ICU warnings were reported.
- Android build/toolchain files match `origin/main`; the manifest's only change is `READ_MENSTRUATION`. `HealthBridge.kt` still contains the original port's extra period paths and will be narrowed in Step 4.
- Period calendar/check-in tests: 20 passed. `git diff --check` passed; `pubspec.lock` was restored after dependency resolution touched it. No build was run in this stage.

### Step 4 — Reduce Jesselicious and verify maintainer behavior

- Status: done.
- Reduced Jesselicious `PeriodEntry`/`PeriodState` to start/end date ranges, with tracking disabled by default, legacy extra JSON ignored, and exported period state limited to the opt-in flag, read preference, and logged ranges. Manual dates and authorized Health Connect menstruation reads remain; the native bridge has no period write, flow-detail, or cervical-mucus path.
- Replaced the advanced period editor with the date-only calendar screen. The off-by-default consent toggle and conditional Period Log link are in Settings > General; Home keeps an optional shortcut; Calendar markers and the Progress comparison use recorded dates only.
- Progress compares average workout volume, working-set count, and duration for logged-period versus other workout dates, with session/day counts, missing-value handling, and copy clarifying that associations are not proof of cause and workout mix may affect comparisons. Existing workout-end energy/sleep check-ins remain session-specific and unchanged.
- Removed Jesselicious product profiles/events, fullness/timer/reminder services, daily wellbeing and phase/fertility UI/services, period-write APIs, and their obsolete tests. The showcase generator now creates 39 strength workouts and five date ranges across 91 days; session energy/sleep remains in the workout records. Its README marks old advanced screenshots as historical and not valid for the reduced branch.
- Localization audit: all 21 non-English ARBs match `origin/main`; only English feature source strings are added, with generated English fallback. The original 22-ARB inventory is unchanged. Android build files match `origin/main`; `AndroidManifest.xml` retains only the required `READ_MENSTRUATION` feature permission, and `pubspec.lock` was restored after test dependency resolution.
- Validation: the six-file focused Flutter suite passed 48 tests; after the final Progress disclaimer wording change, the period/date and insights suites passed 9 more tests, and the regenerated showcase import test passed. Targeted `dart analyze` exited 0 with 13 informational findings (12 current-SDK deprecations and one existing style info); `flutter gen-l10n` exited 0 with existing Russian/Ukrainian ICU warnings and documented English-fallback counts. Flutter tests also print the existing incompatible `medal3d.frag` SkSL warning and non-fatal Home-test workout-reminder initialization warnings.
- Baseline build limitation: `flutter build apk --debug` stops before compilation because the installed Flutter SDK requires Gradle 9.3.1 while Jesselicious `origin/main` pins Gradle 8.14.0.
- Local-only validation follow-up: after checkpointing feature changes, temporary uncommitted Android build edits used Gradle 9.3.1, AGP 9.1.1, Kotlin 2.4.10, the public `ApplicationExtension`/`kotlin.compilerOptions` DSL, and an after-evaluation `file_picker` compile-SDK override to 36. With those local-only edits, `flutter build apk --debug` succeeded. Flutter still warned that newer Gradle/AGP/Kotlin versions are recommended and that the app and plugins use the Kotlin Gradle Plugin. These edits are not part of the feature commits and must not be pushed.
- The native build exposed a missing `ZoneId` import still needed by existing Health Connect metrics; it was restored in the code-only commit `8d9a0f2`.

### Step 5 — Gate all period surfaces and add optional future-date estimates

- Status: done.
- The main period opt-in and conditional Period Log entry are in Settings > General, immediately after Features with AI. When disabled, the Home Cards visibility row and order item, Today banner, Progress comparison, and Period Log route are hidden; opt-out preserves recorded dates.
- Home’s Today banner appears during logged/imported ranges. Future windows have a separate off-by-default switch inside Period Log; estimates use logged start intervals and completed durations when available, with 28-day and 5-day fallbacks, and are labeled as estimates rather than medical/contraceptive guidance.
- The forecast preference is stored independently from period dates. `PeriodState` clears an active Period Log route on opt-out, and the app-shell route guard falls back to Home if the disabled route is reached directly.
- Localization: only `app_en.arb` contains new source strings; `flutter gen-l10n` succeeded and generated English fallback getters for the existing locales. Existing Russian/Ukrainian ICU warnings and untranslated-message counts remain.
- Validation: the four focused Flutter suites passed 56 tests; targeted `dart analyze` exited 0 with 10 informational SDK/deprecation or existing style notices; `git diff --check` passed.
- Deployment: `flutter build apk --debug` succeeded using the existing local-only Android toolchain overrides. A temporary debug `.periodport` application-ID suffix was removed from source after building; the APK installed and launched as `com.jesselicious.app.periodport` on the A35, with regular `com.jesselicious.app` still installed and existing PeriodPort data preserved. The build emitted existing Gradle/AGP/Kotlin compatibility and `medal3d.frag` SkSL warnings.
- Existing uncommitted local Android toolchain overrides and `artifacts/period-port-showcase/periodport-showcase-preferences.xml` were preserved; no feature commit or push was made.

### Step 6 — Prefer actual period starts over cycle forecasts

- Status: done.
- Confirmed `PeriodDateForecast.nextWindow()` derives its estimate from logged starts through the reference date, so a newly recorded actual start supersedes the old projected start and becomes the latest cycle anchor. `ongoingWindow()` remains independent and may show the estimated duration tail for an open period, as requested.
- Added regression coverage showing a prior January 29 projection is replaced by a February 20 next-cycle estimate after an actual January 26 start, while the open-period duration estimate still includes January 29. The calendar regression verifies the superseded start is no longer marked as a cycle forecast and the recalculated date is marked.
- Validation: `flutter test --no-pub test/period_date_forecast_test.dart test/period_calendar_test.dart` passed all 12 tests; `git diff --check` passed. No forecast implementation change was needed because the helper already used actual logged starts; this step adds regression protection.
- Existing uncommitted Android/tooling, localization, showcase, and other feature changes in the Jesselicious worktree were left untouched; no commit or push was made.

### Step 7 — Add optional active-period Home advice

- Status: done.
- Added a persisted `PeriodState` preference for the Home training advisory. It defaults on for users who opt into period tracking, while only an explicit off value is serialized; older saved period state loads with the default. The existing main opt-in remains off by default and continues to hide all period surfaces.
- Period Log places a separate show/hide control after the future-estimate setting (and near the Health Connect read control). Home displays the gentle training advisory directly below the Today card on mobile and desktop—not above or in place of it—and only during a logged period or an enabled estimated window; estimated dates use cautious “may be starting” wording.
- Localization source strings were added to English `app_en.arb` only; `flutter gen-l10n` succeeded using Jesselicious’s existing workflow. Existing untranslated-message counts and Russian/Ukrainian ICU plural warnings were reported.
- Validation: after correcting the advisory position and adding mobile/desktop geometry regressions, `flutter test --no-pub test/home_test.dart test/period_tracking_test.dart` passed all 53 tests. `git diff --check` passed for the changed implementation and tests; scoped IDE inspection reported no warnings, and the IDE build check succeeded with limited diagnostics.
- No build/tooling files were intentionally changed for this request, and no commit or push was made.

### Step 8 — Remove the Home period-status banner

- Status: done.
- Removed the separate logged/estimated period-status banner from both mobile and desktop Home. Logged dates, forecast calculations, calendar cues, Progress comparisons, General opt-in, and Period Log settings are unchanged.
- The independently toggleable training advisory remains below the Today card when it exists and remains driven by logged/estimated dates; Home tests continue covering its placement and setting gates.
- Updated regression assertions to require the status banner to be absent on logged and estimated dates in mobile and desktop layouts. The pre-fix regression run exposed the banner (3 expected assertion failures); after removal, `flutter test --no-pub test/home_test.dart` passed all 41 tests.
- `dart analyze lib/screens/home_screen.dart test/home_test.dart` exited 0 with three informational findings (existing Flutter Material deprecation notices and an existing style notice). `git diff --check` passed for the implementation, tests, and handoff document.
- No build/tooling changes, commit, push, deployment, or data changes were made.

## Change Groups

- Advanced Jesselicious: full period model/state/editor, daily wellbeing, product profiles/events, fullness estimate/reminders, cycle insights, calendar/Progress UI, generated localization, and focused tests.
- Reduced Jesselicious: date-range model/state, General opt-in settings, gated Home Cards/order and optional training advisory (no Home period-status banner), gated Progress comparisons, optional future-date estimate and advisory visibility in Period Log, date calendar and subtle markers, period-aware workout comparison card/service, read-only menstruation bridge/permission, English source strings with generated fallback, and focused tests/showcase data.
- Jesselicious restored to `origin/main`: Android application identity and all Gradle/AGP/Kotlin/compile-SDK configuration; all non-English ARB files. Period writes, cervical-mucus support, and advanced period UI/state/services/tests were removed; the old advanced screenshots remain archived and explicitly marked out of scope.

## Validation Record

Jesselicious reduced-scope evidence is recorded in Steps 4 and 5 above. The reduced feature is checkpointed in small, local commits `f069516`, `662f644`, `9d06faf`, `960bf62`, and `8d9a0f2`; the branch is not pushed. No new advanced-worktree tests were run during this Jesselicious reduction; its Step 2 results remain recorded above.