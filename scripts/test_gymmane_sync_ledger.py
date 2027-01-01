import csv
import unittest
from collections import Counter
from contextlib import redirect_stdout
from io import StringIO
from tempfile import TemporaryDirectory
from unittest.mock import patch

import gymmane_sync_ledger as ledger


def make_rows():
    rows = []
    statuses = ["A"] * 563 + ["M"] * 424 + ["D"]
    for index, source_status in enumerate(statuses, start=1):
        rows.append(
            ledger.Row(
                row_id=f"UP-{index:04d}",
                source_status=source_status,
                source_path=f"sample/path-{index:04d}.txt",
                local_exact_path="P",
                disposition="REFRESH*",
                audit_status="OPEN",
                sync_status="NOT STARTED",
            )
        )
    return rows


def make_scenarios():
    return [row.copy() for row in ledger.read_scenarios()]


class LedgerValidationTests(unittest.TestCase):
    def test_valid_census_and_render_parse_round_trip(self):
        rows = make_rows()
        ledger.validate_rows(rows)

        table = ledger.render_table(rows)
        self.assertEqual(ledger.parse_table_rows(table), rows)
        self.assertEqual(Counter(row.source_status for row in rows), ledger.EXPECTED_COUNTS)

    def test_open_path_queue_is_stable_and_advances_by_id(self):
        rows = make_rows()
        self.assertEqual(ledger.next_open_path(rows), ledger.next_open_path(rows))
        self.assertEqual(ledger.next_open_path(rows).row_id, "UP-0001")
        self.assertEqual(ledger.next_open_path(list(reversed(rows))).row_id, "UP-0001")
        self.assertEqual(
            [row.row_id for row in ledger.open_path_queue(rows, offset=1, limit=2)],
            ["UP-0002", "UP-0003"],
        )

        rows[0] = ledger.Row(
            **{
                **rows[0].__dict__,
                "audit_status": "VERIFIED",
                "audit_evidence_ref": "gymmane_sync_handoff.md#up-0001-review",
            }
        )
        self.assertEqual(ledger.next_open_path(rows).row_id, "UP-0002")

    def test_closed_non_batch1_path_requires_evidence_reference(self):
        rows = make_rows()
        rows[0] = ledger.Row(**{**rows[0].__dict__, "audit_status": "VERIFIED"})

        with self.assertRaisesRegex(ledger.LedgerError, "requires an audit evidence reference"):
            ledger.validate_rows(rows)

    def test_legacy_verified_batch1_paths_remain_valid(self):
        rows = make_rows()
        rows[0] = ledger.Row(
            **{
                **rows[0].__dict__,
                "source_path": "lib/catalog/catalog.dart",
                "audit_status": "VERIFIED",
            }
        )

        ledger.validate_rows(rows)

    def test_path_update_writes_one_row_with_evidence(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "ledger.csv"
            rows = make_rows()
            ledger.write_csv(rows, path)

            updated = ledger.update_path_row(
                "UP-0001",
                {"audit_status": "VERIFIED", "sync_status": "IN PROGRESS"},
                "gymmane_sync_handoff.md#up-0001-review",
                "Lossy path mapping is evidenced; schedule an adapter and round-trip fixture.",
                path=path,
            )

            self.assertEqual(updated.audit_status, "VERIFIED")
            self.assertEqual(updated.sync_status, "IN PROGRESS")
            self.assertEqual(
                updated.audit_evidence_ref,
                "gymmane_sync_handoff.md#up-0001-review",
            )
            self.assertIn("Lossy path mapping", updated.audit_note)
            after = ledger.read_csv(path)
            self.assertEqual(after[1:], rows[1:])

    def test_path_update_rejects_closure_without_evidence_without_writing(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "ledger.csv"
            ledger.write_csv(make_rows(), path)
            before = path.read_bytes()

            with self.assertRaisesRegex(ledger.LedgerError, "requires --evidence-ref"):
                ledger.update_path_row("UP-0001", {"audit_status": "VERIFIED"}, path=path)

            self.assertEqual(path.read_bytes(), before)

    def test_path_update_rejects_closure_without_note_without_writing(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "ledger.csv"
            ledger.write_csv(make_rows(), path)
            before = path.read_bytes()

            with self.assertRaisesRegex(ledger.LedgerError, "requires --note"):
                ledger.update_path_row(
                    "UP-0001",
                    {"audit_status": "VERIFIED"},
                    "gymmane_sync_handoff.md#up-0001-review",
                    path=path,
                )

            self.assertEqual(path.read_bytes(), before)

    def test_path_update_rejects_identity_and_unknown_fields(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "ledger.csv"
            ledger.write_csv(make_rows(), path)

            with self.assertRaisesRegex(ledger.LedgerError, "cannot be updated"):
                ledger.update_path_row("UP-0001", {"source_path": "different"}, path=path)
            with self.assertRaisesRegex(ledger.LedgerError, "cannot be updated"):
                ledger.update_path_row("UP-0001", {"unknown_field": "value"}, path=path)

    def test_path_queue_and_update_cli(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "ledger.csv"
            ledger.write_csv(make_rows(), path)
            output = StringIO()

            with patch.object(ledger, "CSV_PATH", path), redirect_stdout(output):
                result = ledger.main(["next"])

            self.assertEqual(result, 0)
            self.assertIn("UP-0001", output.getvalue())

            with patch.object(ledger, "CSV_PATH", path), redirect_stdout(StringIO()):
                result = ledger.main(
                    [
                        "path-update",
                        "UP-0001",
                        "--set",
                        "audit_status=VERIFIED",
                        "--evidence-ref",
                        "gymmane_sync_handoff.md#up-0001-review",
                        "--note",
                        "The path is reviewed; retain the local behavior and add a focused regression.",
                    ]
                )

            self.assertEqual(result, 0)
            self.assertEqual(ledger.read_csv(path)[0].audit_status, "VERIFIED")

    def test_completion_gate_requires_verified_rows_with_reference_and_note(self):
        rows = make_rows()
        self.assertEqual(len(ledger.audit_completion_gaps(rows)), len(rows))
        complete_rows = [
            ledger.Row(
                **{
                    **row.__dict__,
                    "audit_status": "VERIFIED",
                    "audit_evidence_ref": f"gymmane_sync_handoff.md#{row.row_id.lower()}",
                    "audit_note": "Evidence and rationale recorded; later validation assigned.",
                }
            )
            for row in rows
        ]
        self.assertEqual(ledger.audit_completion_gaps(complete_rows), [])
        complete_rows[0] = ledger.Row(
            **{**complete_rows[0].__dict__, "audit_note": ""}
        )
        self.assertEqual(ledger.audit_completion_gaps(complete_rows), [complete_rows[0]])

    def test_migrate_command_adds_evidence_column_without_changing_rows(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "ledger.csv"
            rows = make_rows()
            with path.open("w", encoding="utf-8", newline="") as handle:
                writer = csv.DictWriter(
                    handle,
                    fieldnames=ledger.LEGACY_CSV_FIELDS,
                    lineterminator="\n",
                )
                writer.writeheader()
                writer.writerows(
                    {field: row.as_csv()[field] for field in ledger.LEGACY_CSV_FIELDS}
                    for row in rows
                )

            with patch.object(ledger, "CSV_PATH", path), redirect_stdout(StringIO()):
                result = ledger.main(["migrate"])

            self.assertEqual(result, 0)
            self.assertEqual(ledger.read_csv(path), rows)

    def test_migrate_preserves_evidence_from_intermediate_schema(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "ledger.csv"
            rows = make_rows()
            rows[0] = ledger.Row(
                **{
                    **rows[0].__dict__,
                    "audit_evidence_ref": "lib/example.dart#reader",
                }
            )
            with path.open("w", encoding="utf-8", newline="") as handle:
                writer = csv.DictWriter(
                    handle,
                    fieldnames=ledger.EVIDENCE_CSV_FIELDS,
                    lineterminator="\n",
                )
                writer.writeheader()
                writer.writerows(
                    {field: row.as_csv()[field] for field in ledger.EVIDENCE_CSV_FIELDS}
                    for row in rows
                )

            with patch.object(ledger, "CSV_PATH", path), redirect_stdout(StringIO()):
                result = ledger.main(["migrate"])

            self.assertEqual(result, 0)
            migrated = ledger.read_csv(path)
            self.assertEqual(migrated[0].audit_evidence_ref, "lib/example.dart#reader")
            self.assertEqual(migrated[0].audit_note, "")

    def test_rejects_non_sequential_id(self):
        rows = make_rows()
        rows[50] = ledger.Row(**{**rows[50].__dict__, "row_id": "UP-0052"})

        with self.assertRaisesRegex(ledger.LedgerError, "UP-0051"):
            ledger.validate_rows(rows)

    def test_rejects_duplicate_path(self):
        rows = make_rows()
        rows[1] = ledger.Row(**{**rows[1].__dict__, "source_path": rows[0].source_path})

        with self.assertRaisesRegex(ledger.LedgerError, "duplicate source path"):
            ledger.validate_rows(rows)

    def test_rejects_wrong_source_status_totals(self):
        rows = make_rows()
        rows[0] = ledger.Row(**{**rows[0].__dict__, "source_status": "M"})

        with self.assertRaisesRegex(ledger.LedgerError, "Expected source status counts"):
            ledger.validate_rows(rows)

    def test_source_check_rejects_rows_reordered_within_status(self):
        rows = make_rows()
        first_path = rows[0].source_path
        last_added_path = rows[562].source_path
        rows[0] = ledger.Row(**{**rows[0].__dict__, "source_path": last_added_path})
        rows[562] = ledger.Row(**{**rows[562].__dict__, "source_path": first_path})
        ledger.validate_rows(rows)
        source_paths = {row.source_path for row in rows}

        with (
            patch.object(
                ledger,
                "_git",
                side_effect=[ledger.SOURCE_BASE.encode(), ledger.SOURCE_HEAD.encode()],
            ),
            patch.object(
                ledger,
                "source_diff",
                return_value={row.source_path: row.source_status for row in make_rows()},
            ),
            patch.object(ledger, "_git_path_set", return_value=source_paths),
        ):
            with self.assertRaisesRegex(ledger.LedgerError, "pinned GymMane diff order"):
                ledger.validate_source(rows, ledger.Path.cwd())

    def test_parses_name_status_git_output(self):
        output = b"A\x00added.txt\x00M\x00modified.txt\x00D\x00deleted.txt\x00"
        with patch.object(ledger, "_git", return_value=output):
            self.assertEqual(
                ledger.source_diff(ledger.Path("unused")),
                {"added.txt": "A", "modified.txt": "M", "deleted.txt": "D"},
            )

    def test_pinned_arb_membership_counts_and_exact_differences(self):
        shared = {f"shared{index}" for index in range(2924)}
        source_only = {f"source{index}" for index in range(180)}
        local_only = {f"local{index}" for index in range(381)}

        comparison = ledger.compare_english_arb_keys(
            shared | source_only,
            shared | local_only,
        )

        self.assertEqual(len(comparison["shared"]), 2924)
        self.assertEqual(len(comparison["source_only"]), 180)
        self.assertEqual(len(comparison["local_only"]), 381)

    def test_arb_membership_rejects_an_unaccounted_key_delta(self):
        shared = {f"shared{index}" for index in range(2924)}
        source_only = {f"source{index}" for index in range(180)}
        local_only = {f"local{index}" for index in range(381)}

        with self.assertRaisesRegex(ledger.LedgerError, "membership/counts changed"):
            ledger.compare_english_arb_keys(
                shared | source_only | {"unexpected"},
                shared | local_only,
            )

    def test_batch1_progress_uses_scoped_path_rows_and_verified_only(self):
        scoped_paths = [
            *(f"lib/catalog/catalog{index}.dart" for index in range(7)),
            *(f"lib/l10n/app{index}.arb" for index in range(52)),
            *sorted(ledger.BATCH1_TEST_PATHS),
        ]
        self.assertEqual(len(scoped_paths), 66)
        rows = make_rows()
        for index, path in enumerate(scoped_paths):
            rows[index] = ledger.Row(
                row_id=rows[index].row_id,
                source_status=rows[index].source_status,
                source_path=path,
                local_exact_path="P",
                disposition="REFRESH*",
                audit_status="VERIFIED" if index < 5 else "OPEN",
                sync_status="NOT STARTED",
            )

        self.assertIn("5/66 VERIFIED (7.6%)", ledger.batch1_progress(rows))

    def test_generated_audit_status_tracks_csv_and_is_idempotent(self):
        scoped_paths = [
            *(f"lib/catalog/catalog{index}.dart" for index in range(7)),
            *(f"lib/l10n/app{index}.arb" for index in range(52)),
            *sorted(ledger.BATCH1_TEST_PATHS),
        ]
        rows = make_rows()
        for index, path in enumerate(scoped_paths):
            rows[index] = ledger.Row(
                row_id=rows[index].row_id,
                source_status=rows[index].source_status,
                source_path=path,
                local_exact_path="P",
                disposition="REFRESH*",
                audit_status="VERIFIED" if index < 5 else "OPEN",
                sync_status="NOT STARTED",
            )

        initial = (
            "Report\n"
            f"{ledger.STATUS_BEGIN_MARKER}\nold status\n"
            f"{ledger.STATUS_END_MARKER}\nTail\n"
        )
        status = ledger.render_audit_status(rows)
        rendered = ledger._replace_generated_status(initial, status)
        self.assertIn("5/66 VERIFIED (7.6%)", rendered)
        self.assertIn(
            "426 baseline keys (40 awards, 22 routes, 9 routine arrangement",
            rendered,
        )
        self.assertIn(
            "1 muscle see exercises); 180/180 current GymMane-only keys accounted; "
            "246 baseline keys are now shared; 0 remain unmapped.",
            rendered,
        )
        self.assertIn(
            "GymMane 3,104; Jesselicious 3,305; shared 2,924; "
            "GymMane-only 180; Jesselicious-only 381.",
            rendered,
        )
        self.assertEqual(ledger._replace_generated_status(rendered, status), rendered)

    def test_generated_audit_status_preserves_crlf(self):
        initial = (
            f"Prefix\r\n{ledger.STATUS_BEGIN_MARKER}\r\nold status\r\n"
            f"{ledger.STATUS_END_MARKER}\r\nTail\r\n"
        )
        status = "\n".join(
            [ledger.STATUS_BEGIN_MARKER, "- first", "- second", ledger.STATUS_END_MARKER]
        )

        rendered = ledger._replace_generated_status(initial, status)

        self.assertNotIn("\n", rendered.replace("\r\n", ""))
        self.assertEqual(ledger._replace_generated_status(rendered, status), rendered)

    def test_generated_audit_status_requires_exactly_one_marker_pair(self):
        with self.assertRaisesRegex(ledger.LedgerError, "markers are missing"):
            ledger._replace_generated_status("No markers here", "status")

    def test_crosswalk_parser_extracts_explicit_arb_members(self):
        heading = "### Example crosswalk"
        handoff = f"{heading}\n- Exact keys: `alphaKey`, `betaKey`\n\n### Next section\n"

        self.assertEqual(
            ledger._crosswalk_keys(handoff, heading, "Exact keys:"),
            {"alphaKey", "betaKey"},
        )

    def test_crosswalk_parser_extracts_multiline_arb_members(self):
        heading = "### Example crosswalk"
        handoff = (
            f"{heading}\n"
            "- Exact keys:\n"
            "  `alphaKey`, `betaKey`\n"
            "  `gammaKey`\n"
            "- Source evidence follows.\n"
            "  `notAKeyListMember`\n"
            "\n### Next section\n"
        )

        self.assertEqual(
            ledger._crosswalk_keys(handoff, heading, "Exact keys:"),
            {"alphaKey", "betaKey", "gammaKey"},
        )

    def test_unreferenced_arb_candidate_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "unreferenced_candidates"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 2)
        self.assertEqual(keys, {"aboutToolsTitle", "aboutToolsWhy"})

    def test_pressure_screen_arb_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "pressure_screen"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 12)
        self.assertEqual(
            keys,
            {
                "bpAvgPulse",
                "bpCrisis",
                "bpDeleteTitle",
                "bpElevated",
                "bpEmpty",
                "bpGuide",
                "bpInNormal",
                "bpNormal",
                "bpReadings",
                "bpShare",
                "bpStage1",
                "bpStage2",
            },
        )

    def test_routes_beta_hint_crosswalk_has_exact_member(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "routes_beta_hint"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 1)
        self.assertEqual(keys, {"routesBetaHint"})

    def test_about_contact_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "about_contact"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 2)
        self.assertEqual(keys, {"aboutContact", "writeToMe"})

    def test_activity_guidance_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "activity_guidance"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 6)
        self.assertEqual(
            keys,
            {
                "actActiveHint",
                "actLightHint",
                "actModerateHint",
                "actSedentaryHint",
                "activityFromWorkouts",
                "activityUse",
            },
        )

    def test_beta_about_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "beta_nutrition_about"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 9)
        self.assertEqual(
            keys,
            {
                "betaAboutData",
                "betaAboutDataTitle",
                "betaAboutIdeas",
                "betaAboutNext",
                "betaAboutNextTitle",
                "betaAboutTitle",
                "betaAboutWhy",
                "betaAboutWhyTitle",
                "nutritionAboutIdeasTitle",
            },
        )

    def test_auto_backup_sync_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "auto_backup_sync"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(
            keys,
            {"autoBackupKeepSync", "autoBackupKeepSyncHint", "autoBackupShareHint"},
        )

    def test_ai_setting_crosswalk_has_exact_member(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "ai_setting"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 1)
        self.assertEqual(keys, {"aiSetting"})

    def test_routine_body_map_crosswalk_has_exact_member(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "routine_body_map"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 1)
        self.assertEqual(keys, {"bodyMap"})

    def test_color_picker_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "color_picker"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 2)
        self.assertEqual(keys, {"colorPickTitle", "colorPickUse"})

    def test_day_start_setting_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "day_start_setting"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(
            keys,
            {"dayStartHint", "dayStartMidnight", "dayStartSetting"},
        )

    def test_detailed_target_ui_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "detailed_target_ui"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(
            keys,
            {"detailSelected", "detailTargets", "detailZero"},
        )

    def test_cardio_session_feel_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "cardio_session_feel"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 8)
        self.assertEqual(
            keys,
            {
                "feelStars",
                "feelStrain",
                "feelTitle",
                "strainLevel1",
                "strainLevel2",
                "strainLevel3",
                "strainLevel4",
                "strainLevel5",
            },
        )

    def test_festive_season_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "festive_season"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 7)
        self.assertEqual(
            keys,
            {
                "festiveChristmas",
                "festiveEve",
                "festiveKings",
                "festiveNewYear",
                "festiveNewYearsEve",
                "festiveSetting",
                "festiveSettingHint",
            },
        )

    def test_filter_pin_messages_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "filter_pin_messages"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 2)
        self.assertEqual(keys, {"filterPinHint", "filterUnpinned"})

    def test_health_connect_controls_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "health_connect_controls"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 5)
        self.assertEqual(
            keys,
            {
                "hcFoodWrite",
                "hcFoodWriteHint",
                "hcSection",
                "healthLinkWorkouts",
                "healthLinkWorkoutsHint",
            },
        )

    def test_streak_faq_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "streak_faq"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 2)
        self.assertEqual(keys, {"helpStreakA", "helpStreakQ"})

    def test_hevy_paste_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "hevy_paste"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 4)
        self.assertEqual(
            keys,
            {"hevyImport", "hevyPasteHint", "hevyPasteNothing", "hevyPasteRow"},
        )

    def test_history_session_menu_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "history_session_menu"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(
            keys,
            {"historyAllWarmup", "historyAsRoutine", "historyUnmarkWarmup"},
        )

    def test_import_guidance_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "import_guidance"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 2)
        self.assertEqual(keys, {"importAppsHint", "importPasteHintNoAi"})

    def test_photo_moment_notes_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "photo_moment_notes"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(
            keys,
            {"momentAddNote", "momentNoteHint", "momentNoteTitle"},
        )

    def test_bodyweight_averages_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "bodyweight_averages"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 2)
        self.assertEqual(keys, {"monthlyAvgTitle", "yearlyAvgTitle"})

    def test_progression_guidance_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "progression_guidance"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(keys, {"nextTough", "nextWave", "nextWaveLight"})

    def test_recovery_notifications_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "recovery_notifications"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 7)
        self.assertEqual(
            keys,
            {
                "notifRecoveryChannel",
                "notifRecoveryChannelWhy",
                "notifRecoveryGoal",
                "notifRecoveryGoalAt",
                "notifRecoveryLiveChannel",
                "notifRecoveryLiveChannelWhy",
                "notifRecoveryPhaseNow",
            },
        )

    def test_recovery_entry_time_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "recovery_entry_time"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(
            keys,
            {"recoveryErrFuture", "recoveryWhen", "recoveryWhenHelp"},
        )

    def test_sticker_creation_motion_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "sticker_creation_motion"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(
            keys,
            {"stickerAdd", "stickerMotionComet", "stickerMotionDraw"},
        )

    def test_exercise_plate_settings_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "exercise_plate_settings"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 4)
        self.assertEqual(
            keys,
            {
                "openExerciseSettings",
                "platesFrom",
                "platesSetYours",
                "platesStandard",
            },
        )

    def test_progression_controls_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "progression_controls"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 14)
        self.assertEqual(
            keys,
            {
                "progEffortCap",
                "progScheme",
                "progSchemeDrop",
                "progSchemeNext",
                "progSchemePyramidHint",
                "progSchemeTopHint",
                "progWave",
                "progWaveExtra",
                "progWaveFail",
                "progWaveHint",
                "progWaveNoTm",
                "progWaveStep",
                "progWaveTm",
                "progWaveWeek",
            },
        )

    def test_yearly_recap_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "yearly_recap"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 8)
        self.assertEqual(
            keys,
            {
                "recapBestMonth",
                "recapYearFoodStarKicker",
                "recapYearFreshKicker",
                "recapYearLiftKicker",
                "recapYearMuscleKicker",
                "recapYearShareKicker",
                "recapYearWorkoutsKicker",
                "yearCardTitle",
            },
        )

    def test_rep_hold_controls_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "rep_hold_controls"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 5)
        self.assertEqual(
            keys,
            {"repHold", "repHoldHint", "repHoldOn", "repOfN", "startRepHold"},
        )

    def test_save_workflow_getters_have_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "save_workflow_getters"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 2)
        self.assertEqual(keys, {"saveChangesPickBody", "savedToMyFoods"})

    def test_ffmi_sex_crosswalk_has_exact_member(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "ffmi_sex"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 1)
        self.assertEqual(keys, {"sexLabel"})

    def test_stretch_session_getters_have_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "stretch_session_getters"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 4)
        self.assertEqual(
            keys,
            {
                "stretchAddHint",
                "stretchAddToSession",
                "stretchStartHint",
                "stretchStartNow",
            },
        )

    def test_supplement_history_order_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "supplement_history_order"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 8)
        self.assertEqual(
            keys,
            {
                "suppHistoryBody",
                "suppHistoryDone",
                "suppHistoryNo",
                "suppHistoryTitle",
                "suppHistoryYes",
                "suppOrderByTime",
                "suppOrderHint",
                "suppOrderTitle",
            },
        )

    def test_calisthenics_template_blurb_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "calisthenics_template_blurbs"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(
            keys,
            {"tplCalisPull", "tplCalisPush", "tplCalisSquat"},
        )

    def test_warmup_ramp_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "warmup_ramp_controls"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 7)
        self.assertEqual(
            keys,
            {
                "rampAdd",
                "rampPct",
                "rampRemove",
                "rampReps",
                "rampReset",
                "rampStep",
                "rampUsed",
            },
        )

    def test_wear_hold_to_finish_hint_crosswalk_has_exact_member(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "wear_hold_to_finish_hint"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 1)
        self.assertEqual(keys, {"holdToFinish"})

    def test_voice_language_controls_crosswalk_has_exact_members(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "voice_language_controls"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 3)
        self.assertEqual(
            keys,
            {"voiceLangHint", "voiceLangLabel", "voiceLangSame"},
        )

    def test_in_routines_filter_label_crosswalk_has_exact_member(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "in_routines_filter_label"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 1)
        self.assertEqual(keys, {"inYourRoutines"})

    def test_muscle_see_exercises_crosswalk_has_exact_member(self):
        _, heading, label, expected_count = next(
            crosswalk
            for crosswalk in ledger.ARB_CROSSWALKS
            if crosswalk[0] == "muscle_see_exercises"
        )

        keys = ledger._crosswalk_keys(ledger.read_handoff(), heading, label)

        self.assertEqual(expected_count, 1)
        self.assertEqual(keys, {"muscleSeeExercises"})

    def test_arb_crosswalk_checks_membership_and_generated_accessor_presence(self):
        heading = "### Example crosswalk"
        label = "Exact keys:"
        handoff = f"{heading}\n- Exact keys: `alphaKey`, `betaKey`\n\n### Next section\n"
        comparison = {
            "shared": set(),
            "source_only": {"alphaKey", "betaKey", "unmappedKey"},
        }

        with patch.object(ledger, "ARB_CROSSWALKS", (("example", heading, label, 2),)):
            groups = ledger.validate_arb_crosswalks(
                handoff,
                comparison,
                {"alphaKey", "betaKey"},
                set(),
            )
            self.assertEqual(groups["accounted_source_only"], 2)
            self.assertEqual(groups["unmapped_source_only"], 1)

            with self.assertRaisesRegex(ledger.LedgerError, "not present in the pinned GymMane ARB"):
                ledger.validate_arb_crosswalks(
                    handoff,
                    {"shared": set(), "source_only": {"alphaKey", "unmappedKey"}},
                    {"alphaKey", "betaKey"},
                    set(),
                )

            with self.assertRaisesRegex(ledger.LedgerError, "lack pinned GymMane generated accessors"):
                ledger.validate_arb_crosswalks(
                    handoff,
                    comparison,
                    {"alphaKey"},
                    set(),
                )

            with self.assertRaisesRegex(ledger.LedgerError, "unexpectedly have Jesselicious accessors"):
                ledger.validate_arb_crosswalks(
                    handoff,
                    comparison,
                    {"alphaKey", "betaKey"},
                    {"betaKey"},
                )

    def test_arb_crosswalk_counts_keys_that_became_shared(self):
        heading = "### Example crosswalk"
        label = "Exact keys:"
        handoff = f"{heading}\n- Exact keys: `alphaKey`, `betaKey`\n\n### Next section\n"
        comparison = {
            "shared": {"betaKey"},
            "source_only": {"alphaKey", "unmappedKey"},
        }

        with patch.object(ledger, "ARB_CROSSWALKS", (("example", heading, label, 2),)):
            groups = ledger.validate_arb_crosswalks(
                handoff,
                comparison,
                {"alphaKey", "betaKey"},
                {"betaKey"},
            )

        self.assertEqual(groups["accounted_source_only"], 1)
        self.assertEqual(groups["crosswalk_shared_keys"], 1)
        self.assertEqual(groups["unmapped_source_only"], 1)

        with patch.object(ledger, "ARB_CROSSWALKS", (("example", heading, label, 2),)):
            with self.assertRaisesRegex(
                ledger.LedgerError, "shared crosswalk keys lack Jesselicious generated accessors"
            ):
                ledger.validate_arb_crosswalks(
                    handoff,
                    comparison,
                    {"alphaKey", "betaKey"},
                    set(),
                )

    def test_generated_accessor_parser_handles_getters_and_plural_methods(self):
        dart = b"""\
String get routeDistanceCaps => 'DISTANCE';
String routesAdded(int n) { return '$n routes added'; }
"""

        self.assertEqual(
            ledger._dart_string_accessors(dart, "generated.dart"),
            {"routeDistanceCaps", "routesAdded"},
        )

    def test_implemented_residual_keys_are_shared_with_generated_accessors(self):
        expected = {
            "arrangeAction",
            "arrangeNothing",
            "arrangePair",
            "arrangePairDone",
            "arrangePairHint",
            "arrangeSpread",
            "arrangeSpreadDone",
            "arrangeSpreadHint",
            "arrangeTitle",
            "repHold",
            "repHoldHint",
            "repHoldOn",
            "repOfN",
            "notifRecoveryGoal",
            "notifRecoveryPhaseNow",
            "nextTough",
            "nextWave",
            "nextWaveLight",
            "awardWorkouts500Line",
            "awardWorkouts500Name",
            "awardWinterLine",
            "awardWinterName",
            "bpAvgPulse",
            "bpCrisis",
            "bpDeleteTitle",
            "bpElevated",
            "bpEmpty",
            "bpGuide",
            "bpInNormal",
            "bpNormal",
            "bpReadings",
            "bpShare",
            "bpStage1",
            "bpStage2",
            "hcSection",
            "hcFoodWrite",
            "hcFoodWriteHint",
            "healthLinkWorkouts",
            "healthLinkWorkoutsHint",
            "tplCalisPush",
            "tplCalisPull",
            "tplCalisSquat",
            "saveChangesPickBody",
            "shareInstagramStory",
            "startRepHold",
            "voicePointStart",
            "wearHeartLive",
            "weightDeleteTitle",
            "widgetGlassHint",
            "widgetGlassSetting",
            "widgetOpacity",
            "widgetNutritionOffHome",
            "suppHistoryBody",
            "suppHistoryDone",
            "suppHistoryNo",
            "suppHistoryTitle",
            "suppHistoryYes",
            "suppOrderByTime",
            "suppOrderHint",
            "suppOrderTitle",
            "momentAddNote",
            "momentNoteHint",
            "momentNoteTitle",
            "helpStreakQ",
            "helpStreakA",
        }
        self.assertEqual(ledger.IMPLEMENTED_SHARED_KEYS, expected)
        comparison = {"shared": expected, "source_only": set(), "local_only": set()}

        self.assertEqual(
            ledger.validate_implemented_shared_keys(comparison, expected, expected),
            65,
        )
        with self.assertRaisesRegex(ledger.LedgerError, "are not shared"):
            ledger.validate_implemented_shared_keys(
                {**comparison, "shared": expected - {"voicePointStart"}},
                expected,
                expected,
            )
        with self.assertRaisesRegex(ledger.LedgerError, "lack Jesselicious generated accessors"):
            ledger.validate_implemented_shared_keys(comparison, expected, expected - {"voicePointStart"})

    def test_generated_replacement_adds_and_updates_markers(self):
        initial = "Heading\n\n" + ledger.TABLE_HEADER + "\n| --- | --- | --- | --- | --- | --- | --- |\n"
        rows = make_rows()
        rendered = ledger._replace_generated_table(initial, ledger.render_table(rows))
        self.assertIn(ledger.BEGIN_MARKER, rendered)
        self.assertIn(ledger.END_MARKER, rendered)
        self.assertEqual(ledger.parse_table_rows(rendered), rows)

        updated = ledger._replace_generated_table(rendered, ledger.render_table(rows))
        self.assertEqual(updated, rendered)


class ScenarioLedgerValidationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.path_rows = ledger.read_csv()

    def setUp(self):
        self.scenarios = make_scenarios()

    def scenario(self, scenario_id):
        return next(row for row in self.scenarios if row["scenario_id"] == scenario_id)

    def reference_sets(self):
        source_fields = ("gymmane_source_ref", "gymmane_test_ref")
        local_fields = ("jesselicious_source_ref", "jesselicious_test_ref")
        source_paths = {
            path
            for row in self.scenarios
            for field in source_fields
            for path in ledger._scenario_reference_paths(row[field])
        }
        local_paths = {
            path
            for row in self.scenarios
            for field in local_fields
            for path in ledger._scenario_reference_paths(row[field])
        }
        local_paths.intersection_update(ledger._git_path_set(ledger.ROOT, ledger.SCENARIO_LOCAL_HEAD))
        return source_paths, local_paths

    def test_seed_has_stable_test_and_behavior_inventory(self):
        ledger.validate_scenarios(self.scenarios, self.path_rows)

        self.assertEqual(len(self.scenarios), 24)
        self.assertEqual(
            sum(row["record_type"] == "TEST_OBLIGATION" for row in self.scenarios),
            12,
        )
        self.assertEqual(
            sum(row["record_type"] == "BEHAVIOR_SCENARIO" for row in self.scenarios),
            12,
        )

    def test_scenario_update_changes_only_requested_row_fields(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "scenarios.csv"
            path.write_bytes(ledger.SCENARIO_CSV_PATH.read_bytes())
            before = ledger.read_scenarios(path)

            updated = ledger.update_scenario_row(
                "B3-T001",
                {
                    "test_execution_result": "PASSED",
                    "evidence_ref": "flutter test mcp/test/mcp_test.dart; exit 0",
                },
                path,
                self.path_rows,
            )

            after = ledger.read_scenarios(path)
            self.assertEqual(updated["test_execution_result"], "PASSED")
            self.assertEqual(updated["evidence_ref"], "flutter test mcp/test/mcp_test.dart; exit 0")
            self.assertEqual(
                [row for row in after if row["scenario_id"] != "B3-T001"],
                [row for row in before if row["scenario_id"] != "B3-T001"],
            )
            self.assertEqual(
                next(row for row in after if row["scenario_id"] == "B3-T001")["title"],
                next(row for row in before if row["scenario_id"] == "B3-T001")["title"],
            )

    def test_invalid_scenario_update_does_not_write_csv(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "scenarios.csv"
            path.write_bytes(ledger.SCENARIO_CSV_PATH.read_bytes())
            before = path.read_bytes()

            with self.assertRaisesRegex(ledger.LedgerError, "invalid test execution result"):
                ledger.update_scenario_row(
                    "B3-T001", {"test_execution_result": "DONE"}, path, self.path_rows
                )

            self.assertEqual(path.read_bytes(), before)

    def test_scenario_update_rejects_identity_and_unknown_fields(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "scenarios.csv"
            path.write_bytes(ledger.SCENARIO_CSV_PATH.read_bytes())

            with self.assertRaisesRegex(ledger.LedgerError, "cannot be updated"):
                ledger.update_scenario_row("B3-T001", {"scenario_id": "B3-T002"}, path, self.path_rows)
            with self.assertRaisesRegex(ledger.LedgerError, "unknown scenario field"):
                ledger.update_scenario_row("B3-T001", {"unknown_field": "value"}, path, self.path_rows)

    def test_scenario_update_cli_writes_the_register(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "scenarios.csv"
            path.write_bytes(ledger.SCENARIO_CSV_PATH.read_bytes())
            output = StringIO()

            with patch.object(ledger, "SCENARIO_CSV_PATH", path), redirect_stdout(output):
                result = ledger.main(
                    [
                        "scenario-update",
                        "B3-T001",
                        "--set",
                        "test_execution_result=PASSED",
                        "--set",
                        "evidence_ref=flutter test mcp/test/mcp_test.dart; exit 0",
                    ]
                )

            self.assertEqual(result, 0)
            self.assertIn("B3-T001", output.getvalue())
            updated = next(
                row for row in ledger.read_scenarios(path) if row["scenario_id"] == "B3-T001"
            )
            self.assertEqual(updated["test_execution_result"], "PASSED")
        self.assertEqual(
            sum(row["record_type"] == "BEHAVIOR_SCENARIO" for row in self.scenarios),
            12,
        )

    def test_reader_rejects_schema_drift(self):
        with TemporaryDirectory() as directory:
            path = ledger.Path(directory) / "scenarios.csv"
            path.write_text("scenario_id\nB3-T001\n", encoding="utf-8")

            with self.assertRaisesRegex(ledger.LedgerError, "Scenario CSV header must be exactly"):
                ledger.read_scenarios(path)

    def test_rejects_missing_and_duplicate_scenario_ids(self):
        self.scenarios[0]["scenario_id"] = ""
        with self.assertRaisesRegex(ledger.LedgerError, "invalid Batch 3 ID"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

        self.scenarios = make_scenarios()
        self.scenarios[1]["scenario_id"] = self.scenarios[0]["scenario_id"]
        with self.assertRaisesRegex(ledger.LedgerError, "duplicate scenario ID"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

    def test_rejects_invalid_status_values(self):
        self.scenario("B3-S001")["review_status"] = "DONE"

        with self.assertRaisesRegex(ledger.LedgerError, "invalid review status"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

    def test_verified_review_and_passed_test_require_evidence(self):
        row = self.scenario("B3-S001")
        row["review_status"] = "VERIFIED"
        row["evidence_ref"] = "NOT_REVIEWED"
        with self.assertRaisesRegex(ledger.LedgerError, "VERIFIED review requires"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

        self.scenarios = make_scenarios()
        test_row = self.scenario("B3-T001")
        test_row["review_status"] = "REVIEWED"
        test_row["test_execution_result"] = "PASSED"
        test_row["evidence_ref"] = "NOT_REVIEWED"
        with self.assertRaisesRegex(ledger.LedgerError, "successful test result requires"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

    def test_passed_with_skips_requires_evidence_and_is_counted(self):
        test_row = self.scenario("B3-T005")
        test_row["test_execution_result"] = "PASSED_WITH_SKIPS"
        test_row["evidence_ref"] = (
            "TEST_RUN@GymMane:782a9960eac14ac7009f43ea1987556c5fada6d7; "
            "flutter test test/gymkeeper_import_test.dart; exit 0; 3 skipped"
        )
        ledger.validate_scenarios(self.scenarios, self.path_rows)
        self.assertIn("PASSED_WITH_SKIPS 1", "\n".join(ledger.render_batch3_status(self.scenarios)))

        test_row["evidence_ref"] = "NOT_REVIEWED"
        with self.assertRaisesRegex(ledger.LedgerError, "successful test result requires"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

    def test_rejects_invalid_path_and_scenario_cross_references(self):
        self.scenario("B3-T001")["related_up_ids"] = "UP-9999"
        with self.assertRaisesRegex(ledger.LedgerError, "invalid path-ledger cross-reference"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

        self.scenarios = make_scenarios()
        self.scenario("B3-T001")["related_scenario_ids"] = "B3-S999"
        with self.assertRaisesRegex(ledger.LedgerError, "invalid related scenario ID"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

    def test_unresolved_disposition_requires_downstream_destination(self):
        row = self.scenario("B3-S001")
        row["parity_disposition"] = "MISSING"
        row["downstream_batch"] = "NONE"

        with self.assertRaisesRegex(ledger.LedgerError, "requires a downstream destination"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

    def test_batch_one_and_two_dependencies_cannot_become_active_work(self):
        row = self.scenario("B3-S004")
        row["cross_batch_dependency"] = "Batch 1 catalog dependency"
        row["downstream_action"] = "Review only; do not make Batch 1 work active."
        with self.assertRaisesRegex(ledger.LedgerError, "must remain explicitly parked"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

        self.scenarios = make_scenarios()
        row = self.scenario("B3-S004")
        row["downstream_batch"] = "Batch 1 implementation"
        with self.assertRaisesRegex(ledger.LedgerError, "cannot be an active downstream destination"):
            ledger.validate_scenarios(self.scenarios, self.path_rows)

    def test_pinned_reference_check_rejects_stale_source_or_local_paths(self):
        source_paths, local_paths = self.reference_sets()
        source_paths.discard("lib/services/live_channel.dart")
        worktree_paths = ledger._worktree_changed_path_set(ledger.ROOT)
        with (
            patch.object(ledger, "_git_path_set", side_effect=[source_paths, local_paths]),
            patch.object(ledger, "_worktree_changed_path_set", return_value=worktree_paths),
        ):
            with self.assertRaisesRegex(ledger.LedgerError, "stale or absent gymmane_source_ref"):
                ledger.validate_scenario_references(self.scenarios, ledger.Path("gymmane"))

        source_paths, local_paths = self.reference_sets()
        local_paths.discard("lib/services/live_workout.dart")
        worktree_paths = ledger._worktree_changed_path_set(ledger.ROOT)
        worktree_paths.discard("lib/services/live_workout.dart")
        with (
            patch.object(ledger, "_git_path_set", side_effect=[source_paths, local_paths]),
            patch.object(ledger, "_worktree_changed_path_set", return_value=worktree_paths),
        ):
            with self.assertRaisesRegex(ledger.LedgerError, "stale or absent jesselicious_source_ref"):
                ledger.validate_scenario_references(self.scenarios, ledger.Path("gymmane"))

    def test_active_worktree_reference_requires_changed_existing_path_and_evidence(self):
        source_paths, local_paths = self.reference_sets()
        with TemporaryDirectory() as directory:
            root = ledger.Path(directory)
            (root / "lib").mkdir()
            (root / "test").mkdir()
            (root / "lib" / "new_feature.dart").write_text("// current worktree source\n", encoding="utf-8")
            (root / "test" / "new_feature_test.dart").write_text("// current worktree test\n", encoding="utf-8")
            row = self.scenario("B3-T001")
            row["jesselicious_source_ref"] = "lib/new_feature.dart"
            row["jesselicious_test_ref"] = "test/new_feature_test.dart"
            row["evidence_ref"] = (
                f"WORKTREE_REF@{ledger.LOCAL_HEAD}:lib/new_feature.dart; "
                f"WORKTREE_REF@{ledger.LOCAL_HEAD}:test/new_feature_test.dart"
            )
            with (
                patch.object(ledger, "ROOT", root),
                patch.object(ledger, "_git_path_set", side_effect=[source_paths, local_paths] * 2),
                patch.object(
                    ledger,
                    "_worktree_changed_path_set",
                    side_effect=[
                        {"lib/new_feature.dart", "test/new_feature_test.dart"},
                        {"lib/new_feature.dart"},
                    ],
                ),
            ):
                ledger.validate_scenario_references([row], ledger.Path("gymmane"))
                with self.assertRaisesRegex(ledger.LedgerError, "stale or absent jesselicious_test_ref"):
                    ledger.validate_scenario_references([row], ledger.Path("gymmane"))

    def test_source_only_test_must_remain_absent_at_local_revision(self):
        source_paths, local_paths = self.reference_sets()
        local_paths.add("test/day_start_test.dart")
        with patch.object(ledger, "_git_path_set", side_effect=[source_paths, local_paths]):
            with self.assertRaisesRegex(ledger.LedgerError, "source-only test unexpectedly exists"):
                ledger.validate_scenario_references(self.scenarios, ledger.Path("gymmane"))

    def test_generated_batch3_status_is_deterministic_and_keeps_gate_open(self):
        scenarios = make_scenarios()
        for row in scenarios:
            if row["record_type"] == "TEST_OBLIGATION":
                row["test_execution_result"] = "NOT_RUN"
        open_row = next(row for row in scenarios if row["scenario_id"] == "B3-S001")
        open_row["review_status"] = "UNREVIEWED"
        open_row["evidence_ref"] = "NOT_REVIEWED"
        open_row["parity_disposition"] = "UNKNOWN"
        open_row["downstream_batch"] = "Batch 3 evidence review"
        first = ledger.render_audit_status(self.path_rows, scenarios)
        second = ledger.render_audit_status(self.path_rows, scenarios)

        self.assertEqual(first, second)
        self.assertIn("12 source-only test obligations", first)
        self.assertIn("NOT_RUN 12; PASSED 0; PASSED_WITH_SKIPS 0; FAILED 0", first)
        self.assertIn("Batch 3 evidence gate: OPEN", first)
        self.assertIn("do not imply semantic equivalence or successful runtime tests", first)

    def test_closure_gate_requires_review_evidence_and_later_destinations(self):
        open_row = self.scenario("B3-S001")
        open_row["review_status"] = "UNREVIEWED"
        open_row["evidence_ref"] = "NOT_REVIEWED"
        open_row["parity_disposition"] = "UNKNOWN"
        open_row["downstream_batch"] = "Batch 3 evidence review"
        self.assertTrue(ledger.batch3_gate_blockers(self.scenarios))

        completed = make_scenarios()
        for row in completed:
            if row["scope_state"] == "ACTIVE":
                row["review_status"] = "REVIEWED"
                row["evidence_ref"] = "evidence/review.md#scenario"
            if row["scope_state"] in {"ACTIVE", "BLOCKED"}:
                row["downstream_batch"] = "Batch 4 implementation follow-up"

        self.assertEqual(ledger.batch3_gate_blockers(completed), [])

    def test_status_summary_and_manual_batch3_count_guard(self):
        initial = "Status: **931 OPEN; Batch 1 9/66**\nBody\n"
        rendered = ledger._replace_handoff_status_summary(initial)
        self.assertNotIn("9/66", rendered)
        self.assertEqual(ledger._replace_handoff_status_summary(rendered), rendered)

        generated = (
            f"{ledger.STATUS_BEGIN_MARKER}\nBatch 3 scenario ledger: 24 records.\n"
            f"{ledger.STATUS_END_MARKER}\n"
        )
        ledger.validate_no_manual_batch3_counts("Status: **Current counts are generated below.**\n" + generated)
        with self.assertRaisesRegex(ledger.LedgerError, "Batch 3 counts must appear only"):
            ledger.validate_no_manual_batch3_counts(generated + "Batch 3: 12/24 reviewed\n")


if __name__ == "__main__":
    unittest.main()
