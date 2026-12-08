# Scanner Image Privacy Feature Handoff

**Branch:** `feat/scanner-image-privacy`
**Base:** `37af7e6` (`fix: parse explicit scanner serving amounts`)
**Prepared:** 2026-12-07
**Status:** IMPLEMENTED ON 2026-12-08. Focused tests and the Android debug build pass. Manual on-device camera and UI review remains pending.

## Why This Branch Exists

The user requested two separate, explicit scanner privacy choices:

1. **Online barcode lookup** - currently sends the barcode and app language to Open Food Facts.
2. **Product image download/cache** - must be separately opt-in. When enabled, Jesselicious may request the product image URL returned by Open Food Facts and store the image in the app-private cache.

A dedicated explainer should describe what each request discloses, what stays local, what is retained, and how to remove it. The intended UX is a Settings/Beta row for barcode lookup, a second row for product images visible only when barcode lookup is enabled, and a third row opening the detailed privacy explainer.

## Privacy / Storage Decision

- Use `getApplicationCacheDirectory()` from `path_provider`; it is already in `pubspec.yaml`.
- Images are intended for the app's sandboxed cache, not Photos/gallery and not broad external storage.
- No Android/iOS storage permission should be added for this cache design.
- The network disclosures are the real consent boundary: the image host can observe IP/address and requested product image; barcode lookup discloses barcode + language to Open Food Facts.
- Camera frames, profile details, activity history, and unrelated nutrition history must not be uploaded.
- Desired cache behavior: cap image download at 2 MiB, accept only `image/*`, cache under `food-products/<barcode>.<ext>`, delete image when product history item is removed, clear all image cache when history is cleared, and clear cache when product-image consent is revoked.
- The operating system may evict application cache.

## What Was Implemented (Partial)

### `lib/services/food_scanner.dart`

Partially added:

- `ScannerProduct.imageUrl`
- `ScannerProduct.imageCache`
- JSON persistence for both fields
- `allowImages` argument on `FoodScannerService.lookup(...)`
- Open Food Facts field `image_front_small_url` only when image consent is enabled
- `_cacheImage(...)` using HTTPS-only URL, 15-second timeout, 2 MiB cap, `image/*` content-type check, and `getApplicationCacheDirectory()`
- cache deletion in `remove(...)`
- cache clearing in `clearHistory()`
- `parseOpenFoodFactsProduct(...)` parses `image_front_small_url`

Known incomplete behavior:

- `lookup(...)` returns a cached product immediately when `cached != null && !force`, so an existing product without a cached image will not fetch an image later when the user enables image consent. This needs a safe enrichment path or deliberate re-fetch policy.
- Image extension only chooses PNG versus JPG. Other image content types such as WebP need a decision; either support/store safely or decode/re-encode.
- Multiple files for the same barcode can accumulate if content type changes because old extension is not removed first.
- `_cacheImage` has no filename sanitization beyond normalized barcode (barcodes should already be digits, but verify).
- No cache-wide size/count limit exists beyond per-file 2 MiB.
- No tests exist for fetch opt-in, content type, size limit, cache deletion, or cached-product enrichment.
- `path_provider` is already present, so dependency work is not needed.

### `lib/state/fit_state.dart`

Partial references were added, but the state field/mutator is missing from the actual mixin source. Current references exist in:

- `loadFromStore`: `foodProductImages = foodOnlineLookup && ...`
- `toJson`: persist `foodProductImages`
- reset: set false
- backup apply: restore, dependent on `foodOnlineLookup`

Required next fix:

- Add `bool foodProductImages = false;` to `lib/state/settings_state.dart` next to `foodOnlineLookup`.
- Add an async `setFoodProductImages(bool on)` method there (or equivalent), enforcing `on && foodOnlineLookup`.
- On disable, await/call `FoodScannerService.instance.clearImageCache()` and remove stale image cache paths from scanner history or otherwise ensure the UI never references deleted files.
- On disabling `foodOnlineLookup`, also force `foodProductImages` off and clear cache.
- Reschedule/persist/notify consistently with existing settings conventions.

Potential concern to investigate: `setFoodOnlineLookup(...)` likely exists in `settings_state.dart`; update it to disable product images as a dependent consent. Do not duplicate this state in `FitState`.

### `lib/screens/settings_screen.dart`

Partial UI was added in the Beta settings section:

- Existing `Online food lookup` row remains first.
- `Product images` row is visible when lookup is enabled.
- `Food lookup privacy` row opens the explainer.

Current blockers:

- `_showFoodPrivacyExplainer(context)` is called but not defined/imported correctly in `SettingsScreen`.
- `foodProductImages` and `setFoodProductImages` do not exist, causing analyzer errors.
- The file currently has an unrelated syntax error around the previous `items` list near line 1615: a delimiter is malformed. This was caused during editing and must be restored exactly from `main`/`origin/main` before reapplying only the small Beta-section change.
- Do not accept a broad formatter diff here. The intended Settings delta is only the two/three Beta rows and an import/call for the explainer.

### `lib/screens/food_privacy_sheet.dart`

New file created with detailed copy covering:

- Barcode lookup disclosure
- Separate image download disclosure
- App-private cache/no storage permission
- Cache removal behavior
- OS cache eviction
- No affiliate/revenue link

Current state:

- File is standalone and statically clean except the repository's material deprecation info.
- It is not correctly imported/wired from Settings yet.
- Copy is English-only and not localized. Decide whether to add ARB keys before shipping or accept a temporary English beta-only screen; the existing app is localized, so proper strings are preferred.

### `lib/screens/nutrition_screen.dart` and `lib/screens/nutrition/scanner_screen.dart`

- `nutrition_screen.dart` has one intended privacy/explainer import, but verify it is necessary. The explainer is opened from Settings, not currently from Nutrition.
- `scanner_screen.dart` passes `allowImages: fit.foodProductImages` to lookup.
- `showScannerPreview(...)` displays `product.imageCache` with `Image.file(...)` if the file exists and labels it as app-cached.

Known incomplete behavior:

- The scanner confirmation body explains barcode lookup but not the separate image behavior. Keep consent independent; do not silently infer image consent from barcode permission.
- If a cached history product has a nonexistent image file, UI falls back without cleanup/repair. Acceptable only if OS cache eviction is expected; stale path remains in history.
- The camera's bottom copy says online lookup is optional, but the image/download distinction is only in Settings/explainer. Consider a direct explainer link from scanner/settings, not an automatic image prompt.

### State Persistence

The new `foodProductImages` references were partly added to `lib/state/fit_state.dart`, but the backing field is absent. Intended persistence contract:

- `foodProductImages` is effective only when `foodOnlineLookup` is true.
- Store only `true`; absence means false.
- Reset false in `resetAllData`.
- Restore false when backup/map input lacks it or barcode lookup is false.
- Backward compatibility: older data with no key must remain false.

## Current Verification Results

Run on 2026-12-07 from this branch:

- `git diff --check`: no whitespace output reported at the time captured.
- `flutter test test/food_scanner_test.dart`: **4 tests passed**.
- Analyzer target: `food_scanner.dart`, `food_privacy_sheet.dart`, `nutrition/scanner_screen.dart`, `settings_screen.dart`, `fit_state.dart`:
  - **16 issues**.
  - Blocking errors include missing `foodProductImages`, missing `setFoodProductImages`, missing `_showFoodPrivacyExplainer`, and syntax damage at `settings_screen.dart:1615`.
  - Only `material_ui` deprecations are non-blocking.
- No APK was built from this incomplete branch.
- Do not merge this branch into `main` yet.

## Windows Completion Verification (2026-12-08)

- Restored the unrelated Settings syntax and Beta rows while retaining the intended scanner controls.
- Added the missing `foodProductImages` state and dependent consent setters.
- Wired and localized the privacy explainer, Settings rows, onboarding copy, and scanner UI.
- Added opt-in image fields, safe cached-product enrichment, streaming 2 MiB enforcement, HTTPS/no-redirect fetching, supported image type checks, stale-file cleanup, and a 40-product cache bound.
- Added cache cleanup on product-image revocation, online-lookup revocation, history removal/clear, backup restore, and reset.
- Added tests for consent dependency, old backups, image opt-in, cached enrichment, content type/size/redirect rejection, stale references, cache cleanup, and history pruning.
- `flutter test test/food_scanner_test.dart test/settings_test.dart`: **27 tests passed**.
- Scoped analyzer: no errors or warnings; only existing `material_ui` deprecation info remains.
- `git diff --check`: passed.
- `flutter build apk --debug`: passed and produced `build/app/outputs/flutter-apk/app-debug.apk`.
- The full repository test suite still has unrelated failures outside this scanner scope, including pre-existing backup/health/i18n/import coverage. Run the repository-wide gate separately before merge.
- No Android device was connected, so the manual camera, Settings, history, opt-out, and preview walkthrough was not run on this machine.

## Safe Recovery Plan for the Next Machine

1. Check out `feat/scanner-image-privacy` from the pushed branch.
2. Do not edit the large files with broad formatting replacements. Work in narrow exact hunks.
3. Restore unrelated syntax damage in `lib/screens/settings_screen.dart` by comparing around line 1615 to `origin/main` (or `37af7e6`). Preserve only the Beta scanner/privacy rows near lines 915-955.
4. Add `foodProductImages` and `setFoodProductImages(bool)` to `lib/state/settings_state.dart` next to `foodOnlineLookup`.
5. Resolve `setFoodOnlineLookup` behavior: when lookup is disabled, set `foodProductImages` false and clear the image cache. Search the symbol before editing; avoid duplicating the setter.
6. Wire `showFoodPrivacyExplainer` into Settings:
   - Add import `../screens/food_privacy_sheet.dart` or use the correct relative path.
   - Rename `_showFoodPrivacyExplainer` calls to the public function or add a wrapper if preferred.
7. Keep state and scanner contract aligned: `fit.foodProductImages` is the only UI consent source; pass `allowImages` to lookup.
8. Fix cached-product enrichment: if an image is now allowed and `cached.imageCache` is empty while `cached.imageUrl` exists, cache it and replace history; if `imageUrl` is empty, decide whether a `force` lookup is acceptable. Do not download without `allowImages`.
9. Add `ImageCache` helper tests using a controlled `http.Client` and temp cache path. The current `FoodScannerService` hardcodes its client and cache dir; inject dependencies or test a lower-level helper. Do not perform real network tests.
10. Add tests for state restore/reset and dependency rules:
    - images cannot remain true if barcode lookup is false
    - disabling images clears/invalidates cache
    - old backups default false
    - `clearHistory` removes cache
11. Run focused validation:
    - `flutter test test/food_scanner_test.dart`
    - analyzer on the six scoped files
    - `git diff --check`
12. Then build/install Android, verify Settings Beta rows, first-run lookup consent, separate image consent, product preview, history clear, and opt-out cache deletion.
13. Only then commit a continuation and request review/merge.

## Acceptance Criteria for Completion

- Barcode lookup and product-image download are independently toggleable.
- Image toggle is hidden/disabled unless barcode lookup is enabled.
- Both toggles explain network disclosure clearly.
- A dedicated explainer is reachable from Settings and covers barcode, image, retention, cache, and privacy boundaries.
- No storage permission is requested; cache stays in app-private directory.
- Cached products can gain an image after consent without forcing every barcode relookup unnecessarily.
- Disabling image consent clears cache and stale history references.
- History clear deletes local image cache.
- Image downloads are HTTPS, image-only, <= 2 MiB, and bounded/cleanable.
- Offline/manual scanning remains usable with both online options off.
- Existing backups restore safely with image consent defaulting off.
- Focused tests and Android review pass before merge.

## Files Belonging to This Partial Feature

- `lib/services/food_scanner.dart`
- `lib/screens/nutrition/scanner_screen.dart`
- `lib/screens/nutrition_screen.dart`
- `lib/screens/settings_screen.dart`
- `lib/state/fit_state.dart`
- `lib/screens/food_privacy_sheet.dart` (new)
- `docs/handoff/scanner-image-privacy-handoff.md` (this report)

## Files Not in Scope / Do Not Commit

Leave unrelated untracked workspace artifacts alone, including `.archify/`, `.codebase-memory/`, `.github/hooks/`, `.github/skills/`, `.cbmignore`, `.mcp.json`, `assets/docs/`, and any other unrelated untracked files. Only stage the partial feature files and this report.
