# Credits

## Flutter and Dart skills

The `flutter-dart-*` skills are adapted from
[Flutter-Skills](https://github.com/zakariaf/Flutter-Skills), except the code
review skill, which is adapted from [ECC](https://github.com/affaan-m/ECC).
Their MIT license notices are in
[THIRD_PARTY_LICENSES](.github/skills/THIRD_PARTY_LICENSES).

## Exercise illustrations

The exercise art in `assets/art/` comes from
[Workout Guide](https://github.com/bryllim/workout-guide) by
[Bryl Lim](https://bryllim.com), which builds on pose artwork from
[Everkinetic](https://github.com/everkinetic/data).

Both are licensed under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), and GymMane's
copy stays under that same license — the rest of the app is GPLv3.

**Changes made.** Each Workout Guide frame is a 512 × 512 SVG holding a single
`<path>`. That path data was lifted into one plain-text file per exercise —
three lines, one per frame — so the app draws it with `path_drawing` and tints
it with the current theme instead of shipping a fixed-colour image. The
geometry is untouched.

Every exercise in the catalogue names the illustration it uses in its `art:`
field, and the files under `assets/art/` are named after the Workout Guide
exercise they come from, so any frame can be traced back to its original.
Several exercises share one illustration when they are the same movement done
with different equipment.

**Taken straight from Everkinetic.** 88 illustrations that Workout Guide does
not use come directly from the Everkinetic `dist/svg/` drawings: each
exercise's two poses (`NNNN-relaxation.svg` and `NNNN-tension.svg`) were
rasterized, cropped to the same box so they stay aligned, recoloured for
monochrome display and vector-traced with potrace into a single path per pose,
the same treatment Workout Guide gives its Everkinetic frames. Those files hold
two lines instead of three.

**From Open Exercise Art.** `reverse-pec-deck` and `bayesian-cable-curl` start from
single drawings of [Open Exercise Art](https://github.com/AlexMollard/Open-Exercise-Art)
by Alex Mollard, under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/):
`reverse-pec-deck.svg` and `one-arm-cable-curl.svg`. The other two frames of each were made
by moving the arms and the machine parts of that same drawing; the body and the line weight
are unchanged.

## Exercise artwork pilot providers

The four-provider pilot keeps the original Jesselicious drawings and can render
locally bundled, uniquely matched assets from these pinned data packs:

- **Open Exercise Art / Ironvellum**, maintained by Alex Mollard. Artwork and
  catalogue: [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
  Source revision `0f11ea4680746970e58b83448cdcdb64e4fc2793`.
  Local files use the upstream exercise PNG unchanged.
- **Open Exercise Figures**, by Abanoub Amir. Assets, editable pose figures and
  text: [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Source
  revision `e70493854afa3a8ceb6d049e975b81f0c9d08f8c`. The bundled WebP files
  are unchanged.
- **Flow Exercise Dataset**, by Ozan Sozuoz. Custom SVG artwork:
  [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/); exercise data:
  MIT. Source revision `961bb2739015da373daa43b960c28ee839fe93e6`. SVG frames
  are unchanged. Upstream notes on AI derivation, provenance and form review
  remain applicable.

Only deterministic, unique exact-name/alias/equipment matches are bundled.
Ambiguous entries are not mapped automatically. The complete source revision,
licence and per-exercise mapping record is in
`assets/data/exercise_artwork_manifest.json`; unresolved entries are listed in
`docs/exercise-artwork-mapping-review.md`. Upstream legal notices are preserved
under `assets/artwork/LICENSES/`.

## Fonts

Nunito, by the Nunito Project Authors, under the SIL Open Font License
(`assets/fonts/Nunito-OFL.txt`).
