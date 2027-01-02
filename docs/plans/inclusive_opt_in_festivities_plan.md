# Inclusive, Opt-In Festivities Implementation Plan

## Document purpose

This is the implementation source of truth for adding diverse, inclusive, user-controlled festive
adornments to Jesselicious.

It is intentionally detailed enough for another coding agent to execute the feature without
guessing:

- what existing behavior must survive;
- the exact product rules;
- the proposed data and state contracts;
- the visual architecture and integration points;
- the migration and backup behavior;
- the localization, accessibility, motion and performance requirements;
- the required tests and stop conditions;
- the cultural-review gates that must happen before an observance ships.

The implementation must follow this plan in order. Do not treat an early slice as permission to
ship the complete feature. Each phase has its own acceptance gate.

## Executive decision

Build one reusable **Festivities and Adornments** platform, not a collection of
Christmas-specific patches.

The first release of the platform must:

1. be off by default;
2. require an explicit opt-in;
3. let the user enable individual packs;
4. support more than one enabled pack at the same time;
5. support packs with different date rules and visual identities;
6. let users edit a pack's active dates without implying identity or location;
7. support approved date/calendar variants where dates genuinely differ;
8. remain fully local and offline;
9. work in light, dark and AMOLED themes;
10. use Jesselicious colors and shapes, rather than GymMane branding;
11. honor operating-system and in-app reduced-motion preferences;
12. survive backup/export/import without silently enabling anything;
13. contain no hardcoded user-facing strings outside gen-l10n;
14. keep all raw colors, radii, curves and motion values in `lib/theme/**`;
15. include cultural review before any culturally or religiously significant pack is released.

Recommended initial pack set:

| Pack ID | Intended identity | Date policy source | Initial release note |
| --- | --- | --- | --- |
| `pride` | Pride ribbons, confetti and geometric rainbow accents | Versioned, reviewed date range | Candidate for first complete pack |
| `ramadan` | Quiet lantern/light accents; respectful, non-gamified presentation | Reviewed lunar date table | Must pass religious/cultural review |
| `diwali` | Light/diya-inspired accents and warm sparkle geometry | Reviewed regional date table | Must disclose regional/date assumptions |
| `easter` | Restrained spring/light geometry | Reviewed Western/Eastern date variants | Optional future pack; calendar variants required |
| `winter` | Non-denominational winter atmosphere | Fixed calendar range | Reuses infrastructure only, not Santa/Christmas behavior |
| `year_end` | Neutral New Year/year-recap celebration | Fixed calendar range | Optional; does not imply a religious holiday |

Christmas may be represented by a future `christmas` pack only if separately approved. Do not
silently classify all December/January decoration as Christmas, and do not reuse the word
`Christmas` for the feature-level setting.

## Current-state evidence

The repository state that motivated this plan is:

- `gymmane_sync_handoff.md` records a user-directed retirement of GymMane's holiday-specific
  snow, lights, Santa hat, shortcut, shake bridge and winter artwork.
- Twenty-five source rows for that Christmas-specific behavior are recorded as `EXCLUDED`.
- `lib/state/settings_state.dart` still contains `seasonalDecorations`.
- `lib/state/fit_state.dart` still reads/writes the legacy `seasonalSnowOff` backup field.
- `lib/l10n/app_en.arb` still contains `seasonalDecorationsSetting`, but the UI no longer consumes
  it.
- `lib/screens/settings_screen.dart` has no seasonal row.
- `lib/widgets/celebration.dart` always renders ordinary confetti. The legacy preference does not
  affect it.
- `test/settings_test.dart` proves the old preference survives backup and reset.
- `test/celebration_test.dart` proves the old preference does not suppress confetti.

Treat the legacy preference as a backup-compatibility concern only. It is not an approved consent
signal for this feature and must not automatically opt users into any new pack.

## Upstream mechanism to reuse

GymMane at `C:\Projects\GymMane` has useful implementation patterns, but its content and default
policy must not be copied.

Useful mechanisms:

- one central active-season gate in state;
- a versioned persisted opt-out flag;
- app-shell-owned background effects;
- catchers/caps for cards beneath a particle layer;
- card-local wrappers rather than modifying every card implementation;
- a separate profile/avatar adornment surface;
- lifecycle stop/resume and reduced-motion behavior;
- an injected date clock for deterministic date-boundary tests;
- RepaintBoundary use around animated custom painting;
- explicit fallback/cleanup if a particle simulation throws.

Patterns not to copy:

- the single `festiveOn` boolean;
- the Christmas-only `festiveSeasonOf` date function;
- December plus January 1-6 as the only active period;
- default-on behavior;
- the word "Christmas" as the settings label;
- Santa hat assets;
- the winter badge;
- using snow to replace ordinary confetti;
- direct references to raw `Color` values in feature painters;
- the Android accelerometer/shake bridge as a baseline requirement.

The new platform should be data-driven. A pack must not require a new boolean, a new shell branch,
or a new app-wide state getter every time another observance is added.

## Product rules

### Consent and defaults

1. New and existing users start with zero enabled packs.
2. The app must never infer religious belief, sexual orientation, nationality or identity from
   locale, language, region, profile data, health data or activity data.
3. A pack is shown only when:
   - the pack exists in the shipped catalog;
   - the user explicitly enabled it;
   - the resolved date source (year-specific user dates, recurring user dates, explicitly selected
     variant, or reviewed default) is active today;
   - the user has not disabled the visual layer globally.
4. A pack preview does not enable the pack.
5. Tapping a pack card must not enable it unexpectedly. Enabling uses the labeled switch only.
6. The setting copy must describe the feature as decoration. It must not imply participation,
   identity disclosure or a requirement to observe an event.
7. Do not create notifications, reminders, streaks, awards or health guidance from observance
   data.
8. No pack selection is sent to the server, analytics, backups from a third-party service or
   health platform. It remains part of the normal local backup because user settings are local
   app state.
9. Respect "no" visibly: a disabled pack contributes no particles, overlays, labels, card accents
   or avatar adornments.
10. Editing a pack's dates does not enable the pack, change the master switch or select the pack.
11. Location/city is never read from GPS, device locale or profile data. If a pack offers named
    city/calendar variants, the user explicitly selects one in Settings.
12. A user date override applies only to that pack and does not change catalog dates for other
    users or other packs.

### Sensitive-content boundary

Pack selection is a preference only. Do not:

- infer a pack from Ramadan fasting mode;
- infer Pride from profile details;
- infer Diwali from locale or device region;
- infer Christmas from winter or December;
- merge pack state into mood, period, nutrition, fasting, identity or journal state;
- expose pack selection to connected trainer, AI or server features.

### Cultural and religious safety

Ramadan:

- Do not present Ramadan as a generic party.
- Do not use mosque, Qur'an, prayer, food, fasting or religious-symbol imagery as a decorative
  joke.
- Do not gamify fasting, prayer or participation.
- Keep copy and visuals respectful and optional.
- Date tables must distinguish local sighting conventions where the reviewed date source requires
  it. If the app cannot represent that distinction honestly, label the date as approximate and
  allow the pack to be off.

Diwali:

- Do not claim a single exact date applies to every community or region.
- Explain the regional/date basis in the pack detail.
- Do not use sacred symbols or deities as ornament.
- Use abstract light and geometry, not copied religious iconography.

Pride:

- Pride is not a single culture or identity.
- Do not imply all LGBTQ+ people celebrate identically or that a user selecting this pack declares
  an identity.
- Avoid using the decoration as a marker of a user's account.
- Pride assets must be authored for the app and reviewed for legibility in grayscale and dark
  themes.

Easter:

- Easter does not have one universal date across Christian calendars.
- A catalog pack must use explicitly named reviewed variants, for example Western and Eastern.
- Never silently select a calendar from locale, country, church attendance or any profile field.
- User-edited exact dates are supported for the current year when the relevant local convention is
  not represented by a reviewed variant.
- A recurring Easter date must be clearly marked as a user choice; the app must not describe it as
  an authoritative Easter date.

Winter:

- Do not use Santa, a Christmas tree, nativity symbols or a cross.
- Use snow, stars and geometric seasonal motifs only.

General:

- A pack is blocked from release until a named reviewer with relevant cultural knowledge approves
  its names, descriptions, dates, imagery and motion.
- If a date source or cultural review is unavailable, ship the platform with no unreconciled pack.
  Do not invent dates to meet a release.

## User experience

### Settings entry

Add a `Festivities and adornments` row to `Settings > General`.

Expected screen behavior:

1. The row shows an icon, localized title and a secondary summary.
2. Summary is:
   - `Off` when no pack is enabled;
   - a pack name when exactly one pack is enabled;
   - `2 selected` (ICU plural) when more than one is enabled.
3. Tapping the row opens a bottom sheet on mobile and the normal settings detail panel on desktop.
4. Opening the page does not enable anything.

### Festivities settings page

The page contains, in this order:

1. A short explanation:
   "Choose optional decorations for occasions you enjoy. Nothing is selected based on your
   identity, religion, location or app data."
2. A master `Show festivities` switch.
   - Default: off.
   - Turning it off keeps selected pack IDs but removes every effect immediately.
   - Turning it back on restores the selected pack IDs.
3. A `Pack visibility` section containing one card per shipped pack.
4. Each pack card contains:
   - pack icon;
   - localized pack name;
   - localized one-sentence description;
   - localized active-period summary;
   - a small animated/static preview;
   - a labeled switch;
   - the current date source (`Default`, `Barcelona`, `Western calendar`, `My dates`);
   - a `Dates` action.
5. A reduced-motion note:
   "Your device's reduced-motion setting replaces moving decorations with static accents."
6. A reset action:
   - resets selected pack IDs;
   - clears selected variants and all recurring/year-specific date overrides;
   - resets the master switch to off;
   - does not remove legacy backup fields;
   - asks no destructive confirmation because this resets only appearance preferences.

Example state:

```text
Show festivities                 [ON]

Pride                            [ON]
  Ribbon accents and bright geometric confetti
  Usually active: 1-30 June
  [static preview]

Ramadan                          [OFF]
  Quiet lantern-light accents
  Dates are supplied in a reviewed annual table
  [Learn about dates]  [static preview]

Diwali                           [OFF]
  Warm light and sparkle accents
  Dates and regional notes are reviewed for each release
  [Learn about dates]  [static preview]
```

Do not show a "recommended" pack based on locale, device region, GPS or inferred identity.

### Editable dates

Every shipped pack supports date customization unless its cultural review explicitly says a
customization would be misleading. The editor is opened from the pack's `Dates` action.

The page must distinguish:

1. **Reviewed catalog defaults**
   - The global/default dates maintained by the project.
   - The source and last review information are visible.
2. **Reviewed variants**
   - Explicitly named alternatives maintained in the catalog.
   - Examples: `Barcelona`, `London`, `Western Christian calendar`,
     `Eastern Christian calendar`.
   - Variants are selected by the user; they are never auto-selected.
3. **My dates**
   - A user-defined date source.

`My dates` supports two scopes:

| Scope | Use case | Storage | Behavior |
| --- | --- | --- | --- |
| This year | Easter or a one-off local observance whose dates changed | Year-specific inclusive ranges | Highest precedence for that year; expires naturally in later years |
| Every year | A stable local Pride schedule | Recurring month/day ranges | Applies only where no year-specific override exists |

The date editor must provide:

- a source selector: `Use default dates`, `Choose a reviewed variant`, `Set my dates`;
- when `Set my dates` is selected, a scope selector: `This year` or `Every year`;
- inclusive start and end date controls;
- support for more than one range in the same scope;
- a cross-year range, displayed and validated as two dates with the year shown for a year-specific
  edit and as month/day recurrence for an every-year edit. A year-specific cross-year edit is split
  into one stored segment for each touched year; the UI still presents it as one draft range;
- a local preview sentence such as “Active 18 July through 22 July”;
- `Reset to default` / `Clear my dates`;
- `Cancel` and `Save`;
- no auto-save from an invalid or incomplete draft.

Important UX constraints:

- Opening the editor never enables the pack.
- Editing an inactive pack leaves it inactive after save.
- Selecting a reviewed variant keeps pack selection but changes dates.
- Selecting `Use default dates` or a reviewed variant clears both kinds of user date override for
  that pack. This avoids a hidden custom range taking precedence over the visible source.
- Saving a year-specific `My dates` override may retain the selected variant as the fallback for
  other years. Saving recurring `My dates` overrides the fallback in all years.
- A year-specific override for 2027 takes precedence over a recurring override for that same year.
- A year-specific override also takes precedence over the selected catalog variant.
- A recurring override applies in any year without a year-specific override.
- With no user override, the selected reviewed variant applies; with no variant, the pack default
  applies.
- If a user wants decorations for two different regional observances of the same visual pack,
  they use multiple ranges rather than duplicate pack toggles.
- A saved range must never be silently interpreted in a different calendar system.

For complex movable observances such as Easter:

- the reviewed catalog may provide Western and Eastern calendar variants;
- the variant/date source must be named clearly in the editor;
- the user may replace either variant with exact “This year” dates;
- do not expose a raw “calculate Easter” algorithm in UI or invent a local convention;
- if the current year has no reviewed catalog date and no user override, the pack is inactive and
  the settings page explains that dates are unavailable.

### Live rendering behavior

With no active pack:

- the app is visually unchanged from today;
- confetti remains ordinary confetti;
- no new allocation, ticker, asset load or native channel is started.

With one active pack:

- the shell may show its global edge/background effect;
- designated cards may receive its `cardAccent` adornment;
- the profile area may receive its `profileAccent`;
- award/generic celebrations use its effect palette if the selected presentation supplies one.

With overlapping active packs:

- A single primary shell decoration is chosen deterministically.
- All selected overlapping packs remain visible in the settings summary.
- Card accent and celebration palettes may cycle between the packs deterministically by stable
  content seed.
- Do not stack multiple full-screen particle systems.

Deterministic primary selection:

1. user-defined priority if one is added later;
2. otherwise sort by `FestivityPack.priority`;
3. break ties by stable `pack.id` lexical order.

Deterministic per-card selection:

```dart
final active = resolver.activePacks(now, settings);
final index = stableHash(cardSeed) % active.length;
final pack = active[index];
```

Never use random selection for which pack is assigned. Randomness may be used only for individual
particle motion after the pack identity is fixed.

### Surface matrix

This matrix is normative. A coding agent must not add effects to other surfaces unless the plan is
updated.

| Surface | Normal state | Active pack state | Suppression rules |
| --- | --- | --- | --- |
| App shell/background | unchanged | low-density edge effect only | off on session route, keyboard visible, modal/sheet over app, desktop wide mode unless later approved |
| Home header | "Today" remains unchanged | optional small pack badge beside existing header | no replacement of date label |
| Home cards | unchanged | edge/corner ornament on allowed wrapper cards | never cover content or touch targets |
| Progress cards | unchanged | edge ornament on 1-2 selected cards | not on charts/data regions |
| Exercises cards | unchanged | optional sparse corner marker | not on every row |
| Profile avatar/shelf | unchanged | pack-specific non-hat corner or shelf accent | does not alter identity photo |
| Award celebration | standard confetti | pack-aware burst/palette if pack supplies one | never replace haptics; reduced motion has no overlay |
| Recap | existing recap | pack accent at page margin | no automatic shortcut/popup |
| Settings | normal | only settings preview cards | global effect suppressed while settings sheet is open |
| Active workout | normal | no global decoration | must stay distraction-free |
| Notes/Nutrition/Health/Period data | normal | no data-dependent decoration | never infer identity, condition or belief |

The active workout exclusion is mandatory. The feature exists for delight outside a high-attention
training moment.

## Architecture

### Dependency rule

The following dependency direction is required:

```text
lib/models/festivity.dart
    |
    v
lib/catalog/festivities.dart
    |
    v
lib/state/festivity_state.dart
    |
    +--------------------------+
    v                          v
lib/widgets/festivities/       lib/screens/festivities_screen.dart
    |                          |
    +------------+-------------+
                 v
           app_shell / home / progress / profile / celebration
```

The models and catalog must not import Flutter UI types, `BuildContext`, `Color`, widgets or
localizations.

`lib/theme/festivity_theme.dart` depends on `FestivityPackId` and `GymColors`, and owns visual
tokens. Widgets depend on both the theme and the resolver.

### Proposed files

Create:

```text
lib/models/festivity.dart
lib/catalog/festivity_catalog.dart
lib/state/festivity_state.dart
lib/services/festivity_resolver.dart
lib/theme/festivity_theme.dart
lib/screens/festivities_screen.dart
lib/widgets/festivities/festivity_date_editor.dart
lib/widgets/festivities/festivity_preview.dart
lib/widgets/festivities/festivity_scope.dart
lib/widgets/festivities/festivity_adornment.dart
lib/widgets/festivities/festivity_particles.dart
lib/widgets/festivities/festivity_badge.dart
test/festivity_model_test.dart
test/festivity_resolver_test.dart
test/festivity_settings_test.dart
test/festivity_date_editor_test.dart
test/festivity_backup_test.dart
test/festivity_app_test.dart
test/festivity_accessibility_test.dart
test/festivity_motion_test.dart
test/festivity_goldens_test.dart
assets/festivities/pride/
assets/festivities/ramadan/
assets/festivities/diwali/
assets/festivities/winter/
assets/festivities/year_end/
assets/festivities/README.md
```

Modify:

```text
lib/state/fit_state.dart
lib/state/settings_state.dart
lib/state/fit_state.dart: FitState mixin list
lib/state/fit_state.dart: backup load/save/reset
lib/screens/settings_screen.dart
lib/app/app_shell.dart
lib/screens/home_screen.dart
lib/screens/progress_screen.dart
lib/screens/profile_screen.dart
lib/widgets/profile_avatar.dart
lib/widgets/celebration.dart
lib/l10n/app_en.arb
all remaining lib/l10n/app_*.arb files
pubspec.yaml
test/backup_complete_test.dart
```

Only create a new screen or widget if the existing implementation cannot be extended by wrapping
the current child. Prefer wrappers and composition over duplicating current screen code.

### Model contract

`lib/models/festivity.dart` must define value objects with no Flutter imports:

```dart
enum FestivityPackId { pride, ramadan, diwali, easter, winter, yearEnd }

enum FestivityParticleKind { none, confetti, lights, petals, stars, snow }

sealed class FestivityDateRule {
  const FestivityDateRule();
}

class FixedAnnualDateRange extends FestivityDateRule {
  const FixedAnnualDateRange({
    required this.startMonth,
    required this.startDay,
    required this.endMonth,
    required this.endDay,
  });

  final int startMonth;
  final int startDay;
  final int endMonth;
  final int endDay;
}

class FestivityDateRange {
  const FestivityDateRange({
    required this.start,
    required this.end,
  });

  final String start; // canonical YYYY-MM-DD
  final String end;   // canonical YYYY-MM-DD, inclusive
}

class ReviewedAnnualDateRanges extends FestivityDateRule {
  const ReviewedAnnualDateRanges(this.ranges);

  final List<FestivityDateRange> ranges;
}

class FestivityDateVariant {
  const FestivityDateVariant({
    required this.id,
    required this.dateRule,
  });

  final String id;
  final FestivityDateRule dateRule;
}

class FestivityPack {
  const FestivityPack({
    required this.id,
    required this.priority,
    required this.dateRule,
    this.dateVariants = const [],
    required this.particleKind,
    required this.supportsAvatarAccent,
    required this.supportsShelfAccent,
    required this.supportsCardAccent,
    required this.supportsCelebrationPalette,
  });

  final FestivityPackId id;
  final int priority;
  final FestivityDateRule dateRule;
  final List<FestivityDateVariant> dateVariants;
  final FestivityParticleKind particleKind;
  final bool supportsAvatarAccent;
  final bool supportsShelfAccent;
  final bool supportsCardAccent;
  final bool supportsCelebrationPalette;
}
```

Rules:

- `start` and `end` are canonical `YYYY-MM-DD` strings in catalog data. Parse once into a pure
  value object for resolver tests; do not persist date fields in user backup state.
- Do not store `Color`, `IconData`, ARB strings, asset bytes or Flutter `DateTime` in the model.
- `FestivityPackId` has stable enum/string wire IDs. The enum name may change, but the wire ID may
  not. Use an extension for `wireId`.
- Unknown wire IDs are ignored; the decoder must never throw or enable an unknown pack.
- A `ReviewedAnnualDateRanges` list with no entries means "not available", not "active all year".
- A fixed annual range uses integer month/day values and is instantiated for the current year by
  the resolver. A fixed range that crosses a year boundary is allowed and must be tested.
- `FestivityDateVariant.id` is a stable wire ID, never display text. User-facing labels come from
  localization keys derived through an explicit UI adapter.
- A variant is an approved date alternative, not a geographic inference. The catalog may contain
  IDs such as `barcelona`, `london`, `western`, or `eastern`, but the UI still requires explicit
  user selection.
- A pack's `dateRule` remains its default. Variants never replace the default globally.
- The model uses `const` constructors and final fields but imports no Flutter UI annotation. If an
  immutability annotation is desired, use the project's already-declared non-Flutter metadata
  package; do not import `package:flutter/foundation.dart` into the pure model.

Suggested wire IDs:

```text
pride
ramadan
diwali
easter
winter
year_end
```

### Catalog contract

`lib/catalog/festivity_catalog.dart` contains only shipped pack definitions and date tables.

Requirements:

- The catalog is `const` and immutable.
- Every pack starts with an explicit priority.
- A movable observance uses a reviewed annual range table.
- A location/calendar-dependent observance may expose reviewed `dateVariants`. Variant IDs must be
  stable and the dates/source metadata must be reviewed.
- The range table covers complete shipped years and is accompanied by an `assets/festivities`
  metadata note explaining:
  - the source/authority reviewed;
  - the region or convention and, for variants, the exact variant ID;
  - the generation/review date;
  - known uncertainty;
  - reviewer names or approval references.
- The application does not perform network lookups or silently calculate a religious date.
- If a user's date is outside the covered year range, the pack is inactive with no error UI. The
  setting detail may say dates are not yet available for the current year.

Illustrative structure:

```dart
const festivityCatalog = [
  FestivityPack(
    id: FestivityPackId.pride,
    priority: 10,
    dateRule: FixedAnnualDateRange(
      startMonth: 6,
      startDay: 1,
      endMonth: 6,
      endDay: 30,
    ),
    dateVariants: [
      FestivityDateVariant(
        id: 'barcelona',
        // Reviewed annual dates; keep empty until approved.
        dateRule: ReviewedAnnualDateRanges([]),
      ),
      FestivityDateVariant(
        id: 'london',
        // Reviewed annual dates; keep empty until approved.
        dateRule: ReviewedAnnualDateRanges([]),
      ),
    ],
    particleKind: FestivityParticleKind.confetti,
    supportsAvatarAccent: true,
    supportsShelfAccent: true,
    supportsCardAccent: true,
    supportsCelebrationPalette: true,
  ),
  FestivityPack(
    id: FestivityPackId.ramadan,
    priority: 20,
    // Keep this empty until the reviewed calendar table is approved.
    // An empty reviewed table is intentionally inactive and safe.
    dateRule: ReviewedAnnualDateRanges([
      // Add only approved canonical YYYY-MM-DD ranges here.
    ]),
    particleKind: FestivityParticleKind.lights,
    supportsAvatarAccent: true,
    supportsShelfAccent: true,
    supportsCardAccent: true,
    supportsCelebrationPalette: false,
  ),
];
```

`FixedAnnualDateRange` is evaluated for the requested civil year without persisting a derived
year. `ReviewedAnnualDateRanges` uses only the exact listed dates. If an observance crosses a year
boundary, represent every active segment explicitly and test both years.

### Resolver contract

Create `lib/services/festivity_resolver.dart` as pure code.

The pure date configuration object is part of the model contract:

```dart
class FestivityRecurringDateRange {
  const FestivityRecurringDateRange({
    required this.startMonth,
    required this.startDay,
    required this.endMonth,
    required this.endDay,
  });

  final int startMonth;
  final int startDay;
  final int endMonth;
  final int endDay;
}

class FestivityDateConfiguration {
  const FestivityDateConfiguration({
    this.selectedVariants = const {},
    this.recurringOverrides = const {},
    this.annualOverrides = const {},
  });

  final Map<String, String> selectedVariants;
  final Map<String, List<FestivityRecurringDateRange>> recurringOverrides;
  final Map<String, Map<int, List<FestivityDateRange>>> annualOverrides;
}
```

Map keys are pack wire IDs. The type is immutable by convention and may wrap unmodifiable maps in
the production implementation. It stores no `DateTime`, UI labels or inferred location.

Required API:

```dart
class FestivityResolver {
  const FestivityResolver(this.catalog);

  final List<FestivityPack> catalog;

  List<FestivityPack> activePacks({
    required DateTime date,
    required bool masterEnabled,
    required Set<FestivityPackId> enabledPackIds,
    required FestivityDateConfiguration dateConfiguration,
  });

  FestivityPack? primaryPack({
    required DateTime date,
    required bool masterEnabled,
    required Set<FestivityPackId> enabledPackIds,
    required FestivityDateConfiguration dateConfiguration,
  });

  FestivityPack packForSeed({
    required DateTime date,
    required bool masterEnabled,
    required Set<FestivityPackId> enabledPackIds,
    required FestivityDateConfiguration dateConfiguration,
    required Object seed,
  });
}
```

Rules:

1. Date comparisons use the calendar date in local civil time; strip time-of-day.
2. A date at `start` or `end` is active.
3. `masterEnabled == false` returns an empty list.
4. Unknown/duplicate enabled IDs are harmless.
5. Date overrides are resolved without reading locale, GPS, timezone region or profile data. The
   caller supplies `FestivityDateConfiguration`; the resolver has no other user input.
6. Active packs are sorted by priority, then stable wire ID.
7. `primaryPack` is the first active pack.
8. `packForSeed` hashes a stable seed using a deterministic implementation. Do not use
   `String.hashCode`, because it is not an acceptable persisted/cross-platform contract.
9. Date resolution precedence is:
   1. year-specific user ranges for the requested civil year;
   2. user's recurring month/day ranges;
   3. explicitly selected reviewed variant;
   4. pack default.
10. An empty user override list is not stored; setting an empty list deletes that override and
    exposes the next source. An empty *catalog/variant* range list means dates are unavailable and
    does not fall through to another catalog source.
11. Multiple ranges are merged only for containment/display. Overlapping or adjacent ranges do
    not change the underlying saved source.
12. A malformed catalog range throws in a catalog validation test, not in the rendering path.
   Startup/runtime can skip an invalid range and report through the existing project-standard
   explicit error/logging path; do not silently substitute the previous year.

Use an injectable clock. The state should expose:

```dart
DateTime Function() festivityNow = DateTime.now;
```

Test code may replace this, and production code must not otherwise call `DateTime.now()` directly
for festivity activity.

### State and persistence

Add `lib/state/festivity_state.dart` as `part of 'fit_state.dart';`.

Required state:

```dart
mixin FestivityState on FitCore {
  bool festivitiesEnabled = false;
  final Set<String> enabledFestivityIds = {};
  final Map<String, String> selectedFestivityDateVariants = {};
  final Map<String, List<FestivityRecurringDateRange>> recurringFestivityDates = {};
  final Map<String, Map<int, List<FestivityDateRange>>> annualFestivityDates = {};

  Set<FestivityPackId> get enabledFestivityPackIds => ...
  FestivityDateConfiguration get festivityDateConfiguration => ...

  void setFestivitiesEnabled(bool on) { ... }
  void setFestivityPackEnabled(FestivityPackId id, bool on) { ... }
  // Selecting default (null) or a variant clears this pack's user date overrides.
  void setFestivityDateVariant(FestivityPackId id, String? variantId) { ... }
  void setFestivityRecurringDates(
    FestivityPackId id,
    List<FestivityRecurringDateRange> ranges,
  ) { ... }
  void setFestivityAnnualDates(
    FestivityPackId id,
    int year,
    List<FestivityDateRange> ranges,
  ) { ... }
  void clearFestivityDateOverrides(FestivityPackId id) { ... }
  void clearFestivityPreferences() { ... }
}
```

State names are exact enough for implementation, but the agent may use established project naming
conventions as long as behavior is identical.

When a recurring override is saved, a previously selected variant remains as a fallback only if
the recurring override is later cleared. When a year-specific override is saved, the variant is
the fallback for years without an annual or recurring override.
Passing an empty list to either custom-date setter removes that scope's override rather than
serializing an empty source.

Persistence schema:

```json
{
  "festivities": {
    "version": 1,
    "enabled": false,
    "packs": ["pride", "ramadan"],
    "datePreferences": {
      "pride": {
        "variant": "barcelona",
        "recurring": [
          {
            "startMonth": 7,
            "startDay": 18,
            "endMonth": 7,
            "endDay": 22
          }
        ],
        "annual": {
          "2027": [
            {
              "start": "2027-07-20",
              "end": "2027-07-25"
            }
          ]
        }
      },
      "easter": {
        "variant": "western"
      }
    }
  }
}
```

Serialization rules:

1. Always write `festivities.version` when any part of the feature's state is present.
2. Write `enabled` as a boolean.
3. Write sorted stable wire IDs, deduplicated.
4. Read only known pack IDs.
5. Read only known variant IDs for the referenced pack.
6. Date numbers must use canonical integer month/day values or canonical `YYYY-MM-DD` strings.
7. Reject an invalid, reversed or excessively broad range before persistence:
   - year-specific date ranges must be in their stated year; serialize a cross-year draft as
     separate yearly segments rather than storing an end date in a different year;
   - month/day values must form a real date in a leap year;
   - a range cannot exceed 366 days;
   - at most 8 ranges per scope;
   - at most 10 years of year-specific overrides are retained.
8. Deduplicate identical ranges and sort ranges by start value. Do not silently merge adjacent
   ranges in storage; merging is a resolver/display optimization only.
9. Unknown pack IDs, unknown variant IDs, invalid dates and malformed range entries are removed
   individually. If the outer `festivities` object is valid, valid unrelated pack preferences
   survive. If the outer object itself is malformed, fail closed for the whole feature.
10. A malformed `festivities` object fails closed for the feature:
   - `enabled = false`;
   - no selected packs;
   - no date preferences;
   - preserve the rest of the backup.
11. Unsupported future version fails closed without deleting the unrelated backup data.
12. `resetAllData()` resets `enabled = false`, clears pack IDs and clears all date preferences.
13. Existing `seasonalDecorations` and `seasonalSnowOff` remain intact for old backup compatibility.
14. Do not migrate `seasonalDecorations == true` into any new selection. That true value predates
   explicit cultural consent for this platform.
15. A backup made by an old app without `festivities` loads with the new defaults: off and empty.
16. Resetting one pack's dates must not clear that pack's enabled state.
17. Clearing all festivities clears date preferences as part of the appearance reset.

Update `FitState`:

```dart
class FitState extends FitCore
    with
        ToolsState,
        LibraryState,
        SettingsState,
        FestivityState,
        ...
```

Ordering matters if the new mixin calls `SettingsState` or `FitCore`. Keep dependencies explicit:

```dart
mixin FestivityState on FitCore, SettingsState {
```

If the feature only needs core persistence/listeners, prefer `on FitCore` and avoid coupling to
settings UI.

`fit_state.dart` is the library that includes parts. Add:

```dart
part 'festivity_state.dart';
```

The agent must then wire load, save and reset in the existing backup flow. Do not create a second
settings store, SharedPreferences entry point or custom backup file.

### Theme contract

Create `lib/theme/festivity_theme.dart`.

Raw visual values belong only in `lib/theme/**`.

The feature's theme data must be represented by semantic slots, not a static static-color lookup in
a widget:

```dart
@immutable
class FestivityTheme extends ThemeExtension<FestivityTheme> {
  const FestivityTheme({
    required this.pride,
    required this.ramadan,
    required this.diwali,
    required this.easter,
    required this.winter,
    required this.yearEnd,
    required this.motion,
  });

  FestivityVisualStyle styleFor(FestivityPackId id);
}
```

Suggested semantic visual style:

```dart
class FestivityVisualStyle {
  const FestivityVisualStyle({
    required this.primary,
    required this.secondary,
    required this.highlight,
    required this.soft,
    required this.onPrimary,
    required this.strokes,
    required this.icons,
  });

  final Color primary;
  final Color secondary;
  final Color highlight;
  final Color soft;
  final Color onPrimary;
  final FestivityStrokeTokens strokes;
  final FestivityIconTokens icons;
}
```

Do not call these fields `rainbow`, `gold`, `green` or another appearance name. The widget reads
the semantic role from the active pack's style.

Theme requirements:

1. Add a hand-authored `FestivityTheme` extension for light, dark and AMOLED.
2. Implement `copyWith` and `lerp`.
3. If a value cannot interpolate, deliberately snap at `t < 0.5` and comment why.
4. Resolve the extension at widget build time with an asserting `of(context)`.
5. A `CustomPainter` receives resolved colors and dimensions in its constructor. It must never
   read `Theme.of(context)` or `BuildContext` in `paint`.
6. Do not use raw `Color`, `Colors.*`, `Curves.*`, `Duration(...)`, `BorderRadius.circular(...)`
   or font-size literals in feature widget files.
7. Existing `GymColors` remains the source for ordinary app surfaces and typography colors.
8. Add semantic motion tokens for duration, density, sway and enter/exit curves to the theme
   directory. Widgets must not choose their own animation durations.

### Adornment wrapper

Create `lib/widgets/festivities/festivity_adornment.dart`.

The wrapper accepts:

```dart
class FestivityAdornment extends StatelessWidget {
  const FestivityAdornment({
    required this.child,
    required this.seed,
    this.surface = FestivitySurface.card,
    this.clip = true,
    super.key,
  });

  final Widget child;
  final Object seed;
  final FestivitySurface surface;
  final bool clip;
}
```

Expected behavior:

- If no pack is active, return `child` exactly, with no extra state/ticker/allocation-heavy
  subtree.
- Otherwise paint a small edge/corner accent using the selected pack.
- Use a `CustomPainter` with resolved theme snapshots.
- Use `RepaintBoundary` when the accent animates.
- Do not wrap a `Row`, `Text`, icon or control in a manner that changes baseline/layout.
- The underlying child's hit tests remain unchanged.
- When `clip == true`, accent pixels must not escape the card's geometry.
- When `clip == false`, leave enough parent padding so hard shadows do not clip.

Integrate at first only:

1. one Home summary card;
2. one Progress summary card;
3. one profile shelf;
4. one preview settings card.

Do not decorate every card on first delivery. Visual restraint is an acceptance criterion.

### Global scope

Create `lib/widgets/festivities/festivity_scope.dart`.

Its purpose is to compute once:

```dart
FestivityScene(
  activePacks: ...,
  primaryPack: ...,
  motion: FestivityMotion.full | FestivityMotion.static,
)
```

and make it available to descendants.

The scene is an inherited/theme-like widget, not a second global singleton. If the existing app
already listens to `fit` at the shell level, the scope may be rebuilt from the existing listener
without adding a parallel notification loop.

The scene must be absent/empty if:

- master is off;
- enabled set is empty;
- no date is active;
- the route is active workout;
- keyboard is open;
- a settings festivity sheet is already presenting its own preview.

Do not make the resolver call user state or current date on every `paint`.

### App shell effect

Update `lib/app/app_shell.dart` with one feature-owned overlay:

```text
Stack
  background
  app background
  app screen
  festivity shell particles (if active)
  navigation
  award celebration
```

Requirements:

1. The particle system is a child of `RepaintBoundary`.
2. It is `IgnorePointer`.
3. It is absent on wide/desktop layouts until a separate desktop review.
4. It is absent while `viewInsets.bottom >= 60`.
5. It is absent while `fit.route == 'session'`.
6. It is absent while a sheet is obscuring most of the app.
7. It has a strict maximum particle count from theme tokens.
8. It uses one ticker, not one ticker per particle.
9. It pauses on inactive/paused lifecycle state.
10. It disposes its ticker and observers.
11. It never catches or sweeps particles in this first phase; that is GymMane complexity that is not
    necessary for an inclusive MVP.
12. It does not use the accelerometer, a MethodChannel or any platform permission.
13. If data is invalid, it renders nothing and reports explicitly through the existing logging
    convention, not a silent success fallback.

Suggested initial particle behavior:

| Pack | Shape | Motion | Density |
| --- | --- | --- | --- |
| `pride` | tiny abstract ribbons, dots, quadrilaterals | slow downward/diagonal drift | low |
| `ramadan` | tiny lantern-like light glows, no religious text | slow pulse and drift | very low |
| `diwali` | abstract diya-light and sparkle geometry, no deity/sacred mark | sparse upward sparkle | very low |
| `winter` | geometric snowflake-like dots | slow snow drift | low |
| `year_end` | ordinary confetti fragments | light upward/burst drift | medium only around header |

The agent may simplify all initial particles to generic confetti geometry if pack-specific art is
not approved, but must not substitute culturally specific imagery.

### Card adornments

Use `FestivityAdornment` as a child wrapper:

```dart
FestivityAdornment(
  seed: 'home-progress-card',
  child: existingCard,
);
```

The wrapper must:

- preserve card semantics and focus;
- preserve hit-test geometry;
- preserve existing card dimensions;
- preserve `const` use of the child where possible;
- not inspect the content of health, period or nutrition data;
- not alter the data visualization.

### Profile integration

Use a corner accent or shelf accent, not a religious or identity-defining avatar overlay.

Do:

- add pack-colored abstract corner marks;
- add subtle shelf lights behind medals;
- preserve the original profile photo bytes and crop;
- ensure the accent is hidden if the profile image fails.

Do not:

- place a hat, headwear or clothing on the profile;
- render a Pride marker as part of the person's identity;
- save decoration state into the profile model.

### Celebrations

Keep ordinary confetti as the default.

Update `lib/widgets/celebration.dart` with an optional scene lookup:

```dart
final pack = FestivityResolver...;
final colors = pack == null ? gc.celebrationColors : festivityTheme.styleFor(pack.id).celebration;
```

Rules:

1. The global haptic sequence remains unchanged.
2. If reduced motion is active, no overlay is mounted, matching today's behavior.
3. The old `seasonalDecorations` flag has no role in celebrations.
4. A pack may change the palette/shape style only if its catalog flag allows it.
5. Default ordinary confetti is a non-regression feature and always available.
6. Do not replace award meaning or copy with holiday copy.

## Assets

### Asset policy

Use authored abstract geometry before asset-heavy decoration. A pack must not require an image for
every date/screen.

All assets must have:

- a clear license or creation statement;
- an app-owned name;
- a corresponding entry in `assets/festivities/README.md`;
- no external URL fetched at runtime;
- no embedded prompt, EXIF profile information or sensitive metadata.

Suggested structure:

```text
assets/festivities/
  README.md
  pride/
    ribbon_corner.webp
  ramadan/
    light_corner.webp
  diwali/
    sparkle_corner.webp
  winter/
    ice_corner.webp
  year_end/
    confetti_corner.webp
```

Do not copy GymMane's `assets/seasonal/bulb_*.webp` or `santa_hat.webp`.

### Asset gating

Before a pack is enabled in the catalog:

1. Asset dimensions and bytes are reviewed.
2. The image has an approved license or is original.
3. Asset decode tests pass on the test bundle.
4. Missing-asset fallback is tested.
5. The pack still renders a non-blank static accent if the image fails.
6. Every asset is registered through the feature directory in `pubspec.yaml`.

Prefer `CustomPainter` for simple lines/shapes so there are fewer binary files and less memory.

## Localization

The app uses `gen-l10n` with `app_en.arb` as the template and `nullable-getter: false`.

### Required generic strings

Add to `app_en.arb` first, with typed metadata and translator descriptions:

```text
festivitiesSetting
festivitiesSettingHint
festivitiesTitle
festivitiesExplanation
festivitiesMaster
festivitiesMasterHint
festivitiesSelectedCount
festivitiesPackDates
festivitiesLearnAboutDates
festivitiesReducedMotionHint
festivitiesReset
festivitiesResetDone
festivitiesPreviewLabel
festivitiesEnablePack
festivitiesDisablePack
festivitiesDatesUnavailable
festivitiesPreviewOnly
festivitiesDates
festivitiesDatesSource
festivitiesDatesUseDefault
festivitiesDatesChooseVariant
festivitiesDatesSetMine
festivitiesDatesThisYear
festivitiesDatesEveryYear
festivitiesDatesAddRange
festivitiesDatesRemoveRange
festivitiesDatesStart
festivitiesDatesEnd
festivitiesDatesSave
festivitiesDatesCancel
festivitiesDatesReset
festivitiesDatesInvalid
festivitiesDatesCrossYear
festivitiesDateSourceDefault
festivitiesDateSourceVariant
festivitiesDateSourceRecurring
festivitiesDateSourceAnnual
```

Every key must be added to every shipped locale with real reviewed translation and the same
placeholder names.

Do not use one English sentence assembled from fragments. Use ICU messages for counts:

```json
{
  "festivitiesSelectedCount": "{count, plural, =0{Off} =1{1 selected} other{{count} selected}}",
  "@festivitiesSelectedCount": {
    "description": "Summary shown for the user's explicitly selected decoration packs.",
    "placeholders": {
      "count": { "type": "int" }
    }
  }
}
```

### Required pack-specific strings

For each pack:

```text
festivityPrideName
festivityPrideDescription
festivityPrideDates
festivityPrideCulturalNote
```

Equivalent keys are required for `Ramadan`, `Diwali`, `Easter`, `Winter` and `YearEnd`.

Reviewed variants need explicit localization keys. Names must be neutral and precise:

```text
festivityPrideVariantBarcelona
festivityPrideVariantLondon
festivityEasterVariantWestern
festivityEasterVariantEastern
```

Do not construct a variant label from a city code or calendar identifier. Every visible variant
name is a localized ARB string.

The pack description must not:

- imply the user participates;
- use a demographic identity as a user attribute;
- contain jokes about fasting, sexuality, religion or ethnicity;
- claim universality where regional variation exists.

### RTL and bidi

1. Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional` and
   `TextAlign.start/end`.
2. Use adaptive direction icons for navigation.
3. Pin only custom painter coordinate space to LTR if the painter uses fixed geometry.
4. Text, toggles and cards mirror from the ambient locale.
5. Pack names and date ranges must remain isolated when mixed with punctuation.
6. A city name, calendar name or user date range is isolated when embedded in a sentence.
7. Test Arabic, Persian and Urdu layouts.
8. Do not use a hardcoded root `Directionality`.

### Date display

The catalog stores canonical dates. The UI formats:

- using the active locale;
- with localized numerals;
- through the app's established date formatting layer;
- only at render time.

Do not print raw `YYYY-MM-DD` to the user.

## Accessibility

### Non-color meaning

Every active pack is identified by:

1. localized label;
2. distinct icon or shape;
3. placement/weight;
4. supporting color.

Color is never the only signal.

### Semantics

- The master row is a switch with label and state.
- Every pack switch exposes the pack name plus an enabling/disabling action label.
- Preview decoration is ignored by semantics unless it communicates a state.
- Decorative particles, corner marks and painter shapes are `ExcludeSemantics`.
- Active date/pack information is reachable by screen reader without relying on visuals.

### Touch and text

- Every toggle and action remains at least 48 x 48 logical pixels.
- Test at `JesseliciousApp.maxTextScale` and with system accessibility text scaling.
- No setting card may overflow at 320 logical pixels width.
- A 360 x 740 viewport at maximum text scale is the minimum widget-test target.
- LTR and RTL must have identical usable controls.

### Contrast

- Static and animated adornments never replace the content text surface.
- Text in settings preview cards uses existing `GymColors` foreground/background pairs.
- Each new pack theme is tested for text contrast in light, dark and AMOLED.
- Particle colors are decorative, but pack status text still requires AA contrast.
- A grayscale golden/screenshot must still show active selection through label, glyph and switch
  position.

## Reduced motion

The application already merges `fit.calmMotion` into `MediaQuery.disableAnimations`. Every
festivity widget must read:

```dart
MediaQuery.disableAnimationsOf(context)
```

Do not add another app-state motion flag.

When reduced motion is true:

1. Particle tickers are not started.
2. Decorative motions collapse to `Duration.zero`.
3. A static corner/edge motif remains.
4. Settings previews are static.
5. No celebration-specific animated overlay is added.
6. The user can still enable and preview a pack.
7. Existing ordinary celebration haptics remain unchanged.

Do not "slow down" the animation as a substitute. Reduced motion means no animation.

## Performance and lifecycle

### Budgets

Initial feature budgets:

- one global particle ticker maximum;
- maximum 24 particles on a 360 px-wide device;
- no additional ticker for card accents;
- no network request;
- no native channel;
- no background service;
- no notification;
- no wake lock;
- no frame-time work from parsing date tables;
- no synchronous image decode during build.

### Lifecycle

On inactive/paused/detached:

- stop the ticker;
- remove lifecycle listener or stop reacting;
- do not continue asset loads if the feature is no longer visible.

On resume:

- recompute active packs from the current date;
- restart only if still enabled and route eligible;
- reset accumulated delta so particles do not jump.

At midnight while the app remains open:

- recompute date activity at least every 15 minutes;
- do not leave yesterday's pack active indefinitely.
- A lightweight periodic recompute is preferable to an always-running per-second date check.

### Memory

- Cache static decoded assets through the normal Flutter asset pipeline or an explicit bounded
  feature cache.
- Dispose decoded images not managed by Flutter.
- Keep at most one pack-specific particle cache.
- Particle arrays have fixed upper bounds.
- Pooled particle objects are preferable to allocating per-frame objects.

## State and rendering examples

### No selection

```text
master=false
packs={}
result=[]
```

Expected result:

- no `FestivityScope`;
- no particle ticker;
- no extra asset load;
- unchanged screenshots.

### Enabled but out of date

```text
master=true
packs={ramadan}
date=outside every reviewed Ramadan range
result=[]
```

Expected result:

- settings says Ramadan is selected but not currently active;
- no app adornment;
- no error.

### One active selection

```text
master=true
packs={pride}
date=inside reviewed Pride range
result=[pride]
```

Expected result:

- primary pack is Pride;
- app-shell decoration is Pride;
- card and profile wrappers use Pride;
- ordinary data remains unchanged.

### Overlap

```text
master=true
packs={pride, yearEnd}
date=both active
result=[sortBy(priority, id)]
```

Expected result:

- only one full-screen effect;
- stable per-card selection may select either active pack;
- settings shows both selected;
- no random full-screen stack.

### Master disabled

```text
master=false
packs={pride, ramadan}
```

Expected result:

- selected IDs remain backed up;
- every runtime effect is off;
- re-enabling the master restores the selections.

## Implementation phases and stop gates

### Phase 0: decisions and cultural review

Tasks:

1. Approve the feature-level name: "Festivities and adornments".
2. Approve the initial pack list.
3. Obtain written date/imagery/name review for Ramadan and Diwali.
4. Define exactly which regions/conventions the movable-date tables represent.
5. Approve a one-page cultural-risk review in `assets/festivities/README.md`.
6. Confirm no pack is auto-enabled.
7. Confirm no server/analytics/health integration.

Stop gate:

- Do not implement pack-specific artwork or copy for an unreviewed observance.
- It is acceptable to implement the generic platform with only a fully reviewed neutral pack.

### Phase 1: pure contracts

Implement:

1. `FestivityPackId`.
2. value models.
3. pure catalog format.
4. pure resolver.
5. catalog validator.
6. stable hashing helper.
7. unit tests.
8. reviewed-variant and user-override date resolution tests.

Do not:

- touch `FitState`;
- add UI;
- add assets;
- persist data.

Acceptance:

- model and resolver tests pass;
- malformed ranges fail test-time validation;
- no Flutter widget dependency exists in model/catalog/resolver.

### Phase 2: state and backup

Implement:

1. `FestivityState` part.
2. FitState mixin wiring.
3. load/save/reset.
4. legacy backup behavior.
5. backup-complete round trip.
6. corrupt/unknown/future schema tests.
7. selected-variant and recurring/year-specific date persistence.

Do not:

- add settings UI;
- map legacy true to enabled packs;
- delete old fields.

Acceptance:

- a new user starts off with no selected packs;
- old backups preserve existing behavior and do not opt in;
- selected packs round-trip through JSON and ZIP backup.

### Phase 3: localization and settings

Implement:

1. English template keys and metadata.
2. reviewed translations in every locale.
3. generated localizations.
4. settings row.
5. settings page/sheet.
6. static preview.
7. RTL, text-scale and semantics tests.
8. Date editor for approved variants, year-specific ranges and recurring ranges.
9. Date-source summary and reset-to-default flow.

Do not:

- add global app effects yet;
- ship placeholder English in another locale;
- use direct string literals.

Acceptance:

- all locale files have key/placeholder parity;
- enabling/disabling works without rebuilding the entire app root unnecessarily;
- preview never changes persisted selection;
- date preview never changes persisted dates before `Save`;
- invalid/reversed ranges cannot be saved;
- no overflow at required viewport/text-scale combinations.

### Phase 4: theme and static adornments

Implement:

1. `FestivityTheme`.
2. static `FestivityAdornment`.
3. Home card integration.
4. Progress card integration.
5. profile shelf/avatar accent.
6. static celebration palette.
7. light/dark/AMOLED goldens.

Do not:

- add app-shell particles;
- add native code;
- add direct `CustomPainter` theme access.

Acceptance:

- no active scene is pixel-identical to baseline ordinary UI;
- static accents do not change child geometry;
- pack state is not conveyed by color alone.

### Phase 5: restrained motion

Implement:

1. one app-shell particle layer;
2. lifecycle pause/resume;
3. keyboard/session/modal suppression;
4. reduced-motion static fallback;
5. max-count/clock/ticker tests;
6. performance measurement.

Acceptance:

- only one ticker exists;
- no ticker exists when inactive;
- particles never intercept touches;
- reduced motion has zero running animations;
- the active session route has no effect.

### Phase 6: pack rollout

Roll out one reviewed pack at a time.

Recommended order:

1. Pride, if visuals/dates/copy are fully reviewed.
2. Winter, as a neutral fixed-date pack.
3. Year-end.
4. Ramadan.
5. Easter.
6. Diwali.

Do not decide this sequence based solely on implementation ease. Cultural/date review overrides
release order.

For each pack:

- add catalog entry;
- add theme style;
- add assets if needed;
- add translations;
- add date-boundary fixtures;
- add every approved calendar/city variant fixture;
- add “this year” and recurring override fixtures;
- verify the selected variant is not inferred from locale/location;
- add preview golden;
- add cultural-review evidence;
- run all common festivity tests.

## Exact test plan

### `test/festivity_model_test.dart`

Test:

- stable wire ID for every pack;
- stable wire ID for every date variant;
- `tryParse` accepts only known IDs;
- date range inclusive start/end;
- start after end is rejected;
- empty ranges are valid but inactive;
- recurring cross-year range is valid;
- year-specific range outside its declared year is rejected;
- invalid month/day and reversed ranges are rejected;
- copy/asset/UI types cannot enter the pure model by architecture (lint/import checks if needed).

### `test/festivity_resolver_test.dart`

Mandatory scenarios:

```text
master off + enabled pack         -> []
master on + no enabled pack       -> []
master on + enabled but inactive  -> []
catalog default active             -> active
known reviewed variant selected    -> variant rule
unknown variant selected           -> catalog default
recurring override                 -> recurring range
annual override + recurring        -> annual wins
selected variant + recurring       -> recurring wins
year-specific cross-year draft      -> stored/tested as two yearly segments
empty annual setter                 -> override removed; fallback exposed
date == start                     -> active
date == end                       -> active
date one day before start         -> inactive
date one day after end            -> inactive
two overlapping packs             -> deterministic sorted list
same-priority overlap             -> stable ID tie-break
packForSeed called repeatedly     -> same result
unknown ID                        -> ignored
empty or missing year table       -> inactive
```

The test clock must avoid timezone-dependent assertions for calendar date boundaries.

### `test/festivity_settings_test.dart`

Pump `MaterialApp` with all required localizations/extensions.

Test:

- first launch shows master off and all pack switches off;
- row summary says `Off`;
- tapping preview leaves state unchanged;
- enabling one pack updates summary;
- enabling two packs updates ICU plural;
- master off keeps selections;
- master back on restores selections;
- reset clears selections and turns master off;
- pack detail with unavailable dates does not crash.
- selecting a Barcelona or London variant changes only the resolved date source;
- changing a Western/Eastern Easter variant does not enable Easter;
- opening the date editor does not change persisted dates;
- saving a valid “This year” range updates the current year only;
- saving an “Every year” range updates recurring dates;
- a recurring date can be used across a year boundary;
- a year-specific cross-year draft is split into valid per-year segments at save;
- reversed, impossible or over-366-day ranges cannot be saved;
- reset-to-default clears both recurring and year-specific dates for the pack;
- selected pack remains enabled after resetting its dates;
- date editing labels and actions work in RTL.

### `test/festivity_date_editor_test.dart`

Test the editor as a separate reusable component:

- source selection between default, reviewed variant and my dates;
- this-year versus every-year scope;
- one and multiple ranges;
- cross-year date range confirmation;
- cancel discards an invalid/valid draft;
- save persists only after validation;
- no dates can be saved by tapping a preview;
- removing a range cannot accidentally remove another;
- date fields use `TextInputAction`, localized controls and directional geometry;
- the current year is visible for a year-specific override;
- resetting dates does not toggle pack enablement.

### `test/festivity_backup_test.dart`

Add focused fixtures:

1. Current JSON round trip with selected packs.
2. Master off with selected packs.
3. Old backup without `festivities`.
4. Old backup with `seasonalSnowOff: true`.
5. Old backup with `seasonalSnowOff: false` or absent.
6. Unknown pack IDs.
7. Duplicate pack IDs.
8. Malformed `festivities`.
9. Unsupported `version`.
10. ZIP backup/restore.
11. Selected reviewed variant round trip.
12. Recurring date override round trip.
13. Multiple year-specific override round trips.
14. Unknown variant ID.
15. Invalid month/day in recurring range.
16. Year-specific range stored under the wrong year.
17. Master off with date preferences preserved.

Expected legacy behavior:

- no new pack is selected in any old fixture;
- master stays off;
- valid date preferences round-trip independently of enablement;
- unknown variants and invalid dates are discarded without deleting valid pack preferences;
- the legacy seasonal preference still round-trips for backup compatibility.

### `test/festivity_app_test.dart`

Test:

- no scene when off;
- scene appears only in active range;
- no global overlay in active session;
- no global overlay with keyboard visible;
- no global overlay on desktop-wide layout unless separately enabled;
- Home wrapper appears;
- Progress wrapper appears;
- Profile wrapper appears;
- ordinary confetti remains when no pack;
- ordinary confetti remains when legacy preference false.
- a date override activates a pack on a date outside the catalog default;
- a year-specific override stops affecting the next year;
- a recurring override continues in a later year;
- an unknown catalog variant does not crash and falls back to default;
- editing dates does not enable a disabled pack.

### `test/festivity_motion_test.dart`

Test:

- reduced motion starts zero tickers;
- regular motion starts one ticker;
- pause stops;
- resume restarts without a large time jump;
- leaving the active date removes ticker;
- master off removes ticker;
- route session removes ticker;
- disposing removes observer/ticker/listener.

Do not rely on `pumpAndSettle` for endless animation tests. Pump fixed durations and inspect
controller/scene state.

### `test/festivity_accessibility_test.dart`

Mandatory dimensions:

- 320 px and 360 px widths;
- `TextScaler.linear(1.0)` and `1.15`;
- light and dark;
- LTR and RTL (`en`, `ar`, `fa`, `ur`);
- high-contrast platform setting if available in test harness.

Assertions:

- every switch has a meaningful semantics label;
- preview graphics are excluded from semantics;
- state is conveyed by label, glyph and switch, not color;
- no overflow exception;
- no clipped tap target;
- directionality follows locale;
- no physical left/right geometry in changed feature code.

### `test/festivity_goldens_test.dart`

Golden matrix:

```text
pack x theme x direction x viewport
pride, ramadan, diwali, easter  light/dark/amoled    LTR/RTL       360x740
no active pack               light/dark/amoled       LTR           360x740
overlap                       dark                    RTL           360x740
```

The number of goldens may be trimmed only after review shows that a variant is structurally
identical. A skipped golden is not proof of visual parity.

## Manual visual review

Take and inspect screenshots for:

1. Home with no pack.
2. Home with one active pack.
3. Home with two overlapping packs.
4. Progress card accent.
5. Profile shelf accent.
6. Settings row/page.
7. Reduced-motion static state.
8. Light, dark and AMOLED.
9. 320 px width and large text.
10. Arabic/Persian/Urdu RTL.

Review:

- content remains dominant;
- no decoration covers text/icons/data;
- touch targets remain clear;
- borders and shadows do not clip;
- dark/AMOLED glow remains restrained;
- the feature still feels Jesselicious, not GymMane;
- no cultural symbol is used carelessly or as a joke.

## Validation commands

Run in dependency order:

```powershell
flutter gen-l10n
flutter analyze
flutter test test/festivity_model_test.dart
flutter test test/festivity_resolver_test.dart
flutter test test/festivity_settings_test.dart
flutter test test/festivity_date_editor_test.dart
flutter test test/festivity_backup_test.dart
flutter test test/festivity_app_test.dart
flutter test test/festivity_motion_test.dart
flutter test test/festivity_accessibility_test.dart
flutter test test/festivity_goldens_test.dart
flutter test test/settings_test.dart test/celebration_test.dart test/backup_complete_test.dart
dart format lib test
git diff --check
```

If the repository's skill gates are available, also run:

```powershell
bash .github/skills/flutter-dart-design-system-structure/scripts/check_raw_values.sh
bash .github/skills/flutter-dart-design-system-structure/scripts/check_font_bundling.sh
bash .github/skills/flutter-dart-i18n-rtl-l10n/scripts/check_arb_parity.sh
bash .github/skills/flutter-dart-i18n-rtl-l10n/scripts/check_i18n_bans.sh
```

Do not claim completion if:

- analyze has errors;
- ARB parity fails;
- a required widget/accessibility test is skipped;
- goldens were not generated/reviewed;
- the debug build fails;
- cultural/date review is missing for the enabled pack;
- the implementation depends on GymMane's deleted seasonal assets.

## Non-regression checklist

The following current behavior must remain unchanged:

- ordinary confetti and haptics;
- old `seasonalSnowOff` backup compatibility;
- no seasonal effect in the app today;
- current settings layout;
- current Home/Progress/Profile content;
- active workout route remains distraction-free;
- existing light/dark/AMOLED design;
- no network requirement;
- local-first settings behavior;
- all existing localization parity.

## Prohibited shortcuts

Do not:

- restore GymMane's `festiveOn`, `festiveSeasonOf`, `SnowLayer`, `FairyLights` or `SnowCap`
  directly;
- copy the GymMane snow date window;
- default the new feature on;
- infer packs from user data;
- place all packs behind one "Christmas" boolean;
- add a new hardcoded widget branch per pack;
- add raw colors/curves/durations/radii to feature widgets;
- calculate religious dates ad hoc at runtime;
- use locale as a proxy for culture or religion;
- infer a city, region or calendar from locale, GPS, device country or profile data;
- silently merge or reinterpret a user's custom dates across calendar systems;
- auto-enable a pack when its dates are edited or a variant is selected;
- silently ignore malformed backup data and claim success;
- silently ignore failed assets with an ordinary-looking successful UI;
- store or transmit a selected pack to analytics/server;
- make Pride/Ramadan/Diwali decor appear without explicit selection;
- replace a user's profile image;
- decorate a health, nutrition, fasting or period screen based on pack state.

## Definition of done

The feature is complete only when all of the following are true:

- [ ] A user starts with zero enabled packs.
- [ ] Every pack shown by the app is independently opt-in.
- [ ] The master switch off state suppresses all effects without deleting selections.
- [ ] All active date logic is pure, versioned and tested.
- [ ] Every pack supports explicit date editing or has a documented cultural reason not to.
- [ ] Reviewed city/calendar variants are explicitly selected and never inferred.
- [ ] Year-specific overrides take precedence over recurring overrides and catalog variants.
- [ ] Date editing cannot enable or disable a pack.
- [ ] Religious/movable dates come from reviewed shipped tables, not guessed runtime math.
- [ ] Existing legacy seasonal backup state remains backward compatible.
- [ ] No old backup auto-enables a new pack.
- [ ] Home, Progress and Profile use reusable wrappers rather than duplicated branches.
- [ ] The app shell has no more than one particle ticker.
- [ ] Active workout, keyboard-open and heavily modal states have no global decoration.
- [ ] Ordinary confetti still works independently of this feature.
- [ ] Reduced motion is zero animation, with a usable static state.
- [ ] Raw visual values are confined to `lib/theme/**`.
- [ ] Painters receive resolved token snapshots and never read `BuildContext` in `paint`.
- [ ] All strings are gen-l10n, with complete locale key/placeholder parity.
- [ ] RTL, mixed-script text and maximum text scale are tested.
- [ ] Pack meaning is visible through label, glyph and switch placement, not color alone.
- [ ] Light, dark and AMOLED themes and goldens are reviewed.
- [ ] No unreviewed cultural or religious symbol/date/copy is shipped.
- [ ] No network, analytics, server or health permission path is introduced.
- [ ] Backup/restore, reset, unknown IDs, malformed state and future schema are tested.
- [ ] Focused tests, existing regression tests, l10n/design gates, analyzer and debug build pass.

## Suggested first implementation slice

To keep the work reviewable, implement this exact first vertical slice:

1. Pure models/catalog/resolver.
2. `pride` pack catalog entry with reviewed date copy.
3. State and backup schema.
4. Settings page with a static Pride preview.
5. Date editor with one reviewed Pride variant plus `This year` and `Every year` custom ranges.
6. `FestivityAdornment` on one Home card.
7. Profile corner accent.
8. Unit/widget/backup/RTL tests, including date precedence and no-auto-enable behavior.
9. No global particle layer yet.

This proves consent, persistence, date resolution, theming, localization and visual composition
before any continuous animation is introduced.

If Pride is not approved for the first slice, use a fully neutral `winter` pack for the vertical
slice and preserve the same generic architecture.

## Handoff instructions for the executing agent

At the start of implementation:

1. Read this document fully.
2. Re-read current `FitState` backup/load/reset methods; do not assume this plan's example line
   numbers are stable.
3. Inspect `settings_screen.dart` composition and existing shared sheet/card helpers.
4. Inspect `jesselicious_app.dart` to confirm reduced-motion injection.
5. Inspect `app_colors.dart` and existing theme tests before adding a new ThemeExtension.
6. Verify the working tree and preserve unrelated user changes.
7. Implement one phase at a time.
8. Do not mark a phase complete based only on compilation; run the phase's tests and visual gate.
9. If cultural/date review is missing, stop before enabling a culturally significant pack.
10. If an expected helper or architecture has changed, update the plan before adapting the code.
