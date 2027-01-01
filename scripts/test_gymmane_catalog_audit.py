import json
import unittest

import gymmane_catalog_audit as audit


SOURCE_CATALOG = r"""
Exercise(
  id: 'shared',
  name: 'Shared exercise',
  primary: 'chest',
  secondary: ['triceps'],
  equipment: 'Bodyweight',
  difficulty: 'Beginner',
  art: 'source-art',
  mode: 'time',
  aliases: ['Ring Support'],
  kind: 'calisthenics',
  steps: [
    'Start in support.',
    'Don\'t rush the descent.',
  ],
),
Exercise(
  id: 'source-only',
  name: 'Source-only exercise',
  primary: 'back',
  secondary: [],
  equipment: 'Rings',
  difficulty: 'Advanced',
  art: 'ring-art',
  steps: ['Hold steady.'],
),
"""

LOCAL_CATALOG = r"""
Exercise(
  id: 'shared',
  name: 'Shared exercise',
  primary: 'shoulders',
  secondary: ['triceps'],
  equipment: 'Bodyweight',
  difficulty: 'Beginner',
  art: 'local-art',
  mode: 'cardio',
  aliases: ['Support Hold'],
  kind: 'strength',
  steps: [
    'Start in support.',
    'Don\'t rush the descent.',
  ],
),
Exercise(
  id: 'local-only',
  name: 'Local-only exercise',
  primary: 'legs',
  secondary: [],
  equipment: 'Bodyweight',
  difficulty: 'Beginner',
  art: 'squat-art',
  steps: ['Stand tall.'],
),
"""


class CatalogParsingTests(unittest.TestCase):
    def test_parses_record_fields_and_escaped_apostrophes(self):
        records = audit.parse_exercises(SOURCE_CATALOG)

        self.assertEqual(records["shared"].steps[1], "Don't rush the descent.")
        self.assertEqual(records["shared"].secondary, ("triceps",))
        self.assertEqual(records["shared"].mode, "time")
        self.assertEqual(records["shared"].aliases, ("Ring Support",))
        self.assertEqual(records["shared"].kind, "calisthenics")
        self.assertEqual(records["source-only"].secondary, ())

    def test_parses_double_quoted_strings_with_apostrophes(self):
        source = SOURCE_CATALOG.replace(
            "name: 'Shared exercise',", "name: \"Yuri's Shoulder Band Warmup\","
        )

        records = audit.parse_exercises(source)

        self.assertEqual(records["shared"].name, "Yuri's Shoulder Band Warmup")

    def test_rejects_duplicate_ids(self):
        with self.assertRaisesRegex(audit.CatalogAuditError, "duplicate exercise ID: shared"):
            audit.parse_exercises(SOURCE_CATALOG + SOURCE_CATALOG)

    def test_rejects_missing_catalog_fields(self):
        incomplete = SOURCE_CATALOG.replace("art: 'source-art',", "")

        with self.assertRaisesRegex(audit.CatalogAuditError, "shared: missing art"):
            audit.parse_exercises(incomplete)

    def test_parses_map_keys_without_treating_values_as_keys(self):
        source = r"""
const Map<String, List<String>> kExerciseStepsVi = {
  'shared': ['Bắt đầu.', 'Giữ chắc.'],
  "source-only": ['Giữ yên.'],
};
"""

        self.assertEqual(
            audit.parse_map_keys(source, "kExerciseStepsVi"),
            {"shared", "source-only"},
        )

    def test_extracts_balanced_dart_constant_literals(self):
        source = "const Map<String, List<String>> kProgressions = [['a', 'b'], ['c']];"

        self.assertEqual(
            audit._dart_constant_value(source, "kProgressions"),
            [["a", "b"], ["c"]],
        )


class CatalogComparisonTests(unittest.TestCase):
    def test_reports_id_and_field_differences(self):
        comparison = audit.compare_catalogs(
            audit.parse_exercises(SOURCE_CATALOG),
            audit.parse_exercises(LOCAL_CATALOG),
        )

        self.assertEqual(comparison["source_record_count"], 2)
        self.assertEqual(comparison["local_record_count"], 2)
        self.assertEqual(comparison["source_only_count"], 1)
        self.assertEqual(comparison["local_only_count"], 1)
        self.assertEqual(
            comparison["shared_field_differences"]["primary"], ["shared"]
        )
        self.assertEqual(comparison["shared_field_differences"]["art"], ["shared"])
        self.assertEqual(comparison["shared_field_differences"]["steps"], [])
        self.assertEqual(comparison["shared_field_differences"]["mode"], ["shared"])
        self.assertEqual(comparison["shared_field_differences"]["aliases"], ["shared"])
        self.assertEqual(comparison["shared_field_differences"]["kind"], ["shared"])
        self.assertEqual(
            comparison["shared_art_mismatches"],
            [{"id": "shared", "source": "source-art", "local": "local-art"}],
        )

    def test_reports_catalog_constant_additions_and_shared_value_changes(self):
        source = """
const Set<String> kNeedsKit = {'shared', 'source-only'};
const List<List<String>> kProgressions = [['a', 'b'], ['c', 'd']];
const Map<String, String> kExerciseModes = {'hold': 'time', 'run': 'cardio'};
"""
        local = """
const Set<String> kNeedsKit = {'shared', 'local-only'};
const List<List<String>> kProgressions = [['a', 'b'], ['e', 'f']];
const Map<String, String> kExerciseModes = {'hold': 'cardio', 'cycle': 'cardio'};
"""

        comparison = audit.compare_catalog_constants(
            source, local, ("kNeedsKit", "kProgressions", "kExerciseModes")
        )

        self.assertEqual(comparison["kNeedsKit"]["source_only_entries"], ["source-only"])
        self.assertEqual(comparison["kNeedsKit"]["local_only_entries"], ["local-only"])
        self.assertEqual(
            comparison["kProgressions"]["source_only_entries"], [["c", "d"]]
        )
        self.assertEqual(
            comparison["kExerciseModes"]["shared_value_differences"],
            [{"key": "hold", "source": "time", "local": "cardio"}],
        )


PORTED_EXERCISE_IDS = {
    "adv-tuck-back-lever",
    "adv-tuck-front-lever",
    "adv-tuck-planche",
    "band-muscle-up",
    "banded-overhead-pull-apart",
    "bar-muscle-up",
    "bodyweight-tricep-extension",
    "cossack-squat",
    "deep-squat",
    "dumbbell-around-pullover",
    "eccentric-pistol-squat",
    "freestanding-handstand",
    "frog-stand",
    "full-back-lever",
    "full-front-lever",
    "full-planche",
    "high-pull-up",
    "human-flag-hold",
    "kettlebell-arnold-press",
    "kettlebell-clean-and-press",
    "kettlebell-halo",
    "kettlebell-lunge-pass-through",
    "kettlebell-one-arm-military-press",
    "kettlebell-seated-military-press",
    "kettlebell-snatch",
    "kettlebell-turkish-get-up",
    "kettlebell-two-arm-military-press",
    "kettlebell-windmill",
    "narrow-stance-squat",
    "negative-push-up",
    "neutral-grip-floor-press",
    "one-arm-push-up",
    "one-leg-front-lever",
    "planche-lean",
    "skin-the-cat",
    "stork-stance-curl",
    "straddle-back-lever",
    "straddle-front-lever",
    "straddle-planche",
    "tuck-back-lever",
    "tuck-front-lever",
    "tuck-human-flag",
    "tuck-planche",
    "wall-handstand-hold",
}
ART_SLUG_RECONCILIATION_IDS = {
    "0jp9Rlz",
    "72BC5Za",
    "7xeukSt",
    "9E25EOx",
    "MU9HnE7",
    "QChZi3x",
    "VBAWRPG",
    "X6C6i5Y",
    "arch-hang",
    "assisted-squat",
    "bodyweight-romanian-deadlift",
    "bodyweight-single-leg-deadlift",
    "intermediate-shrimp-squat",
    "kettlebell-front-squat",
    "kettlebell-goblet-squat",
    "kettlebell-overhead-press",
    "negative-dip",
    "outdoor-hike",
    "outdoor-run",
    "outdoor-walk",
    "parallel-bar-support-hold",
    "pseudo-planche-push-up",
    "rNG1dip",
    "rNG2pus",
    "rNG3fly",
    "rNG4tri",
    "rNG5pul",
    "rNG6chi",
    "rNG7row",
    "rNG8fac",
    "rNG9cur",
    "rNGaham",
    "rNGbrol",
    "rNGclsi",
    "rNGdsup",
    "rNGemus",
    "shrimp-squat",
    "weighted-inverted-row",
    "weighted-shrimp-squat",
}
ENGLISH_STEP_RECONCILIATION_IDS = {"7xeukSt", "bZq4bwK"}

SOURCE_ROOT = audit.DEFAULT_SOURCE.parents[2]
LOCAL_ROOT = audit.DEFAULT_LOCAL.parents[2]
LOCALE_MAPS = {
    "es": ("kExerciseNameEs", "kExerciseStepsEs"),
    "it": ("kExerciseNameIt", "kExerciseStepsIt"),
    "pt": ("kExerciseNamePt", "kExerciseStepsPt"),
    "ru": ("kExerciseNameRu", "kExerciseStepsRu"),
    "uk": ("kExerciseNameUk", "kExerciseStepsUk"),
    "vi": ("kExerciseStepsVi",),
    "zh": ("kExerciseNameZh", "kExerciseStepsZh"),
}


@unittest.skipUnless(audit.DEFAULT_SOURCE.is_file(), "pinned GymMane checkout is unavailable")
class PinnedExercisePortTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source_catalog_text = audit.DEFAULT_SOURCE.read_text(encoding="utf-8")
        cls.local_catalog_text = audit.DEFAULT_LOCAL.read_text(encoding="utf-8")
        cls.source_records = audit.parse_exercises(cls.source_catalog_text)
        cls.local_records = audit.parse_exercises(cls.local_catalog_text)

    def test_all_44_source_only_records_are_present_and_source_exact(self):
        self.assertEqual(len(PORTED_EXERCISE_IDS), 44)
        self.assertEqual(len(self.source_records), 515)
        self.assertEqual(len(self.local_records), 515)
        self.assertEqual(set(self.source_records), set(self.local_records))
        for exercise_id in PORTED_EXERCISE_IDS:
            with self.subTest(exercise_id=exercise_id):
                self.assertEqual(self.local_records[exercise_id], self.source_records[exercise_id])

    def test_39_shared_art_slugs_and_assets_match_the_pinned_source(self):
        comparison = audit.compare_catalogs(self.source_records, self.local_records)
        manifest_path = LOCAL_ROOT / "assets" / "data" / "exercise_artwork_manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))

        self.assertEqual(len(ART_SLUG_RECONCILIATION_IDS), 39)
        self.assertEqual(comparison["shared_field_differences"]["art"], [])
        for exercise_id in ART_SLUG_RECONCILIATION_IDS:
            source = self.source_records[exercise_id]
            local = self.local_records[exercise_id]
            with self.subTest(exercise_id=exercise_id):
                self.assertEqual(local.art, source.art)
                source_asset = SOURCE_ROOT / "assets" / "art" / f"{source.art}.txt"
                local_asset = LOCAL_ROOT / "assets" / "art" / f"{local.art}.txt"
                self.assertTrue(source_asset.is_file(), source_asset)
                self.assertTrue(local_asset.is_file(), local_asset)
                self.assertEqual(local_asset.read_bytes(), source_asset.read_bytes())
                original = manifest["exercises"][exercise_id]["providers"]["original"]
                self.assertEqual(original["asset"], f"assets/art/{source.art}.txt")

    def test_two_shared_english_step_lists_match_the_pinned_source(self):
        comparison = audit.compare_catalogs(self.source_records, self.local_records)
        self.assertEqual(len(ENGLISH_STEP_RECONCILIATION_IDS), 2)
        self.assertEqual(comparison["shared_field_differences"]["steps"], [])
        for exercise_id in ENGLISH_STEP_RECONCILIATION_IDS:
            with self.subTest(exercise_id=exercise_id):
                self.assertEqual(self.local_records[exercise_id].steps, self.source_records[exercise_id].steps)

    def test_source_catalog_table_entries_are_present(self):
        comparison = audit.compare_catalog_constants(
            self.source_catalog_text,
            self.local_catalog_text,
            ("kNeedsKit", "kProgressions", "kSlowReps", "kExerciseModes"),
        )
        for name, result in comparison.items():
            with self.subTest(name=name):
                self.assertEqual(result["source_only_entries"], [])

    def test_localized_entries_for_ported_records_match_the_pinned_maps(self):
        for locale, declarations in LOCALE_MAPS.items():
            source_path = SOURCE_ROOT / "lib" / "l10n" / f"catalog_{locale}.dart"
            local_path = LOCAL_ROOT / "lib" / "l10n" / f"catalog_{locale}.dart"
            source_text = source_path.read_text(encoding="utf-8")
            local_text = local_path.read_text(encoding="utf-8")
            for declaration in declarations:
                source_map = audit._dart_constant_value(source_text, declaration)
                local_map = audit._dart_constant_value(local_text, declaration)
                for exercise_id in PORTED_EXERCISE_IDS:
                    if exercise_id in source_map:
                        with self.subTest(locale=locale, declaration=declaration, exercise_id=exercise_id):
                            self.assertEqual(local_map.get(exercise_id), source_map[exercise_id])

    def test_ported_original_art_and_manifest_entries_exist(self):
        manifest_path = LOCAL_ROOT / "assets" / "data" / "exercise_artwork_manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        self.assertEqual(manifest["inventoryCount"], 515)
        self.assertEqual(set(manifest["exercises"]), set(self.local_records))
        for exercise_id in PORTED_EXERCISE_IDS:
            exercise = self.local_records[exercise_id]
            local_art = LOCAL_ROOT / "assets" / "art" / f"{exercise.art}.txt"
            source_art = SOURCE_ROOT / "assets" / "art" / f"{exercise.art}.txt"
            self.assertEqual(local_art.read_bytes(), source_art.read_bytes(), exercise_id)
            original = manifest["exercises"][exercise_id]["providers"]["original"]
            self.assertEqual(original["status"], "mapped")
            self.assertEqual(original["asset"], f"assets/art/{exercise.art}.txt")


if __name__ == "__main__":
    unittest.main()