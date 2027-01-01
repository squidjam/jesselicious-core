# Body-map SVG exports

These are reference exports of the body-map path data currently stored in `lib/catalog/`. They are kept outside the Flutter asset list: the app still reads the Dart path constants, not these SVG files.

## What's included

- `variants/` contains the four selectable app illustrations: A and C, plus the mixed upper/lower variants B and D. The half clips follow the app's body-map regions.
- `source/standard.svg` and `source/female.svg` expose the source layers for editing. Female head outline and head-inner clipping paths are included.
- `hit-regions/` contains one matching interactive-area preview for each app variant. These shapes are separate from the visible muscle fills, as they are in the app.
- `legacy/` preserves the additional front/back path catalogs in `body_variant_b_front.dart` and `body_variant_b_back.dart`; the combined view shows both in their original coordinate space.

## Layer and ID conventions

Every SVG uses the original `viewBox="0 0 535 462"`. Groups are named and tagged with `data-layer`; muscle-fill group IDs end in `muscle-biceps` and carry `data-muscle-id="biceps"`. Numbered path IDs preserve the source list order. The female head-inner clipping paths have individual IDs in each SVG's `<defs>`. `base-main`, `base-lite`, `head`, `muscle-fill`, and `hit-region` stay distinct so they can be inspected or recolored independently in an SVG editor.

Muscle paths contain geometry only; they do not have intrinsic app colors. The visible exports use a neutral sample fill, while the app assigns colors dynamically by muscle ID for selection, training heat, recovery, or untrained views. The hit-region previews use distinct colors only to make the touch areas easier to distinguish.

The SVGs are generated directly from the Dart constants, including the different hit paths where defined. After editing/importing replacement paths, keep the muscle IDs aligned across fill and hit maps and preserve the shared viewBox. Regenerate the reference exports from the repository root with:

```powershell
dart run scripts/export_body_svgs.dart
```