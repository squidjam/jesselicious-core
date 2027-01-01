# Inclusive Observances Plan

## Purpose

Jesselicious should recognize that people observe many religious, cultural,
national, community, and personal dates. A person must be able to choose which
dates matter to them instead of receiving a preset cultural calendar.

The previous December/January implementation was removed because it combined
one tradition with app-wide visual decoration, holiday text, a user setting,
and a default-on date range. Its replacement must not repeat that pattern for a
different majority tradition. Support must be broader, privately configured,
and opt-in from the first launch.

## Product principles

1. **Nothing is enabled by default.** No observance, decoration, reminder,
   greeting, or training adjustment is active until the person explicitly
   selects it.
2. **No inference of identity or belief.** Jesselicious never suggests an
   observance based on language, country, calendar, name, or profile.
3. **Individual dates and traditions are separate choices.** Selecting a
   tradition can offer its dates for review, but it does not silently enable
   all of them.
4. **Recognition is optional, not prescriptive.** The app can acknowledge a
   selected date without telling a person how to eat, train, pray, celebrate,
   fast, or observe it.
5. **Local customization is first-class.** A user can add, rename, hide, move,
   or discontinue a date without explaining why.
6. **Community variants are respected.** Dates may differ by calendar, region,
   school, denomination, custom, or local sighting. The app must retain a
   source note and let the user override the date.
7. **Privacy is stronger than convenience.** Selected observances are
   sensitive local preferences. They must not be sent to analytics, ads,
   remote AI, public profiles, shared widgets, workout exports, or sync
   without an explicit, clearly bounded action.
8. **Visuals remain secondary to a person's data.** Decorative effects must
   not obscure workouts, streaks, health information, controls, or calendar
   marks. Reduced motion and high contrast must be respected.
9. **Accessibility carries meaning.** A selected date is identified by text,
   iconography, position, and date, never by decoration or color alone.
10. **Scope is transparent.** A catalog entry is an approximate calendar aid
    unless its source and jurisdiction establish otherwise. It is not a
    religious ruling or an authoritative calendar.

## Scope

### In scope

- A local, bundled catalog of calendar definitions.
- Per-date opt-in selection and visibility controls.
- One-off and recurring date definitions.
- Gregorian, Hebrew, Islamic, Hindu, Chinese lunisolar, Persian, and Buddhist
  calendar examples when a reliable implementation is available.
- Regional variants and explicit date overrides.
- User-created dates that may be private and uncategorized.
- Optional visual acknowledgment in Home, Calendar, profile, and recap
  surfaces.
- Optional local reminders.
- Accessibility, reduced motion, localization, backup, deletion, and privacy
  behavior.

### Out of scope for the first release

- Automatic recommendations based on inferred religion or ethnicity.
- Automatic fasting or training guidance.
- Nutrition, medication, health, or safety rules for fasting.
- Assertions about correctness across all communities.
- Public sharing of observance preferences.
- Remote synchronization as an implicit part of observance enrollment.
- A universal “holiday theme” that changes the whole app by default.
- Artwork copied from third-party or community brands without verified
  permission.

## Terminology

Use **observance** as the neutral product concept. The UI should avoid forcing
religious, cultural, and secular dates into one identity category.

Potential categories are descriptors, not automatic groupings:

- Religious observance
- Cultural observance
- Community observance
- Civic or national date
- Seasonal date
- Personal date

The catalog and UI must permit “other” and uncategorized entries. Category names
must be editable and localizable.

## Data design

### Catalog definition

The bundled catalog should contain immutable definitions only. A definition
describes a possible date; it does not represent user participation.

```text
ObservanceDefinition
- id
- defaultNameKey
- category
- calendarSystem
- rule
- duration
- sourceIds
- sourceNotes
- knownVariants
- localizationKeys
- defaultVisibility
```

`defaultVisibility` is always hidden. It exists to make accidental enabling in
future code impossible.

Rules must support:

- fixed Gregorian month/day;
- weekday-relative dates;
- multi-day ranges;
- calendar-specific month/day;
- yearless annual dates;
- one-year-only dates;
- human-entered date overrides;
- “not reliably computable locally” entries that require user confirmation.

Do not represent a date from a non-Gregorian calendar by a guessed Gregorian
offset. Store the native calendar rule and project it into a local Gregorian
date through a tested date service.

### User preference

```text
UserObservance
- definitionId?                  // null for a custom observance
- id
- displayName
- startOverride?
- endOverride?
- dateSystem
- dateVariant?
- enabled
- showOnHome
- showOnCalendar
- remindersEnabled
- reminderLeadMinutes
- visualStyle
- hiddenAfterYear?
- notes?                          // local only
```

All user observances are absent until explicitly created by the user. The
state should be versioned and backward compatible.

### Privacy and storage boundary

- Store observance preferences in the same versioned local settings mechanism
  as other private app settings.
- Never place observance data in analytics, workout session records, or
  externally visible shared cards.
- Health Connect records and imported workouts must never gain observance
  metadata.
- A normal workout/export must not include observance selections unless a
  future export is explicitly described as a complete private settings
  backup.
- Full app backups may include observances because they are already
  user-controlled local backups; label that behavior in backup review.
- Web sync must preserve the existing source-of-truth and revision model, but
  must not upload without the user's normal explicit sync setup.
- Provide “hide observances,” “delete this observance,” and “delete all
  observance preferences.” Disabling is separate from deleting.

## Catalog governance

### Initial catalog strategy

Start with a deliberately small, reviewed catalog rather than aiming for
coverage by volume. Candidate first-release examples should represent several
traditions and calendar systems, including:

- Ramadan and Eid al-Fitr
- Christmas and Easter
- Hanukkah and Passover
- Diwali and Holi
- Lunar New Year
- Nowruz
- Vesak
- Vaisakhi
- Yom Kippur
- Pride Month or a user-chosen community day
- International or national dates only when clearly labeled
- User-created personal dates

No candidate enters the catalog merely because it is familiar. Each entry
requires:

1. a stable definition ID;
2. name in the template locale and approved translation workflow;
3. calendar system and recurrence rule;
4. duration and known start/end ambiguity;
5. at least one cited source or review owner;
6. documented regional variants;
7. a neutral description;
8. an accessibility label;
9. tests around boundaries and leap/calendar-year changes;
10. a licensing or provenance decision for any non-text visual asset.

### Review process

Catalog updates should be reviewed by people with knowledge of the relevant
tradition and region. The app should not present a single reviewer's
interpretation as universal.

Each catalog pull request should include:

- the source and retrieval date;
- exact date/variant limitations;
- wording review for translations;
- an offline computation test where possible;
- a copy review that removes judgmental or prescriptive language;
- a privacy review for new data fields;
- an asset provenance review when artwork is added.

## UI architecture

### Entry point

Add an **Observances** row under Settings, preferably in a new
`Personalization` group rather than hiding sensitive dates inside a generic
“seasonal” toggle.

The root screen should state:

> Nothing is selected by default. Add only the dates you want to recognize.

It should never ask “What religion are you?” or require category disclosure.

### Screen 1: Your observances

At first launch, show:

- a short privacy explanation;
- an **Add observance** primary action;
- an optional link to understand how dates and regional variants work;
- an empty state that does not depict any tradition.

After configuration, show a list of user choices:

- localized or custom name;
- next date and date-range summary;
- explicit status: Off, Visible, or Reminders on;
- a per-entry detail action;
- hide, edit, and delete actions.

Do not display a single global “all celebrations” switch.

### Screen 2: Discover or add

Use a searchable, filterable list. Filters may include:

- tradition or category;
- calendar system;
- region or variant;
- date range;
- fixed date, recurring date, or custom date.

Each catalog card shows:

- neutral name;
- a one-sentence descriptive summary;
- the next projected date;
- a visible “estimated” or “date variant” marker when needed;
- an Add control.

Discovery must not use a country/language-derived “recommended for you”
section. A neutral “Recently added” section may be offered without inferring
identity.

### Screen 3: Review before enabling

Adding always opens a review sheet:

1. choose calendar/region/date variant;
2. review the date or range and any uncertainty;
3. choose an optional display name;
4. choose where to show it:
   - Home only;
   - Calendar only;
   - Home and Calendar;
   - nowhere, reminder-only;
5. choose a reminder and lead time;
6. choose a visual treatment;
7. finish with an explicit **Enable this observance** action.

The feature must not consider the entry active on leaving the sheet without
that final action.

### Screen 4: Details and editing

The detail screen exposes:

- source and variant explanation;
- computed dates for the current and next year;
- user override;
- display locations;
- reminder setting;
- visual choice;
- delete and hide actions.

Changing an automatic date to a manual date must be clearly labeled and remain
reversible. A manual override must never be overwritten by a catalog update.

### Custom observance flow

The user must be able to add:

- a personal name;
- a single date or range;
- annual or one-time recurrence;
- an optional category;
- an optional icon or generic visual treatment;
- explicit display and reminder choices.

No custom identity, tradition, or reason field should be required.

## Visual system

### Default visual treatment

The first enabled treatment should be text-first:

- a small date marker;
- the chosen observance name;
- the date or range;
- an icon from an approved generic set only when it adds meaning.

No confetti, snow, hats, lights, or other ambient decoration is installed as a
catalog-wide default.

### Optional visual treatments

An enabled observance can select one:

- **Quiet:** no decoration; date text only.
- **Marker:** a small neutral symbol and accent color.
- **Artwork:** a user-chosen, locally approved illustration.
- **Ambient:** subtle animation or surface decoration, disabled under reduced
  motion and never available by default.

Decoration is attached to that observance ID. It cannot be activated globally
by “calendar season.”

### Artwork provenance

Artwork must be original Jesselicious work or have explicitly reviewed usage
rights. Do not copy promotional art, religious symbols, screenshots, or brand
assets from another app. A symbol that can be sacred or culturally specific
must be optional and explained.

### Home behavior

On an active date:

- a compact, collapsible observance card may appear only if `showOnHome` is
  selected;
- the card may show the name, user-selected label, date range, and a neutral
  dismissal action;
- Home metrics, routines, streaks, and period/privacy UI retain their existing
  priority and layout;
- more than two active observances should use a summarized card rather than
  stacking decoration.

There must be no global color wash, snowfall, Santa-style overlays, or
automatic hat/profile treatment.

### Calendar behavior

Use a small marker and a textual list below the calendar:

- each user-enabled observance has a marker and accessible label;
- overlapping dates expand into a list rather than replacing each other;
- projected dates are labeled as estimates;
- user-overridden dates are labeled as custom dates;
- selecting a date never enables, edits, or deletes an observance implicitly.

### Profile and recap behavior

Profile and recap surfaces should show only an observance if the user chooses
that specific surface in the future. Version one should avoid profile and
recap display entirely. This prevents personal observances from leaking into a
screenshot, share sheet, or public-looking profile without a separate consent.

## Reminder behavior

- Reminders are off by default.
- A reminder uses the exact user-selected calendar projection and zone.
- Recurring dates must be rescheduled after restart, clock/zone changes, and
  catalog updates.
- If a date is uncertain or manually overridden, the reminder must use the
  manual date and show that fact in its detail screen.
- Removing or hiding the observance cancels its pending notifications.
- Notification text must not reveal more than the user enabled.
- No external calendar, contact, or notification content is accessed.

## Localization and copy

Every user-facing catalog and UI string goes through the ARB localization
system. Native names may be provided alongside translated names only when the
catalog license and translation review support it.

Copy requirements:

- neutral, descriptive, and non-evaluative;
- no claim that one observance is universal or default;
- no “celebrate,” “fast,” or “should” language unless quoting a user-created
  label;
- uncertainty and regional variants explained plainly;
- no hardcoded English in UI widgets;
- RTL-safe arrangement and isolation for technical IDs;
- no language default used as a proxy for tradition.

## Architecture plan

Keep the feature isolated and testable:

```text
lib/models/observance.dart
lib/services/observance_calendar.dart
lib/services/observance_catalog.dart
lib/services/observance_reminders.dart
lib/state/observance_state.dart
lib/screens/observances_screen.dart
lib/screens/observance_editor_screen.dart
lib/widgets/observance_card.dart
lib/widgets/calendar_observance_markers.dart
```

Responsibilities:

- model: immutable definitions, preferences, variants, and JSON;
- calendar service: pure date calculations and uncertainty labels;
- catalog service: bundled definitions and source metadata;
- reminders: scheduling/reconciliation only;
- state: opt-in persistence, CRUD, hide/delete, and revision updates;
- screen: accessible discovery, review, and editing;
- widgets: text-first Home/calendar presentation;
- theme: visual treatment tokens only; no raw theme values in feature widgets.

Do not place cultural identity assumptions in Home, Settings, workout state, or
the existing stats model. The Home integration should receive already-resolved
observance display models and nothing more.

## Persistence and migration

Add a top-level versioned settings object, for example:

```json
{
  "observances": {
    "version": 1,
    "enabled": false,
    "items": []
  }
}
```

`enabled` is a compatibility guard and must be `false` if `items` is empty.
Each load must:

- tolerate unknown fields and future catalog IDs;
- preserve custom observance JSON when a bundled definition is removed;
- never resurrect an item when a user has disabled or deleted it;
- preserve manual overrides through catalog version updates;
- ignore malformed dates without clearing valid entries;
- make migration idempotent.

The prior `festiveOff` preference should not migrate into any enabled state.
Its only acceptable treatment is to remain ignored legacy data.

## Testing plan

### Unit tests

- default state has zero enabled observances;
- every definition and variant has stable IDs;
- Gregorian, leap-year, and supported calendar boundaries;
- regional variants and manual overrides;
- multi-day and cross-year ranges;
- catalog updates do not override user dates;
- malformed or missing entries preserve other data;
- hidden and deleted entries remain non-rendering;
- reminder plan is one-idempotent schedule per entry;
- settings backup round-trip and deletion.

### Widget tests

- empty screen explicitly says nothing is enabled;
- catalog selection does not activate without final confirmation;
- one date can be enabled while the rest stay disabled;
- Home, Calendar, and reminders are independent;
- overlapping observances are all discoverable;
- custom labels do not overflow;
- RTL and large text scale remain usable;
- reduced motion removes all ambient animation;
- hidden observances leave no visible semantic or image nodes;
- profile/recap share previews contain no observance information in v1.

### Privacy tests

- workout JSON and CSV exclude observance data;
- Health Connect writes contain no observance fields;
- ordinary public/share exports contain no observance preferences;
- disabling notifications cancels scheduled work;
- deleting all observances removes reminders and local preference records.

### Manual QA

Use a dated review matrix with:

- one Gregorian fixed date;
- one multi-day observance;
- Ramadan/Eid date boundaries;
- a calendar-system variant;
- a manual override;
- two overlapping observances;
- RTL locale and text scaling;
- reduced motion and high contrast;
- web, Android, iOS, and watch surfaces where applicable.

## Phased delivery

### Phase 0: decision and catalog review

- Approve these principles and scope.
- Create a catalog contribution template.
- Select a small, reviewed pilot catalog.
- Decide which calendar libraries or existing platform APIs are permitted and
  license-compatible.
- Obtain translation and cultural review for candidate entries.

### Phase 1: data and date engine

- Add immutable models and pure date services.
- Add opt-in state and versioned JSON persistence.
- Add deletion and migration tests.
- No visible decoration or reminders yet.

### Phase 2: settings and catalog UI

- Add the empty Observances screen.
- Add discovery, review-before-enable, custom dates, variants, editing, and
  deletion.
- Keep Home and Calendar unchanged except for permission to consume models.

### Phase 3: visible acknowledgment

- Add the compact Home card and calendar markers.
- Keep all entries text-first and off unless explicitly selected.
- Add no profile or share behavior.

### Phase 4: reminders

- Add optional local reminders.
- Reconcile schedules on startup, time-zone changes, preference changes, and
  app updates.
- Verify cancellation and privacy.

### Phase 5: reviewed visual treatments

- Add original neutral markers only.
- Add optional artwork after individual cultural and licensing review.
- Add ambient decoration last, behind explicit selection, reduced-motion
  support, and an on/off control per observance.

### Phase 6: broader catalog and contribution workflow

- Accept community additions through the reviewed template.
- Measure catalog gaps from actual documented requests, not assumptions.
- Maintain an audit log of source updates and removed/renamed definitions.

## Product acceptance criteria

The feature is ready for release only when:

- a fresh install has no active observances and no observance reminder;
- every enabled item has an explicit user action in the audit history;
- no date is inferred from language or location;
- each catalog item has source and variant metadata;
- selecting one observance does not activate another;
- manual overrides survive catalog updates;
- Home, Calendar, reminder, and visual choices are independent;
- share/profile/recap surfaces expose no observance data;
- all 22 locales remain key-valid and supported copy follows the localization
  workflow;
- RTL, large text, reduced motion, and high contrast tests pass;
- the app still functions with the entire observance catalog unavailable or
  empty.

## Open decisions

These require product review before implementation:

1. Which pilot observances and regions receive the first complete cultural
   review.
2. Which calendar/date packages meet offline, licensing, and accuracy needs.
3. Whether “estimated date” applies to any enabled entry or only entries whose
   source method requires local confirmation.
4. Whether manual date overrides should copy across future years by default or
   require review each year.
5. Which app surfaces, if any, should expose observance choices in full backups.
6. Whether a user-facing source review date belongs in the detail screen.
7. How versioned catalog IDs handle names that legitimately vary within a
   tradition.

## Non-goals to keep explicit

Jesselicious is not determining what a person believes, how they should
observe a date, or which calendar authority is correct for them. It is offering
an optional, local, descriptive tool for acknowledging dates that each person
chooses.
