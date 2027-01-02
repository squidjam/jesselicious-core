# Exercise dataset inclusivity evaluation plan

## Goal

Determine whether `C:\Projects\jesselicious-exercises-dataset` is better than
Jesselicious's current 515-exercise catalog for inclusivity, without replacing
stable IDs, artwork, or user workout history.

This is an evaluation-first task. Do not import the candidate dataset into the
production catalog and do not modify app code until the evidence report is
reviewed and approved.

## Current evidence

The candidate has:

- 849 records with unique IDs and slugs.
- 484 beginner, 304 intermediate, and 61 advanced exercises.
- 257 bodyweight exercises, 235 unilateral exercises, and 13 chair exercises.
- 107 records whose descriptions/instructions use seated language.
- 68 records whose descriptions/instructions use supported language.
- 29 equipment types, including chair, wall, towel, band, suspension straps,
  stability ball, backpack, slider, and foam roller.
- 13 complete language packs, including English, Spanish, German, French,
  Italian, Turkish, Polish, Korean, Japanese, Hindi, Arabic, Portuguese, and
  Simplified Chinese.
- 22 structured fields, including multiple primary/secondary muscles, multiple
  equipment requirements, movement patterns, unilateral status, difficulty,
  MET, descriptions, instructions, aliases, stable slugs, and legacy IDs.

The current Jesselicious catalog has:

- 515 exercises with stable Jesselicious IDs used by saved workouts.
- A smaller 10-category equipment model and a single `equipment` value per
  exercise.
- Complete Russian and Ukrainian catalog localization plus partial Spanish,
  Italian, Portuguese, Vietnamese, and Chinese coverage.
- Nearly complete locally licensed/included artwork and no dependence on the
  candidate's restricted media.

Initial matching finds 192 of 849 candidate records that match an existing name
or alias exactly. This is only a preliminary crosswalk. The actual duplicate
count must be verified before any import decision.

## Critical limitations

Do not describe the candidate as an inclusive dataset by default.

- It has no schema fields for accessibility, disability, pregnancy, postpartum,
  pain, fatigue, sensory needs, range-of-motion limits, assistive devices, or
  adaptation level.
- It has no explicit wheelchair exercises and no records labeled adaptive,
  pregnancy, or postpartum.
- "Chair", "seated", "beginner", "supported", and "low impact" are not proof
  that an exercise is accessible to a particular person.
- The candidate's sampled 3D figures use one lean, conventionally masculine
  model; the media is not evidence of body, gender, age, or ability diversity.
- Candidate structured data is licensed for commercial use with MoveKit
  attribution under CC BY 4.0.
- Candidate files under `videos/`, `images/`, and `previews/` are only allowed
  for private evaluation. Do not copy, ship, stream, hotlink, extract frames
  from, watermark-remove, or use that media for AI/ML training, prompting, pose
  extraction, or production. Keep Jesselicious artwork separate.
- Candidate canonical numeric IDs collide with its own legacy namespace in 652
  cases. Never coerce either namespace to an integer or replace a Jesselicious
  ID with a candidate ID.

## Preliminary recommendation

Treat the repository as a useful **supplemental data source**, not a drop-in
replacement.

It is likely better for breadth, metadata, multilingual exercise text, and
discovering seated/supported/no-equipment options. It is not currently better as
a complete inclusivity solution because it lacks an accessibility/adaptation
schema and diverse production-safe media.

The first evaluation should answer:

1. How many genuinely new exercises does it add after deduplication?
2. How many add a meaningful inclusivity benefit rather than only more exercise
   volume?
3. Which records can enrich Jesselicious with verified aliases, translations,
   equipment, posture, and movement metadata?
4. Which records should be rejected, held for review, or added only with
   independent adaptation instructions?

## Can this replace Jesselicious's catalog and artwork?

Yes, with different answers for data and media.

### Catalog data: feasible

The candidate can become an external, separately maintained source of truth.
The candidate schema is richer than `Exercise`, and it covers every candidate
record with names, instructions, aliases, difficulty, muscles, equipment,
movement patterns, unilateral status, stable slugs, and localization.

Jesselicious should not fetch the repository at runtime. Pin a reviewed Git
commit or release, run a deterministic importer, and commit the generated
catalog snapshot. That preserves offline behavior, reproducible builds, and the
ability to review every upstream update before it reaches users. A scheduled
update script may compare upstream revisions and open a review-only diff, but
an update must never silently mutate app data.

### Media: technically complete, currently not shippable

The repository has 849 posters (3.1 MB) and 849 looping 360p videos (63.3 MB),
with one set of media for every candidate record. This could replace the
current artwork/provider model without missing media.

However, the root license permits the included media only for private
evaluation and non-production use. The current watermarked files cannot ship
in Jesselicious, cannot be streamed or hotlinked from the repository, and
cannot have frames, poses, or motion extracted for derived artwork.

There is a clean commercial media path advertised in the repository: MoveKit
offers licensed, unwatermarked 1080p assets with the same stable IDs and slugs.
That path is therefore technically compatible, but requires a commercial
license decision and likely a new asset budget. Do not assume the commercial
1080p files have the same 63.3 MB footprint as the 360p evaluation videos.

### Recommended replacement architecture

If a commercial MoveKit media license is approved:

1. Use the candidate repository as the reviewed catalog source.
2. Preserve existing Jesselicious IDs for matched exercises; do not replace
   saved-history IDs with candidate numeric IDs.
3. Assign new namespaced IDs to genuinely new records, for example
   `movekit:<slug>`, rather than using candidate numeric strings.
4. Store the candidate slug as `sourceRef`, with source revision, license, and
   attribution.
5. Use one Jesselicious `exerciseMedia` resolver for poster and video assets.
6. Bundle posters for instant/offline rendering and either:
   - bundle all licensed videos if the release size is acceptable, or
   - ship posters offline and download licensed video packs into the existing
     media cache when the user explicitly opts in.
7. Remove the Original / Still / WebP / Flow / other provider chooser after the
   new media resolver has parity. Keep user-attached custom media as the first
   priority.
8. Keep old art mappings as a rollback snapshot for one release, but stop
   shipping them after migration verification.
9. Preserve current locale strings as overlays for overlap records, then add
   candidate locales where quality and coverage pass review.

If a commercial media license is not approved:

- The candidate can replace the text/catalog source.
- Jesselicious cannot use the candidate's media.
- Current artwork could still be removed only if the app accepts no-art or
  own-created assets for the unmatched catalog. Doing so would trade artwork
  consistency for a less visual product.
- Buying or building a separate production-safe media set is then a distinct
  project, not a candidate dataset import.

### Product limitations relevant to replacement

- The candidate media samples use one consistent 3D figure. This solves the
  incomplete/visually inconsistent provider problem, but it does not improve
  body, gender, age, disability, or adaptation representation by itself.
- The candidate is complete in 13 locales, while Jesselicious supports a
  broader locale set. Candidate replacement alone would regress catalog
  localization for currently covered Russian, Ukrainian, and Vietnamese
  records and would leave several other app locales on fallback English.
- A direct full replacement risks breaking saved exercises, routines, notes,
  aliases, progression settings, records, backups, and artwork overrides.
- The candidate's numeric IDs are not compatible with Jesselicious's stable ID
  contract and must not be used directly.

### Replacement gates

Proceed with catalog replacement only when all of the following are true:

- The reviewed crosswalk maps or deliberately migrates every current
  Jesselicious exercise.
- Existing saved IDs and backups pass round-trip and continuity tests.
- A licensed media decision is recorded, with exact redistribution and
  packaging rights.
- The final media package covers every shipped record, including fallback,
  loading, and no-art states.
- The release size and cold-start/offline behavior meet the app's target.
- Missing candidate locales retain existing Jesselicious strings or receive
  reviewed replacements.
- A rollback path restores the current generated catalog and artwork manifest.
- Candidate media is absent from the source tree until the commercial license
  is approved.

The safest rollout is:

1. Catalog-data pilot with no candidate media.
2. Approved-media prototype outside production.
3. Opt-in beta using the new catalog/media resolver.
4. Full provider removal only after continuity and visual-coverage tests pass.

## Alternative candidate: Open Exercises Dataset

Repository: `https://github.com/laurentwu/open-exercises-dataset`

This is the stronger current replacement candidate because the repository
explicitly licenses the data, taxonomy, GIF animations, and animated WebP files
under CC BY 4.0, with commercial use allowed if attribution and modification
notices are preserved. Its tools and site code are MIT-licensed separately.

Remote evaluation at commit `02e4fd1a676455a4a7624d8d2d96cb8e2fd59e70` found:

| Area | Evidence |
| --- | --- |
| Exercises | 1,157 unique stable slug IDs |
| Animated WebP | 1,157 files, 142.8 MB total |
| GIF | 1,157 files, 493.9 MB total |
| Media coverage | 1,157 of 1,157 records include GIF and WebP |
| Languages | English and Simplified Chinese |
| Exercise categories | strength 978, stretching 60, mobility 42, cardio 41, plyometrics 36 |
| Access-adjacent cues | 244 no-equipment, 70 seated-text, 24 chair-text, 41 supported-text records |
| Laterality | 743 bilateral, 268 unilateral, 146 alternating |
| Variants | 519 records link to a base exercise through `variantOf` |
| Preliminary overlap | 266 candidate names/aliases exactly overlap the current 515-name catalog |

The candidate schema is well suited to an external source workflow:

- Permanent, never-reused slug IDs.
- Explicit `deprecated` and `replacedBy` lifecycle.
- Multi-value equipment and muscle data.
- Metrics for weight, reps, duration, and distance.
- Bilateral, unilateral, and alternating laterality semantics.
- Base/variant relationships.
- English and Chinese translation source hashes that can identify stale text.
- Deterministic validation and build commands.

### Why this candidate can replace artwork

Every exercise has an animated WebP. Jesselicious already has an animated WebP
renderer path, including first-frame/reduced-motion behavior and fallback
support. A replacement can therefore use only the 142.8 MB WebP set and skip the
493.9 MB GIF set.

The artwork is more consistent than the current multi-provider approach, but it
uses a consistent stylized, lean body representation. It solves visual
fragmentation, not representation diversity.

### What still blocks a direct replacement

- Current Jesselicious stores a singular `equipment`, singular `primary` muscle,
  mode/difficulty, and artwork slug. The candidate stores multiple equipment,
  multiple primary/secondary muscles, metrics, categories, patterns, and
  laterality. The target model must be extended or generated with explicit
  compatibility fields.
- A full 142.8 MB animated-WebP package would add substantial APK/download
  weight. Prefer a smaller core pack plus an optional, explicit exercise-media
  download, or accept a larger offline package after performance testing.
- Only English and Simplified Chinese are supplied. Replacing the local catalog
  outright would regress current Russian, Ukrainian, Vietnamese, and other
  localized catalog coverage. Preserve existing overlays and fill gaps before
  switching.
- The repository currently has only 17 commits, one visible maintainer, and
  app-release tags rather than evidence of a stable independent dataset release
  history. Pin the exact revision and treat imports as reviewed snapshots.
- No wheelchair, adaptive, pregnancy, postpartum, or senior taxonomy is
  present. Seated and no-equipment counts do not make the catalog accessible by
  definition.
- The 266-item overlap is preliminary. A full alias/equipment/muscle/posture
  review is still required before preserving or replacing any current ID.

### Recommended direction

For this candidate, proceed with a replacement prototype, subject to the
crosswalk and migration gates:

1. Pin the candidate at commit
   `02e4fd1a676455a4a7624d8d2d96cb8e2fd59e70`.
2. Generate a local, reviewed catalog snapshot.
3. Preserve Jesselicious IDs for approved current-catalog matches.
4. Use namespaced IDs such as `oed:<slug>` for genuinely new records.
5. Preserve current Russian/Ukrainian/Vietnamese and other localized overlays.
6. Use the candidate's CC BY animated WebP files as the single default art
   provider in a prototype.
7. Keep custom user-attached exercise media above the bundled media.
8. Test an offline core subset first, then decide between full bundling and an
   opt-in downloadable media pack.
9. Remove the Original/Still/WebP/Flow chooser only after every shipped
   exercise has fallback media and saved-data continuity is proven.

Required attribution:

> Open Exercises Dataset (https://github.com/laurentwu/open-exercises-dataset)
> by Laurent Wu, licensed under CC BY 4.0
> (https://creativecommons.org/licenses/by/4.0/). Changes: [describe].

Keep a copy of the candidate license and the pinned source revision in the
generated asset manifest. This recommendation is for a prototype; it is not
authorization to bulk-copy until the crosswalk, locale overlay, package-size,
and legal-attribution checks pass.

## Deliverables

Create all generated evaluation files under:

`C:\Projects\jesselicious-core\artifacts\exercise_dataset_evaluation\`

Do not commit the candidate's `videos/`, `images/`, or `previews/`.

Required outputs:

1. `summary.json` with deterministic aggregate counts.
2. `crosswalk.csv` with one row per candidate exercise.
3. `inclusivity_scores.csv` with manual-review fields.
4. `translation_coverage.csv`.
5. `license_matrix.md`.
6. `decision.md` with the final recommendation and evidence.

## Phase 1: Build a deterministic audit

Read only:

- Candidate `data/exercises.json`.
- Candidate `data/exercises.schema.json`.
- Candidate `data/i18n/*.json`.
- Candidate `data/taxonomies.json`.
- Candidate `LICENSE` and `NOTICE.md`.
- Existing `lib/catalog/exercise_catalog.dart`.
- Existing locale catalog files under `lib/l10n/catalog_*.dart`.
- Existing `lib/models/exercise.dart`.

Do not read candidate media for model inference and do not copy candidate media.

Calculate and persist:

- Record, ID, slug, alias, equipment, muscle, and instruction counts.
- Difficulty, equipment, movement-pattern, unilateral, and body-position
  distributions.
- Exact candidate alias/name overlap with the current catalog.
- Missing candidate translations by locale and field.
- Candidate schema fields that Jesselicious cannot represent.
- Any duplicate names, IDs, slugs, missing required fields, invalid references,
  or malformed instructions.

Acceptance checks:

- The audit is repeatable from a single command.
- A repeated run produces byte-identical JSON/CSV apart from documented
  generation timestamps.
- No generated file contains candidate image or video bytes.

## Phase 2: Create a conservative crosswalk

For each candidate record, produce one status:

- `exact`: normalized candidate name or alias exactly matches a current name or
  alias.
- `probable`: a human-checkable name/equipment/muscle match, not auto-accepted.
- `new`: no credible match found.
- `ambiguous`: multiple current records are plausible.
- `reject`: duplicate within the candidate, malformed, unsafe, or outside
  Jesselicious scope.

Match in this order:

1. Normalized names and aliases.
2. Equipment plus muscle group plus posture.
3. Movement pattern plus implements count.
4. Manual review for `probable` and `ambiguous`.

Never use candidate `id` or `legacyId` to match Jesselicious records.

Preserve these columns in `crosswalk.csv`:

- Candidate ID and slug.
- Candidate name.
- Candidate aliases.
- Best Jesselicious ID.
- Match status and confidence.
- Matching evidence.
- Whether equipment, primary muscle, and posture agree.
- Reviewer notes.
- `approvedForPilot` defaulting to `false`.

Acceptance checks:

- Every candidate row appears exactly once.
- Every `probable` and `ambiguous` row is left unapproved.
- No current Jesselicious ID is silently remapped.
- Add tests with numeric-like legacy IDs to prove the namespaces remain
  separate.

## Phase 3: Score inclusivity, not category labels

Use a four-point score for each candidate record:

- `access`: seated, supported, transfer-independent, no-floor, standing
  optional, or otherwise materially expanded access.
- `load`: bodyweight, unilateral, reduced-load, range-of-motion, or equipment
  substitution genuinely broadens participation.
- `representation`: text is neutral and does not assume a body, gender, or
  ability unnecessarily.
- `instruction`: steps clearly explain posture, support, alternatives, and stop
  or modify cues without medical diagnosis.

For each score field use:

- `0`: absent or unsupported.
- `1`: implied and requires a content review.
- `2`: explicit and usable.

Also record:

- `accessibility_tags`: reviewed taxonomy values, not raw keyword guesses.
- `adaptations`: concise alternatives supported by the source text.
- `warnings`: pain, balance, transfer, floor access, equipment access, or
  unsupported assumptions.
- `reviewed`: false until a human has checked the row.
- `source_evidence`: candidate field names and line/record references.

Do not award an accessibility point merely because a record contains
`beginner`, `seated`, `chair`, `low impact`, or `bodyweight`.

Acceptance checks:

- Start with a manual sample of 50 records: 20 candidate/current matches,
  20 likely new records, and 10 accessibility-adjacent records.
- Have zero rows marked `reviewed=true` without evidence and reviewer notes.
- Keep pregnancy, postpartum, disability, and pain adaptations out of scope
  unless independently authored and reviewed; the candidate does not supply
  them.

## Phase 4: Compare locales

Build `translation_coverage.csv` for each supported app locale:

- Existing name and instruction coverage.
- Candidate name, alias, description, and instruction coverage.
- Records that add a missing locale.
- Records where the candidate locale quality cannot be trusted.

Highlight, at minimum:

- Candidate-only catalog-language additions: German, French, Turkish, Polish,
  Korean, Japanese, Hindi, and Arabic.
- Existing Jesselicious coverage to preserve: Russian, Ukrainian, and
  Vietnamese.
- Locale fallback behavior for all other supported app languages.

Do not replace existing Russian/Ukrainian/Vietnamese content with English or
with another locale.

Acceptance checks:

- Every candidate locale pack has 849 stable slug-to-record mappings.
- Missing locale output falls back to the existing Jesselicious English name
  and instructions.
- No locale import occurs without IDs being mapped through the approved
  crosswalk.

## Phase 5: Define the safe Jesselicious integration shape

Prepare a design proposal only; do not implement it yet.

The proposal must keep:

- Existing `Exercise.id` values unchanged.
- Existing user workouts and backups readable.
- Existing artwork provider selection unchanged.
- Existing names and instructions as fallback text.

Propose additive metadata such as:

- `sourceRef` with candidate slug and license.
- `aliases` and localized aliases.
- `equipment` as an additive list while preserving the current singular value.
- `accessibilityTags`.
- `posture`.
- `adaptationNotes`.
- `sideDominance` or unilateral status.
- Source attribution and change notes.

Acceptance checks:

- A serialized old exercise round-trips byte-for-byte by meaning.
- Candidate data cannot overwrite an existing exercise without explicit
  `approvedForPilot=true`.
- Attribution is represented in data and export metadata.
- Candidate media paths are rejected by validation.

## Phase 6: Select a pilot

If the evidence supports it, choose 20-30 records that are:

- `new` or `probable` only after manual review.
- Useful across at least two inclusivity dimensions.
- Safe to represent using existing Jesselicious artwork or an intentionally
  text-only state.
- Diverse across seated, supported, bodyweight, low-equipment, unilateral,
  mobility, and strength categories.
- Not dependent on candidate media.

Do not ship this pilot during the evaluation task. Produce:

- The proposed records.
- Why each one adds inclusive value.
- Existing-art mapping or `no art` rationale.
- Attribution and localization availability.
- Rejected alternatives and reasons.

## Decision thresholds

Recommend `adopt as enrichment` if:

- At least 100 candidate exercises survive deduplication as credible additions.
- At least 30 of those add a reviewed inclusivity dimension beyond the current
  catalog.
- At least 25 pilot-ready records have strong source text, stable IDs, and an
  acceptable no-MoveKit-media representation.
- All candidate data has valid attribution metadata.
- No stable Jesselicious ID, saved workout, or backup round-trip is broken.

Recommend `limited enrichment` if useful additions exist but fewer than the
thresholds are met.

Recommend `reference only` if the main gains are duplicates, translations only,
or unreviewed broad-category metadata.

Recommend `replacement` only if a later separately approved audit proves that
the candidate covers current IDs, artwork, language gaps, history migration,
and inclusivity needs. The current evidence does not support replacement.

## Final decision document

`decision.md` must include:

- A concise verdict in the first paragraph.
- A table comparing count, equipment breadth, accessibility evidence,
  localization, schema, media representation, license, and migration safety.
- Exact counts from generated outputs.
- A list of the 20 highest-value candidate additions.
- A list of rejected/held records with reasons.
- The pilot risk register.
- The explicit recommendation: replace, merge, limited enrichment, or
  reference only.
- A copy of the required attribution text.

The decision should clearly distinguish:

- Data licensed for use under CC BY 4.0.
- Media restricted to private evaluation.
- Jesselicious's existing production artwork and stable IDs.

## Stop conditions

Stop and request review if:

- The task appears to require importing or shipping MoveKit media.
- A proposed mapping would change an existing Jesselicious ID.
- Candidate records require medical, disability, pregnancy, postpartum, or pain
  claims without an independent reviewed source.
- A locale lacks complete coverage and a silent fallback would hide the gap.
- More than 20 percent of sampled `probable` matches disagree on posture,
  equipment, or primary muscle after manual review.
