#!/usr/bin/env python3
"""Validate, queue, update, and publish the pinned GymMane sync-audit inventory.

The CSV is the structured source for the inventory table in
gymmane_sync_handoff.md. Checks cover pinned path membership, English ARB key
membership, named key crosswalks, and publication consistency. Semantic audit
status still requires evidence review; the tool does not infer parity.
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import subprocess
import sys
import tempfile
from collections import Counter
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable


ROOT = Path(__file__).resolve().parents[1]
CSV_PATH = ROOT / "scripts" / "gymmane_sync_ledger.csv"
SCENARIO_CSV_PATH = ROOT / "scripts" / "gymmane_sync_scenarios.csv"
HANDOFF_PATH = ROOT / "gymmane_sync_handoff.md"
SOURCE_REPO_DEFAULT = ROOT.parent / "GymMane"
SOURCE_BASE = "de325c94d4bb5bcc8461bb52754b66494a2c229c"
SOURCE_HEAD = "782a9960eac14ac7009f43ea1987556c5fada6d7"
LOCAL_HEAD = "afc00f2b9cedeef40601b981968b133ba2493188"
SCENARIO_LOCAL_HEAD = "c5a994cf"
EXPECTED_COUNTS = {"A": 563, "M": 424, "D": 1}
EXPECTED_SOURCE_ONLY_TESTS = {
    "mcp/test/mcp_test.dart",
    "test/calisthenics_pack_test.dart",
    "test/day_start_test.dart",
    "test/detailed_muscles_test.dart",
    "test/gymkeeper_import_test.dart",
    "test/librepods_hrm_test.dart",
    "test/live_recovery_test.dart",
    "test/phase_clock_test.dart",
    "test/program_templates_test.dart",
    "test/russian_catalog_test.dart",
    "test/snow_app_test.dart",
    "test/snow_freeze_test.dart",
}
EXPECTED_TEST_ID_TO_PATH = {
    "B3-T001": "mcp/test/mcp_test.dart",
    "B3-T002": "test/calisthenics_pack_test.dart",
    "B3-T003": "test/day_start_test.dart",
    "B3-T004": "test/detailed_muscles_test.dart",
    "B3-T005": "test/gymkeeper_import_test.dart",
    "B3-T006": "test/librepods_hrm_test.dart",
    "B3-T007": "test/live_recovery_test.dart",
    "B3-T008": "test/phase_clock_test.dart",
    "B3-T009": "test/program_templates_test.dart",
    "B3-T010": "test/russian_catalog_test.dart",
    "B3-T011": "test/snow_app_test.dart",
    "B3-T012": "test/snow_freeze_test.dart",
}
EXPECTED_BEHAVIOR_SCENARIO_IDS = {f"B3-S{index:03d}" for index in range(1, 13)}
SCENARIO_ID = re.compile(r"B3-(?:T|S)\d{3}\Z")
SCENARIO_REFERENCE = re.compile(r"(?:[A-Za-z0-9_.-]+/)*[A-Za-z0-9_.-]+\.[A-Za-z0-9]+")
SCENARIO_REFERENCE_SENTINELS = {"UNKNOWN", "ABSENT", "NONE"}
SCENARIO_RECORD_TYPES = {"TEST_OBLIGATION", "BEHAVIOR_SCENARIO"}
SCENARIO_REVIEW_STATES = {"UNREVIEWED", "REVIEWED", "VERIFIED", "PARKED", "BLOCKED", "EXCLUDED"}
SCENARIO_PARITY_DISPOSITIONS = {"UNKNOWN", "PRESENT", "PARTIAL", "MISSING", "BLOCKED", "EXCLUDED"}
SCENARIO_EXECUTION_RESULTS = {
    "NOT_RUN",
    "PASSED",
    "PASSED_WITH_SKIPS",
    "FAILED",
    "BLOCKED_COMPILE_PRIOR",
    "NOT_APPLICABLE",
}
SCENARIO_SCOPE_STATES = {"ACTIVE", "PARKED_DEPENDENCY", "BLOCKED"}
LEGACY_CSV_FIELDS = (
    "id",
    "source_status",
    "source_path",
    "local_exact_path",
    "disposition",
    "audit_status",
    "sync_status",
)
EVIDENCE_CSV_FIELDS = (*LEGACY_CSV_FIELDS, "audit_evidence_ref")
CSV_FIELDS = (*EVIDENCE_CSV_FIELDS, "audit_note")
SCENARIO_FIELDS = (
    "scenario_id",
    "batch",
    "record_type",
    "category",
    "title",
    "gymmane_source_ref",
    "gymmane_test_ref",
    "jesselicious_source_ref",
    "jesselicious_test_ref",
    "source_revision",
    "local_revision",
    "evidence_ref",
    "test_execution_result",
    "review_status",
    "parity_disposition",
    "cross_batch_dependency",
    "scope_state",
    "downstream_batch",
    "downstream_action",
    "related_up_ids",
    "related_scenario_ids",
    "initial_note",
)
HANDOFF_STATUS_SUMMARY = (
    "Status: **Pinned inventory and English-ARB membership checks are tracked; semantic audit remains open. "
    "See the generated audit status below for current counts. The tracker validates records, not behavior parity or test execution.**"
)
TABLE_HEADER = (
    "| ID | Source status | Exact GymMane path | Local exact path | "
    "Provisional disposition | Audit | Sync |"
)
BEGIN_MARKER = "<!-- BEGIN GENERATED UPSTREAM PATH LEDGER -->"
END_MARKER = "<!-- END GENERATED UPSTREAM PATH LEDGER -->"
STATUS_BEGIN_MARKER = "<!-- BEGIN GENERATED AUDIT STATUS -->"
STATUS_END_MARKER = "<!-- END GENERATED AUDIT STATUS -->"
ROW_ID = re.compile(r"UP-(\d{4})\Z")
ALLOWED_SOURCE_STATUSES = {"A", "M", "D"}
ALLOWED_LOCAL_STATUSES = {"A", "P"}
ALLOWED_AUDIT_STATUSES = {"OPEN", "VERIFIED", "BLOCKED", "SUPERSEDED"}
ALLOWED_SYNC_STATUSES = {"NOT STARTED", "IN PROGRESS", "DONE", "EXCLUDED"}
ALLOWED_DISPOSITIONS = {
    "REFRESH*",
    "REFRESH+OVERLAY*",
    "PORT*",
    "ALREADY EQUIVALENT*",
    "EXCLUDE*",
}
ARB_PATH = "lib/l10n/app_en.arb"
ARB_ACCESSORS_PATH = "lib/l10n/app_localizations_en.dart"
ARB_EXPECTED_COUNTS = {
    "source": 3104,
    "local": 3305,
    "shared": 2924,
    "source_only": 180,
    "local_only": 381,
}
IMPLEMENTED_SHARED_KEYS = {
    "repHold",
    "repHoldHint",
    "repHoldOn",
    "repOfN",
    "notifRecoveryGoal",
    "notifRecoveryPhaseNow",
    "nextTough",
    "nextWave",
    "nextWaveLight",
    "awardWorkouts500Name",
    "awardWorkouts500Line",
    "awardWinterName",
    "awardWinterLine",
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
    "startRepHold",
    "arrangeTitle",
    "arrangeAction",
    "arrangeSpread",
    "arrangeSpreadHint",
    "arrangeSpreadDone",
    "arrangePair",
    "arrangePairHint",
    "arrangePairDone",
    "arrangeNothing",
    "voicePointStart",
    "wearHeartLive",
    "weightDeleteTitle",
    "widgetGlassHint",
    "widgetGlassSetting",
    "widgetOpacity",
    "widgetNutritionOffHome",
}
BATCH1_TEST_PATHS = {
    "test/detailed_muscles_test.dart",
    "test/exercise_alias_test.dart",
    "test/exercise_library_test.dart",
    "test/gamification_test.dart",
    "test/i18n_test.dart",
    "test/program_templates_test.dart",
    "test/russian_catalog_test.dart",
}
ARB_CROSSWALKS = (
    (
        "awards",
        "### Batch 1 awards: exact English source-only key/accessor slice",
        "**Exact GymMane-only English keys (40):**",
        40,
    ),
    (
        "routes",
        "### Batch 1 route English source-only key/accessor crosswalk",
        "GymMane’s exact 22 source-only English keys are",
        22,
    ),
    (
        "routine_arrangement",
        "### Batch 1 routine-arrangement English key/runtime crosswalk",
        "The exact nine GymMane-only English keys are",
        9,
    ),
    (
        "unreferenced_candidates",
        "### Batch 1 source-only unreferenced English ARB candidates",
        "The exact two candidate keys are",
        2,
    ),
    (
        "detailed_muscles",
        "### Batch 1 detailed-muscle English key/runtime crosswalk",
        "**Exact GymMane-only English keys (187):**",
        187,
    ),
    (
        "routes_additional_ui",
        "### Batch 1 remaining route-screen English key/runtime slice",
        "**Exact four additional GymMane-only English keys:**",
        4,
    ),
    (
        "route_bests",
        "### Batch 1 route-best English key/runtime slice",
        "**Exact three GymMane-only route-best English keys:**",
        3,
    ),
    (
        "pressure_screen",
        "### Batch 1 pressure-screen English key/accessor correction",
        "**Exact 12 GymMane-only English keys:**",
        12,
    ),
    (
        "routes_beta_hint",
        "### Batch 1 `routesBetaHint` Beta-settings hint correction",
        "**Exact GymMane-only English key:**",
        1,
    ),
    (
        "about_contact",
        "### Batch 1 About contact-section English key/accessor crosswalk",
        "**Exact GymMane-only About contact keys:**",
        2,
    ),
    (
        "activity_guidance",
        "### Batch 1 activity guidance English key/accessor crosswalk",
        "**Exact six GymMane-only activity-guidance keys:**",
        6,
    ),
    (
        "beta_nutrition_about",
        "### Batch 1 GymMane Beta/Nutrition About English key/accessor crosswalk",
        "**Exact nine GymMane-only Beta/Nutrition About keys:**",
        9,
    ),
    (
        "auto_backup_sync",
        "### Batch 1 automatic-backup sync-mode English key/accessor crosswalk",
        "**Exact three GymMane-only automatic-sync keys:**",
        3,
    ),
    (
        "ai_setting",
        "### Batch 1 global AI feature-preference English key/accessor crosswalk",
        "**Exact GymMane-only global AI-preference key:**",
        1,
    ),
    (
        "routine_body_map",
        "### Batch 1 routine-editor Body Map English key/accessor crosswalk",
        "**Exact GymMane-only routine-editor Body Map key:**",
        1,
    ),
    (
        "color_picker",
        "### Batch 1 custom color-picker English key/accessor crosswalk",
        "**Exact two GymMane-only custom color-picker keys:**",
        2,
    ),
    (
        "day_start_setting",
        "### Batch 1 training-day boundary English key/accessor crosswalk",
        "**Exact three GymMane-only training-day boundary keys:**",
        3,
    ),
    (
        "detailed_target_ui",
        "### Batch 1 detailed-target picker and breakdown English key/accessor crosswalk",
        "**Exact three GymMane-only detailed-target UI keys:**",
        3,
    ),
    (
        "cardio_session_feel",
        "### Batch 1 cardio Session Feel card key/accessor crosswalk",
        "**Exact eight GymMane-only cardio feel-check-in keys:**",
        8,
    ),
    (
        "festive_season",
        "### Batch 1 seasonal setting and holiday-label English key/accessor crosswalk",
        "**Exact seven GymMane-only seasonal and holiday-label keys:**",
        7,
    ),
    (
        "filter_pin_messages",
        "### Batch 1 exercise-filter pin/unpin English key/accessor crosswalk",
        "**Exact two GymMane-only exercise-filter pin/unpin keys:**",
        2,
    ),
    (
        "health_connect_controls",
        "### Batch 1 Health Connect workout/food controls crosswalk",
        "**Exact five GymMane-only Health Connect control keys:**",
        5,
    ),
    (
        "streak_faq",
        "### Batch 1 streak-setting help FAQ key/accessor crosswalk",
        "**Two baseline GymMane-only streak FAQ keys, now shared with Jesselicious:**",
        2,
    ),
    (
        "hevy_paste",
        "### Batch 1 Hevy clipboard-paste key/accessor crosswalk",
        "**Exact four GymMane-only Hevy paste-workflow keys:**",
        4,
    ),
    (
        "history_session_menu",
        "### Batch 1 workout-history session-menu key/accessor crosswalk",
        "**Exact three GymMane-only workout-history menu keys:**",
        3,
    ),
    (
        "import_guidance",
        "### Batch 1 import-app and non-AI paste guidance key/accessor crosswalk",
        "**Exact two GymMane-only import-guidance keys:**",
        2,
    ),
    (
        "photo_moment_notes",
        "### Batch 1 photo-moment note key/accessor crosswalk",
        "**Three baseline GymMane-only photo-moment note keys, now shared with Jesselicious:**",
        3,
    ),
    (
        "bodyweight_averages",
        "### Batch 1 bodyweight month/year average-title crosswalk",
        "**Exact two GymMane-only bodyweight average-title keys:**",
        2,
    ),
    (
        "progression_guidance",
        "### Batch 1 progression next-step guidance key/accessor crosswalk",
        "**Exact three GymMane-only progression guidance keys:**",
        3,
    ),
    (
        "recovery_notifications",
        "### Batch 1 recovery notification copy/accessor crosswalk",
        "**Exact seven GymMane-only recovery notification keys:**",
        7,
    ),
    (
        "recovery_entry_time",
        "### Batch 1 recovery session-time copy/accessor crosswalk",
        "**Exact three GymMane-only recovery session-time keys:**",
        3,
    ),
    (
        "sticker_creation_motion",
        "### Batch 1 sticker creation and motion key/accessor crosswalk",
        "**Exact three GymMane-only sticker creation/motion keys:**",
        3,
    ),
    (
        "exercise_plate_settings",
        "### Batch 1 exercise-settings/plate-calculator raw-getter crosswalk",
        "**Exact four GymMane-only exercise-settings/plate-calculator keys:**",
        4,
    ),
    (
        "progression_controls",
        "### Batch 1 progression scheme and wave-control key/accessor crosswalk",
        "**Exact 14 GymMane-only progression scheme/wave-control keys:**",
        14,
    ),
    (
        "yearly_recap",
        "### Batch 1 annual recap key/accessor crosswalk",
        "**Exact eight GymMane-only annual recap keys:**",
        8,
    ),
    (
        "rep_hold_controls",
        "### Batch 1 per-exercise rep-hold control/accessor crosswalk",
        "**Exact five GymMane-only rep-hold control keys:**",
        5,
    ),
    (
        "save_workflow_getters",
        "### Batch 1 save-workflow generated-getter crosswalk",
        "**Exact two GymMane-only save-workflow keys:**",
        2,
    ),
    (
        "ffmi_sex",
        "### Batch 1 FFMI sex-specific calculator control key crosswalk",
        "**Exact GymMane-only FFMI calculator control key:**",
        1,
    ),
    (
        "stretch_session_getters",
        "### Batch 1 unreferenced stretch-session generated-getter crosswalk",
        "**Exact four GymMane-only stretch-session generated-getter keys:**",
        4,
    ),
    (
        "supplement_history_order",
        "### Batch 1 supplement history and ordering UI crosswalk",
        "**Eight baseline GymMane-only supplement history/order keys, now shared with Jesselicious:**",
        8,
    ),
    (
        "calisthenics_template_blurbs",
        "### Batch 1 calisthenics template blurb crosswalk",
        "**Exact three GymMane-only calisthenics template blurb keys:**",
        3,
    ),
    (
        "warmup_ramp_controls",
        "### Batch 1 configurable warm-up ramp localization crosswalk",
        "**Exact seven GymMane-only configurable warm-up ramp keys:**",
        7,
    ),
    (
        "wear_hold_to_finish_hint",
        "### Batch 1 wearable hold-to-finish confirmation hint crosswalk",
        "**Exact GymMane-only wearable hold-to-finish confirmation hint key:**",
        1,
    ),
    (
        "voice_language_controls",
        "### Batch 1 voice language setting copy crosswalk",
        "**Exact three GymMane-only voice-language setting keys:**",
        3,
    ),
    (
        "in_routines_filter_label",
        "### Batch 1 in-routines exercise filter label crosswalk",
        "**Exact GymMane-only in-routines exercise-filter label key:**",
        1,
    ),
    (
        "muscle_see_exercises",
        "### Batch 1 detailed-muscle exercise drill-down crosswalk",
        "**Exact GymMane-only detailed-muscle exercise drill-down key:**",
        1,
    ),
)


@dataclass(frozen=True)
class Row:
    row_id: str
    source_status: str
    source_path: str
    local_exact_path: str
    disposition: str
    audit_status: str
    sync_status: str
    audit_evidence_ref: str = ""
    audit_note: str = ""

    def as_csv(self) -> dict[str, str]:
        return {
            "id": self.row_id,
            "source_status": self.source_status,
            "source_path": self.source_path,
            "local_exact_path": self.local_exact_path,
            "disposition": self.disposition,
            "audit_status": self.audit_status,
            "sync_status": self.sync_status,
            "audit_evidence_ref": self.audit_evidence_ref,
            "audit_note": self.audit_note,
        }


class LedgerError(Exception):
    """An invalid source ledger or an inconsistent rendered handoff."""


def _git(repo: Path, *args: str) -> bytes:
    result = subprocess.run(
        ["git", "-C", str(repo), *args],
        check=False,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )
    if result.returncode:
        detail = result.stderr.decode("utf-8", errors="replace").strip()
        raise LedgerError(f"git {' '.join(args)} failed in {repo}: {detail}")
    return result.stdout


def _git_path_set(repo: Path, revision: str) -> set[str]:
    raw = _git(repo, "ls-tree", "-r", "--name-only", "-z", revision)
    return {entry.decode("utf-8", errors="surrogateescape") for entry in raw.split(b"\0") if entry}


def _worktree_changed_path_set(repo: Path) -> set[str]:
    tracked = _git(repo, "diff", "--name-only", "-z", "HEAD")
    untracked = _git(repo, "ls-files", "--others", "--exclude-standard", "-z")
    return {
        entry.decode("utf-8", errors="surrogateescape")
        for raw in (tracked, untracked)
        for entry in raw.split(b"\0")
        if entry
    }


def source_diff(repo: Path) -> dict[str, str]:
    raw = _git(
        repo,
        "diff",
        "--name-status",
        "--no-renames",
        "-z",
        f"{SOURCE_BASE}..{SOURCE_HEAD}",
        "--",
    )
    fields = [part.decode("utf-8", errors="surrogateescape") for part in raw.split(b"\0") if part]
    if len(fields) % 2:
        raise LedgerError("Unexpected git diff --name-status -z output")
    result: dict[str, str] = {}
    for index in range(0, len(fields), 2):
        status, path = fields[index], fields[index + 1]
        if status not in ALLOWED_SOURCE_STATUSES:
            raise LedgerError(f"Unexpected source diff status {status!r} for {path!r}")
        if path in result:
            raise LedgerError(f"Duplicate path in pinned source diff: {path}")
        result[path] = status
    return result


def _revision_file(repo: Path, revision: str, path: str) -> bytes:
    return _git(repo, "show", f"{revision}:{path}")


def _arb_message_keys(content: bytes, path: str) -> set[str]:
    try:
        messages = json.loads(content.decode("utf-8"))
    except (UnicodeError, json.JSONDecodeError) as error:
        raise LedgerError(f"Could not parse pinned ARB file {path}: {error}") from error
    if not isinstance(messages, dict):
        raise LedgerError(f"Pinned ARB file is not a JSON object: {path}")
    return {
        key
        for key in messages
        if isinstance(key, str) and key != "@@locale" and not key.startswith("@")
    }


def compare_english_arb_keys(source_keys: set[str], local_keys: set[str]) -> dict[str, set[str]]:
    comparison = {
        "shared": source_keys & local_keys,
        "source_only": source_keys - local_keys,
        "local_only": local_keys - source_keys,
    }
    observed = {
        "source": len(source_keys),
        "local": len(local_keys),
        **{name: len(keys) for name, keys in comparison.items()},
    }
    if observed != ARB_EXPECTED_COUNTS:
        raise LedgerError(
            "Pinned English ARB membership/counts changed: "
            f"expected {ARB_EXPECTED_COUNTS}, found {observed}"
        )
    return comparison


def _dart_string_accessors(content: bytes, path: str) -> set[str]:
    text = content.decode("utf-8")
    return set(
        re.findall(
            r"^\s*String\s+(?:get\s+)?([A-Za-z_]\w*)\s*(?:\(|;|=>)",
            text,
            re.MULTILINE,
        )
    )


def _crosswalk_keys(handoff: str, heading: str, label: str) -> set[str]:
    heading_index = handoff.find(heading)
    if heading_index < 0:
        raise LedgerError(f"Handoff is missing the expected ARB crosswalk heading: {heading}")
    next_heading = re.search(r"(?m)^### ", handoff[heading_index + len(heading) :])
    section_end = (
        heading_index + len(heading) + next_heading.start()
        if next_heading
        else len(handoff)
    )
    section = handoff[heading_index:section_end]
    lines = section.splitlines()
    label_index = next((i for i, line in enumerate(lines) if label in line), None)
    if label_index is None:
        raise LedgerError(f"Handoff section is missing its exact key list: {heading}")
    key_list_lines = [lines[label_index].split(label, 1)[1]]
    for line in lines[label_index + 1 :]:
        if not line.strip() or line.lstrip().startswith("-"):
            break
        key_list_lines.append(line)
    key_list = "\n".join(key_list_lines)
    return set(re.findall(r"`([A-Za-z_]\w*)`", key_list))


def validate_arb_crosswalks(
    handoff: str,
    comparison: dict[str, set[str]],
    source_accessors: set[str],
    local_accessors: set[str],
) -> dict[str, int]:
    group_counts: dict[str, int] = {}
    accounted_keys: set[str] = set()
    for group_name, heading, label, expected_count in ARB_CROSSWALKS:
        keys = _crosswalk_keys(handoff, heading, label)
        if len(keys) != expected_count:
            raise LedgerError(
                f"The {group_name} handoff crosswalk lists {len(keys)} unique keys; "
                f"expected {expected_count}"
            )
        not_in_source = keys - (comparison["source_only"] | comparison["shared"])
        if not_in_source:
            raise LedgerError(
                f"The {group_name} crosswalk has keys not present in the pinned GymMane ARB: "
                f"{sorted(not_in_source)}"
            )
        missing_source_accessors = keys - source_accessors
        if missing_source_accessors:
            raise LedgerError(
                f"The {group_name} crosswalk keys lack pinned GymMane generated accessors: "
                f"{sorted(missing_source_accessors)}"
            )
        local_accessors_missing = (keys & comparison["shared"]) - local_accessors
        if local_accessors_missing:
            raise LedgerError(
                f"The {group_name} shared crosswalk keys lack Jesselicious generated accessors: "
                f"{sorted(local_accessors_missing)}"
            )
        local_accessors_present = keys & comparison["source_only"] & local_accessors
        if local_accessors_present:
            raise LedgerError(
                f"The {group_name} source-only crosswalk keys unexpectedly have Jesselicious accessors: "
                f"{sorted(local_accessors_present)}"
            )
        overlap = accounted_keys & keys
        if overlap:
            raise LedgerError(f"ARB crosswalk groups overlap: {sorted(overlap)}")
        accounted_keys.update(keys)
        group_counts[group_name] = len(keys)

    group_counts["accounted_source_only"] = len(accounted_keys & comparison["source_only"])
    group_counts["crosswalk_shared_keys"] = len(accounted_keys & comparison["shared"])
    group_counts["unmapped_source_only"] = len(comparison["source_only"] - accounted_keys)
    return group_counts


def validate_implemented_shared_keys(
    comparison: dict[str, set[str]],
    source_accessors: set[str],
    local_accessors: set[str],
) -> int:
    missing_shared = IMPLEMENTED_SHARED_KEYS - comparison["shared"]
    if missing_shared:
        raise LedgerError(f"Implemented residual keys are not shared: {sorted(missing_shared)}")
    missing_source_accessors = IMPLEMENTED_SHARED_KEYS - source_accessors
    if missing_source_accessors:
        raise LedgerError(
            f"Implemented residual keys lack pinned GymMane generated accessors: "
            f"{sorted(missing_source_accessors)}"
        )
    missing_local_accessors = IMPLEMENTED_SHARED_KEYS - local_accessors
    if missing_local_accessors:
        raise LedgerError(
            f"Implemented residual keys lack Jesselicious generated accessors: "
            f"{sorted(missing_local_accessors)}"
        )
    return len(IMPLEMENTED_SHARED_KEYS)


def validate_english_arb(repo: Path, handoff: str) -> tuple[dict[str, set[str]], dict[str, int]]:
    source_keys = _arb_message_keys(_revision_file(repo, SOURCE_HEAD, ARB_PATH), ARB_PATH)
    local_arb = ROOT / ARB_PATH
    if not local_arb.is_file():
        raise LedgerError(f"Jesselicious English ARB file not found: {local_arb}")
    local_keys = _arb_message_keys(local_arb.read_bytes(), str(local_arb))
    comparison = compare_english_arb_keys(source_keys, local_keys)
    source_accessors = _dart_string_accessors(
        _revision_file(repo, SOURCE_HEAD, ARB_ACCESSORS_PATH), ARB_ACCESSORS_PATH
    )
    local_accessor_file = ROOT / ARB_ACCESSORS_PATH
    if not local_accessor_file.is_file():
        raise LedgerError(f"Jesselicious generated English API not found: {local_accessor_file}")
    local_accessors = _dart_string_accessors(
        local_accessor_file.read_bytes(), str(local_accessor_file)
    )
    group_counts = validate_arb_crosswalks(
        handoff, comparison, source_accessors, local_accessors
    )
    group_counts["implemented_shared_keys"] = validate_implemented_shared_keys(
        comparison, source_accessors, local_accessors
    )
    return comparison, group_counts


def read_csv(path: Path | None = None, *, allow_legacy: bool = False) -> list[Row]:
    path = CSV_PATH if path is None else path
    if not path.is_file():
        raise LedgerError(f"CSV ledger not found: {path}")
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        header_fields = tuple(reader.fieldnames or ())
        legacy_schema = header_fields in {
            tuple(LEGACY_CSV_FIELDS),
            tuple(EVIDENCE_CSV_FIELDS),
        }
        if header_fields != tuple(CSV_FIELDS) and not (allow_legacy and legacy_schema):
            raise LedgerError(
                f"CSV header must be exactly {','.join(CSV_FIELDS)}; got {reader.fieldnames}"
            )
        required_fields = reader.fieldnames
        rows: list[Row] = []
        for line_number, data in enumerate(reader, start=2):
            if None in data or any(data.get(field) is None for field in required_fields):
                raise LedgerError(f"Malformed CSV row at line {line_number}")
            rows.append(
                Row(
                    row_id=data["id"].strip(),
                    source_status=data["source_status"].strip(),
                    source_path=data["source_path"].strip(),
                    local_exact_path=data["local_exact_path"].strip(),
                    disposition=data["disposition"].strip(),
                    audit_status=data["audit_status"].strip(),
                    sync_status=data["sync_status"].strip(),
                    audit_evidence_ref=data.get("audit_evidence_ref", "").strip(),
                    audit_note=data.get("audit_note", "").strip(),
                )
            )
    validate_rows(rows)
    return rows


def _is_batch1_scope(row: Row) -> bool:
    return (
        row.source_path.startswith("lib/catalog/")
        or row.source_path.startswith("lib/l10n/")
        or row.source_path in BATCH1_TEST_PATHS
    )


def validate_rows(rows: list[Row]) -> None:
    if len(rows) != sum(EXPECTED_COUNTS.values()):
        raise LedgerError(f"Expected 988 rows; found {len(rows)}")

    seen_paths: set[str] = set()
    counts: Counter[str] = Counter()
    for index, row in enumerate(rows, start=1):
        expected_id = f"UP-{index:04d}"
        if row.row_id != expected_id or not ROW_ID.fullmatch(row.row_id):
            raise LedgerError(f"Row {index} must have ID {expected_id}; found {row.row_id!r}")
        if row.source_status not in ALLOWED_SOURCE_STATUSES:
            raise LedgerError(f"{row.row_id}: invalid source status {row.source_status!r}")
        counts[row.source_status] += 1
        if not row.source_path or row.source_path.startswith("/") or "\\" in row.source_path:
            raise LedgerError(f"{row.row_id}: path must be a non-empty repository-relative POSIX path")
        if "|" in row.source_path or "`" in row.source_path:
            raise LedgerError(f"{row.row_id}: path contains unsupported Markdown table characters")
        if row.source_path in seen_paths:
            raise LedgerError(f"{row.row_id}: duplicate source path {row.source_path}")
        seen_paths.add(row.source_path)
        if row.local_exact_path not in ALLOWED_LOCAL_STATUSES:
            raise LedgerError(f"{row.row_id}: invalid local exact-path status {row.local_exact_path!r}")
        if row.disposition not in ALLOWED_DISPOSITIONS:
            raise LedgerError(f"{row.row_id}: invalid provisional disposition {row.disposition!r}")
        if row.audit_status not in ALLOWED_AUDIT_STATUSES:
            raise LedgerError(f"{row.row_id}: invalid audit status {row.audit_status!r}")
        if row.sync_status not in ALLOWED_SYNC_STATUSES:
            raise LedgerError(f"{row.row_id}: invalid sync status {row.sync_status!r}")
        if row.audit_evidence_ref.strip().upper() in {
            "NONE",
            "TODO",
            "TBD",
            "UNKNOWN",
            "NOT REVIEWED",
            "NOT_REVIEWED",
        }:
            raise LedgerError(f"{row.row_id}: audit evidence reference must identify concrete evidence")
        legacy_batch1 = row.audit_status == "VERIFIED" and _is_batch1_scope(row)
        if row.audit_status != "OPEN" and not row.audit_evidence_ref.strip() and not legacy_batch1:
            raise LedgerError(
                f"{row.row_id}: {row.audit_status} path audit requires an audit evidence reference"
            )
        if row.audit_status != "OPEN" and not row.audit_note.strip() and not legacy_batch1:
            raise LedgerError(f"{row.row_id}: {row.audit_status} path audit requires an audit note")

    if dict(counts) != EXPECTED_COUNTS:
        raise LedgerError(f"Expected source status counts {EXPECTED_COUNTS}; found {dict(counts)}")


def read_scenarios(path: Path = SCENARIO_CSV_PATH) -> list[dict[str, str]]:
    if not path.is_file():
        raise LedgerError(f"Scenario ledger not found: {path}")
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        if reader.fieldnames != list(SCENARIO_FIELDS):
            raise LedgerError(
                f"Scenario CSV header must be exactly {','.join(SCENARIO_FIELDS)}; "
                f"got {reader.fieldnames}"
            )
        rows: list[dict[str, str]] = []
        for line_number, data in enumerate(reader, start=2):
            if None in data or any(data.get(field) is None for field in SCENARIO_FIELDS):
                raise LedgerError(f"Malformed scenario CSV row at line {line_number}")
            rows.append({field: (data[field] or "").strip() for field in SCENARIO_FIELDS})
    return rows


def _scenario_updates(assignments: list[str]) -> dict[str, str]:
    updates: dict[str, str] = {}
    immutable_fields = {"scenario_id", "batch", "record_type", "source_revision", "local_revision"}
    for assignment in assignments:
        field, separator, value = assignment.partition("=")
        field = field.strip()
        if not separator or not field:
            raise LedgerError(f"Scenario update must use FIELD=VALUE syntax: {assignment!r}")
        if field not in SCENARIO_FIELDS:
            raise LedgerError(f"unknown scenario field {field!r}")
        if field in immutable_fields:
            raise LedgerError(f"scenario field {field!r} cannot be updated")
        if field in updates:
            raise LedgerError(f"scenario field {field!r} was provided more than once")
        updates[field] = value.strip()
    if not updates:
        raise LedgerError("At least one scenario field update is required")
    return updates


def write_scenarios(scenarios: list[dict[str, str]], path: Path = SCENARIO_CSV_PATH) -> None:
    original = path.read_bytes()
    line_ending = "\r\n" if b"\r\n" in original else "\n"
    temporary_path: Path | None = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="w",
            encoding="utf-8",
            newline="",
            dir=path.parent,
            delete=False,
        ) as handle:
            temporary_path = Path(handle.name)
            handle.write(",".join(SCENARIO_FIELDS) + line_ending)
            writer = csv.DictWriter(
                handle,
                fieldnames=SCENARIO_FIELDS,
                quoting=csv.QUOTE_ALL,
                lineterminator=line_ending,
            )
            writer.writerows(scenarios)
        temporary_path.replace(path)
    finally:
        if temporary_path is not None and temporary_path.exists():
            temporary_path.unlink()


def update_scenario_row(
    scenario_id: str,
    updates: dict[str, str],
    path: Path = SCENARIO_CSV_PATH,
    path_rows: list[Row] | None = None,
) -> dict[str, str]:
    checked_updates = _scenario_updates([f"{field}={value}" for field, value in updates.items()])
    scenarios = read_scenarios(path)
    target = next((row for row in scenarios if row["scenario_id"] == scenario_id), None)
    if target is None:
        raise LedgerError(f"Scenario {scenario_id!r} was not found in {path}")

    target.update(checked_updates)
    validate_scenarios(scenarios, read_csv() if path_rows is None else path_rows)
    write_scenarios(scenarios, path)
    return target.copy()


def _path_updates(assignments: list[str]) -> dict[str, str]:
    updates: dict[str, str] = {}
    mutable_fields = {"disposition", "audit_status", "sync_status"}
    for assignment in assignments:
        field, separator, value = assignment.partition("=")
        field = field.strip()
        if not separator or not field:
            raise LedgerError(f"Path update must use FIELD=VALUE syntax: {assignment!r}")
        if field not in mutable_fields:
            raise LedgerError(f"path field {field!r} cannot be updated")
        if field in updates:
            raise LedgerError(f"path field {field!r} was provided more than once")
        updates[field] = value.strip()
    return updates


def update_path_row(
    path_id: str,
    updates: dict[str, str],
    evidence_ref: str | None = None,
    note: str | None = None,
    *,
    path: Path | None = None,
) -> Row:
    path = CSV_PATH if path is None else path
    checked_updates = _path_updates([f"{field}={value}" for field, value in updates.items()])
    if not checked_updates and evidence_ref is None and note is None:
        raise LedgerError("At least one path field update, --evidence-ref, or --note is required")
    rows = read_csv(path)
    target_index = next((index for index, row in enumerate(rows) if row.row_id == path_id), None)
    if target_index is None:
        raise LedgerError(f"Path row {path_id!r} was not found in {path}")

    target = rows[target_index]
    new_evidence_ref = target.audit_evidence_ref
    new_note = target.audit_note
    if evidence_ref is not None:
        new_evidence_ref = evidence_ref.strip()
        if not new_evidence_ref or new_evidence_ref.upper() in {
            "NONE",
            "TODO",
            "TBD",
            "UNKNOWN",
            "NOT REVIEWED",
            "NOT_REVIEWED",
        }:
            raise LedgerError("--evidence-ref must identify concrete evidence")
    if note is not None:
        new_note = note.strip()
        if not new_note or new_note.upper() in {
            "NONE",
            "TODO",
            "TBD",
            "UNKNOWN",
            "NOT REVIEWED",
            "NOT_REVIEWED",
            "N/A",
        }:
            raise LedgerError("--note must record a concrete finding, rationale, and later action")
    if checked_updates.get("audit_status", target.audit_status) != "OPEN":
        if not new_evidence_ref:
            raise LedgerError(f"{path_id}: closing a path audit requires --evidence-ref")
        if not new_note:
            raise LedgerError(f"{path_id}: closing a path audit requires --note")

    rows[target_index] = Row(
        **{
            **target.__dict__,
            **checked_updates,
            "audit_evidence_ref": new_evidence_ref,
            "audit_note": new_note,
        }
    )
    validate_rows(rows)
    write_csv(rows, path)
    return rows[target_index]


def _scenario_reference_paths(value: str) -> list[str]:
    return list(dict.fromkeys(SCENARIO_REFERENCE.findall(value)))


def _scenario_list(value: str) -> list[str]:
    if value.strip().upper() in SCENARIO_REFERENCE_SENTINELS:
        return []
    return [item.strip() for item in value.split(";") if item.strip()]


def validate_scenarios(scenarios: list[dict[str, str]], path_rows: list[Row]) -> None:
    if not scenarios:
        raise LedgerError("Scenario ledger must contain Batch 3 test and behavior records")

    path_by_id = {row.row_id: row for row in path_rows}
    path_id_by_source_path = {row.source_path: row.row_id for row in path_rows}
    seen_ids: set[str] = set()
    seen_test_paths: set[str] = set()
    scenario_ids: set[str] = set()
    test_paths: set[str] = set()
    test_id_to_path: dict[str, str] = {}

    for line_number, row in enumerate(scenarios, start=2):
        scenario_id = row["scenario_id"]
        if not SCENARIO_ID.fullmatch(scenario_id):
            raise LedgerError(f"Scenario row {line_number}: invalid Batch 3 ID {scenario_id!r}")
        if scenario_id in seen_ids:
            raise LedgerError(f"{scenario_id}: duplicate scenario ID")
        seen_ids.add(scenario_id)
        scenario_ids.add(scenario_id)

        missing = [field for field in SCENARIO_FIELDS if not row[field]]
        if missing:
            raise LedgerError(f"{scenario_id}: missing required fields {', '.join(missing)}")
        if row["batch"] != "Batch 3":
            raise LedgerError(f"{scenario_id}: batch must be fixed to 'Batch 3'")
        if row["record_type"] not in SCENARIO_RECORD_TYPES:
            raise LedgerError(f"{scenario_id}: invalid record type {row['record_type']!r}")
        expected_prefix = "B3-T" if row["record_type"] == "TEST_OBLIGATION" else "B3-S"
        if not scenario_id.startswith(expected_prefix):
            raise LedgerError(f"{scenario_id}: ID prefix does not match {row['record_type']}")
        if not re.fullmatch(r"[A-Z0-9_]+", row["category"]):
            raise LedgerError(f"{scenario_id}: invalid category {row['category']!r}")
        if row["source_revision"] != SOURCE_HEAD:
            raise LedgerError(f"{scenario_id}: source revision must be pinned to {SOURCE_HEAD}")
        if row["local_revision"] != SCENARIO_LOCAL_HEAD:
            raise LedgerError(f"{scenario_id}: local revision must be pinned to {SCENARIO_LOCAL_HEAD}")
        if row["review_status"] not in SCENARIO_REVIEW_STATES:
            raise LedgerError(f"{scenario_id}: invalid review status {row['review_status']!r}")
        if row["parity_disposition"] not in SCENARIO_PARITY_DISPOSITIONS:
            raise LedgerError(f"{scenario_id}: invalid parity disposition {row['parity_disposition']!r}")
        if row["test_execution_result"] not in SCENARIO_EXECUTION_RESULTS:
            raise LedgerError(
                f"{scenario_id}: invalid test execution result {row['test_execution_result']!r}"
            )
        if row["scope_state"] not in SCENARIO_SCOPE_STATES:
            raise LedgerError(f"{scenario_id}: invalid scope state {row['scope_state']!r}")

        if row["review_status"] == "VERIFIED" and row["evidence_ref"].upper() in {
            "",
            "UNKNOWN",
            "NONE",
            "NOT_REVIEWED",
        }:
            raise LedgerError(f"{scenario_id}: VERIFIED review requires a concrete evidence reference")
        if row["test_execution_result"] in {"PASSED", "PASSED_WITH_SKIPS"} and row["evidence_ref"].upper() in {
            "",
            "UNKNOWN",
            "NONE",
            "NOT_REVIEWED",
        }:
            raise LedgerError(f"{scenario_id}: successful test result requires an execution evidence reference")
        if row["parity_disposition"] in {"UNKNOWN", "PARTIAL", "MISSING", "BLOCKED"}:
            if row["downstream_batch"].upper() == "NONE" or row["downstream_action"].upper() == "NONE":
                raise LedgerError(f"{scenario_id}: unresolved disposition requires a downstream destination and action")
        if row["parity_disposition"] == "PRESENT" and row["review_status"] != "VERIFIED":
            raise LedgerError(f"{scenario_id}: PRESENT parity requires a VERIFIED evidence review")
        if row["parity_disposition"] == "EXCLUDED" and not re.search(
            r"exclude|out.of.scope", row["downstream_action"], re.IGNORECASE
        ):
            raise LedgerError(f"{scenario_id}: EXCLUDED disposition requires an explicit exclusion action")
        if row["scope_state"] == "PARKED_DEPENDENCY" and row["cross_batch_dependency"].upper() == "NONE":
            raise LedgerError(f"{scenario_id}: parked work must name its cross-batch dependency")
        dependency_and_action = f"{row['cross_batch_dependency']} {row['downstream_action']}"
        if re.search(r"\bBatch [12]\b", row["cross_batch_dependency"]) and not re.search(
            r"park", dependency_and_action, re.IGNORECASE
        ):
            raise LedgerError(f"{scenario_id}: Batch 1/2 dependencies must remain explicitly parked")
        if re.search(r"\bBatch [12]\b", row["downstream_batch"]) and row["scope_state"] != "PARKED_DEPENDENCY":
            raise LedgerError(f"{scenario_id}: Batch 1/2 cannot be an active downstream destination")
        if row["scope_state"] == "BLOCKED" and row["review_status"] != "BLOCKED":
            raise LedgerError(f"{scenario_id}: blocked scope must have BLOCKED review status")

        for field in ("gymmane_source_ref", "gymmane_test_ref", "jesselicious_source_ref", "jesselicious_test_ref"):
            value = row[field]
            paths = _scenario_reference_paths(value)
            if not paths and value.upper() not in SCENARIO_REFERENCE_SENTINELS:
                raise LedgerError(f"{scenario_id}: {field} must contain a pinned path or explicit UNKNOWN/ABSENT")
            for path in paths:
                if path.startswith("/") or "\\" in path or "/../" in f"/{path}/":
                    raise LedgerError(f"{scenario_id}: {field} path must be repository-relative POSIX: {path!r}")

        for path_id in _scenario_list(row["related_up_ids"]):
            if path_id not in path_by_id:
                raise LedgerError(f"{scenario_id}: invalid path-ledger cross-reference {path_id!r}")
        related_scenarios = _scenario_list(row["related_scenario_ids"])
        if scenario_id in related_scenarios:
            raise LedgerError(f"{scenario_id}: scenario cannot link to itself")

        if row["record_type"] == "TEST_OBLIGATION":
            refs = _scenario_reference_paths(row["gymmane_test_ref"])
            if len(refs) != 1:
                raise LedgerError(f"{scenario_id}: each source-only test obligation must name exactly one test file")
            test_path = refs[0]
            if test_path in seen_test_paths:
                raise LedgerError(f"{scenario_id}: duplicate source-only test obligation {test_path}")
            seen_test_paths.add(test_path)
            test_paths.add(test_path)
            test_id_to_path[scenario_id] = test_path
            linked_id = path_id_by_source_path.get(test_path)
            if linked_id is None or linked_id not in _scenario_list(row["related_up_ids"]):
                raise LedgerError(f"{scenario_id}: source-only test must link its existing UP path row")
            linked_row = path_by_id[linked_id]
            if linked_row.source_status != "A" or linked_row.local_exact_path != "A":
                raise LedgerError(f"{scenario_id}: linked path row does not describe a source-only test")

    if test_paths != EXPECTED_SOURCE_ONLY_TESTS:
        missing = sorted(EXPECTED_SOURCE_ONLY_TESTS - test_paths)
        extra = sorted(test_paths - EXPECTED_SOURCE_ONLY_TESTS)
        raise LedgerError(
            "Source-only test obligations differ from the pinned Batch 3 inventory; "
            f"missing={missing}, extra={extra}"
        )
    if test_id_to_path != EXPECTED_TEST_ID_TO_PATH:
        raise LedgerError("Stable Batch 3 test-obligation IDs no longer match their pinned test paths")
    behavior_ids = {
        row["scenario_id"] for row in scenarios if row["record_type"] == "BEHAVIOR_SCENARIO"
    }
    missing_behaviors = EXPECTED_BEHAVIOR_SCENARIO_IDS - behavior_ids
    if missing_behaviors:
        raise LedgerError(f"Missing canonical Batch 3 behavior scenarios: {sorted(missing_behaviors)}")
    for row in scenarios:
        for related_id in _scenario_list(row["related_scenario_ids"]):
            if related_id not in scenario_ids:
                raise LedgerError(f"{row['scenario_id']}: invalid related scenario ID {related_id!r}")


def validate_scenario_references(scenarios: list[dict[str, str]], gymmane_repo: Path) -> None:
    source_paths = _git_path_set(gymmane_repo, SOURCE_HEAD)
    local_paths = _git_path_set(ROOT, SCENARIO_LOCAL_HEAD)
    changed_local_paths = _worktree_changed_path_set(ROOT)
    for row in scenarios:
        for field, available_paths in (
            ("gymmane_source_ref", source_paths),
            ("gymmane_test_ref", source_paths),
            ("jesselicious_source_ref", local_paths),
            ("jesselicious_test_ref", local_paths),
        ):
            for path in _scenario_reference_paths(row[field]):
                if path not in available_paths:
                    if (
                        field.startswith("jesselicious_")
                        and row["scope_state"] == "ACTIVE"
                        and path in changed_local_paths
                        and (ROOT / Path(*path.split("/"))).is_file()
                    ):
                        continue
                    raise LedgerError(
                        f"{row['scenario_id']}: stale or absent {field} at its pinned revision: {path}"
                    )
        if row["record_type"] == "TEST_OBLIGATION":
            test_path = _scenario_reference_paths(row["gymmane_test_ref"])[0]
            local_test = row["jesselicious_test_ref"].strip().upper()
            if local_test in {"ABSENT", "UNKNOWN"} and test_path in local_paths:
                raise LedgerError(
                    f"{row['scenario_id']}: source-only test unexpectedly exists at local {SCENARIO_LOCAL_HEAD}: {test_path}"
                )


def render_table(rows: list[Row], newline: str = "\n") -> str:
    lines = [
        BEGIN_MARKER,
        TABLE_HEADER,
        "| --- | --- | --- | --- | --- | --- | --- |",
    ]
    lines.extend(
        "| {id} | {source_status} | `{source_path}` | {local_exact_path} | {disposition} | {audit_status} | {sync_status} |".format(
            id=row.row_id,
            source_status=row.source_status,
            source_path=row.source_path,
            local_exact_path=row.local_exact_path,
            disposition=row.disposition,
            audit_status=row.audit_status,
            sync_status=row.sync_status,
        )
        for row in rows
    )
    lines.append(END_MARKER)
    return newline.join(lines)


def parse_table_rows(text: str) -> list[Row]:
    lines = text.splitlines()
    header_index = next((i for i, line in enumerate(lines) if line.strip() == TABLE_HEADER), None)
    if header_index is None:
        raise LedgerError("Could not find the expected ledger table header in the handoff")
    rows: list[Row] = []
    for line_number, line in enumerate(lines[header_index + 1 :], start=header_index + 2):
        stripped = line.strip()
        if not stripped:
            if rows:
                break
            continue
        if stripped.startswith("<!--") or stripped.startswith("| ---"):
            continue
        cells = [cell.strip() for cell in stripped.strip("|").split("|")]
        if not cells or not cells[0].startswith("UP-"):
            if rows:
                break
            continue
        if len(cells) != 7:
            raise LedgerError(f"Expected 7 table columns at handoff line {line_number}; found {len(cells)}")
        source_path = cells[2]
        if source_path.startswith("`") and source_path.endswith("`"):
            source_path = source_path[1:-1]
        rows.append(
            Row(
                row_id=cells[0],
                source_status=cells[1],
                source_path=source_path,
                local_exact_path=cells[3],
                disposition=cells[4],
                audit_status=cells[5],
                sync_status=cells[6],
            )
        )
    if not rows:
        raise LedgerError("No ledger rows found below the handoff table header")
    return rows


def _table_row_values(rows: list[Row]) -> list[tuple[str, ...]]:
    return [
        (
            row.row_id,
            row.source_status,
            row.source_path,
            row.local_exact_path,
            row.disposition,
            row.audit_status,
            row.sync_status,
        )
        for row in rows
    ]


def _newline_of(content: str) -> str:
    return "\r\n" if "\r\n" in content else "\n"


def _replace_generated_table(content: str, table: str) -> str:
    newline = _newline_of(content)
    lines = content.splitlines(keepends=True)
    begins = [i for i, line in enumerate(lines) if line.strip() == BEGIN_MARKER]
    ends = [i for i, line in enumerate(lines) if line.strip() == END_MARKER]
    if begins or ends:
        if len(begins) != 1 or len(ends) != 1 or begins[0] >= ends[0]:
            raise LedgerError("Generated table markers are missing, duplicated, or out of order")
        start, end = begins[0], ends[0]
        prefix = "".join(lines[:start])
        suffix = "".join(lines[end + 1 :])
        if prefix and not prefix.endswith(("\n", "\r")):
            prefix += newline
        if suffix and not suffix.startswith(("\n", "\r")):
            suffix = newline + suffix
        return prefix + table + newline + suffix

    header_indexes = [i for i, line in enumerate(lines) if line.strip() == TABLE_HEADER]
    if len(header_indexes) != 1:
        raise LedgerError("Expected exactly one unmarked ledger table to replace")
    return "".join(lines[: header_indexes[0]]) + table + newline


def render_batch3_status(scenarios: list[dict[str, str]]) -> list[str]:
    record_counts = Counter(row["record_type"] for row in scenarios)
    review_counts = Counter(row["review_status"] for row in scenarios)
    parity_counts = Counter(row["parity_disposition"] for row in scenarios)
    test_rows = [row for row in scenarios if row["record_type"] == "TEST_OBLIGATION"]
    behavior_rows = [row for row in scenarios if row["record_type"] == "BEHAVIOR_SCENARIO"]
    test_execution = Counter(row["test_execution_result"] for row in test_rows)
    behavior_execution = Counter(row["test_execution_result"] for row in behavior_rows)
    parked_dependencies = sum(
        row["scope_state"] == "PARKED_DEPENDENCY"
        and re.search(r"\bBatch [12]\b", row["cross_batch_dependency"])
        is not None
        for row in scenarios
    )
    active_dependencies = sum(
        row["scope_state"] == "ACTIVE"
        and re.search(r"\bBatch [12]\b", row["cross_batch_dependency"])
        is not None
        for row in scenarios
    )
    review_summary = "; ".join(
        f"{status} {review_counts[status]}" for status in sorted(SCENARIO_REVIEW_STATES)
    )
    parity_summary = "; ".join(
        f"{status} {parity_counts[status]}" for status in sorted(SCENARIO_PARITY_DISPOSITIONS)
    )
    gate_blockers = batch3_gate_blockers(scenarios)
    gate_summary = (
        "OPEN (" + "; ".join(gate_blockers) + ")"
        if gate_blockers
        else "READY (active scenarios reviewed and evidenced; remaining work assigned; dependencies parked)"
    )
    return [
        f"- Batch 3 scenario ledger: {len(scenarios)} records "
        f"({record_counts['TEST_OBLIGATION']} source-only test obligations; "
        f"{record_counts['BEHAVIOR_SCENARIO']} behavior scenarios).",
        f"- Batch 3 review disposition (records, not parity): {review_summary}.",
        f"- Batch 3 parity disposition: {parity_summary}.",
        f"- Batch 3 source-only test execution: NOT_RUN {test_execution['NOT_RUN']}; "
        f"PASSED {test_execution['PASSED']}; PASSED_WITH_SKIPS {test_execution['PASSED_WITH_SKIPS']}; "
        f"FAILED {test_execution['FAILED']}; "
        f"BLOCKED {test_execution['BLOCKED_COMPILE_PRIOR']}; test references are not execution results.",
        f"- Batch 3 behavior execution records: NOT_RUN {behavior_execution['NOT_RUN']}; "
        f"PASSED {behavior_execution['PASSED']}; "
        f"PASSED_WITH_SKIPS {behavior_execution['PASSED_WITH_SKIPS']}; "
        f"FAILED {behavior_execution['FAILED']}; "
        f"BLOCKED_COMPILE_PRIOR {behavior_execution['BLOCKED_COMPILE_PRIOR']}.",
        f"- Cross-batch boundary: {parked_dependencies} Batch 1/2 dependency records are parked; "
        f"{active_dependencies} active Batch 3 reviews retain a parked Batch 1/2 dependency.",
        f"- Batch 3 evidence gate: {gate_summary}.",
        "- These counts validate the scenario inventory and recorded evidence state only; "
        "they do not imply semantic equivalence or successful runtime tests.",
    ]


def batch3_gate_blockers(scenarios: list[dict[str, str]]) -> list[str]:
    in_scope = [row for row in scenarios if row["scope_state"] in {"ACTIVE", "BLOCKED"}]
    pending_review = sum(
        row["scope_state"] == "ACTIVE"
        and row["review_status"] not in {"REVIEWED", "VERIFIED", "BLOCKED", "EXCLUDED"}
        for row in in_scope
    )
    missing_evidence = sum(
        row["evidence_ref"].upper() in {"UNKNOWN", "NONE", "NOT_REVIEWED"}
        for row in in_scope
    )
    unassigned_followups = sum(
        row["parity_disposition"] in {"UNKNOWN", "PARTIAL", "MISSING", "BLOCKED"}
        and (
            "batch 3 evidence review" in row["downstream_batch"].lower()
            or re.search(r"\b(?:tbd|unassigned|none)\b", row["downstream_batch"], re.IGNORECASE)
            is not None
        )
        for row in in_scope
    )
    blockers = []
    if pending_review:
        blockers.append(f"{pending_review} active records await review")
    if missing_evidence:
        blockers.append(f"{missing_evidence} active/blocked records lack evidence")
    if unassigned_followups:
        blockers.append(f"{unassigned_followups} unresolved records need a named later-batch destination")
    return blockers


def render_audit_status(
    rows: list[Row], scenarios: list[dict[str, str]] | None = None
) -> str:
    audit_counts = Counter(row.audit_status for row in rows)
    batch1 = batch1_progress(rows)
    next_open = next_open_path(rows)
    evidence_count = sum(bool(row.audit_evidence_ref) for row in rows)
    note_count = sum(bool(row.audit_note) for row in rows)
    legacy_closed_without_evidence = sum(
        row.audit_status != "OPEN" and not row.audit_evidence_ref for row in rows
    )
    legacy_closed_without_note = sum(row.audit_status != "OPEN" and not row.audit_note for row in rows)
    baseline_crosswalk_keys = sum(count for _, _, _, count in ARB_CROSSWALKS)
    crosswalk_summary = ", ".join(
        f"{count} {group_name.replace('_', ' ')}"
        for group_name, _, _, count in ARB_CROSSWALKS
    )
    source_only_count = ARB_EXPECTED_COUNTS["source_only"]
    crosswalk_shared_count = baseline_crosswalk_keys - source_only_count
    lines = [
        STATUS_BEGIN_MARKER,
        f"- {batch1}",
        f"- English ARB membership (pinned GymMane / current Jesselicious worktree): "
        f"GymMane {ARB_EXPECTED_COUNTS['source']:,}; Jesselicious {ARB_EXPECTED_COUNTS['local']:,}; "
        f"shared {ARB_EXPECTED_COUNTS['shared']:,}; GymMane-only {ARB_EXPECTED_COUNTS['source_only']:,}; "
        f"Jesselicious-only {ARB_EXPECTED_COUNTS['local_only']:,}.",
        f"- Named English source-only crosswalks (membership/accessors checked; runtime consumer semantics not checked automatically): "
        f"{baseline_crosswalk_keys} baseline keys ({crosswalk_summary}); "
        f"{source_only_count}/{source_only_count} current GymMane-only keys accounted; "
        f"{crosswalk_shared_count} baseline keys are now shared; 0 remain unmapped.",
        f"- Full path ledger: {audit_counts['VERIFIED']}/988 VERIFIED; "
        f"OPEN/BLOCKED/SUPERSEDED {audit_counts['OPEN']}/"
        f"{audit_counts['BLOCKED']}/{audit_counts['SUPERSEDED']}.",
        f"- Deterministic path queue: {audit_counts['OPEN']} OPEN; next "
        f"{next_open.row_id} ({next_open.source_path})." if next_open else
        "- Deterministic path queue: no OPEN path rows remain.",
        f"- Row-level evidence references: {evidence_count}/988; "
        f"{legacy_closed_without_evidence} previously closed rows lack an explicit reference.",
        f"- Row-level audit notes: {note_count}/988; "
        f"{legacy_closed_without_note} previously closed rows lack a row-level note.",
    ]
    if scenarios is not None:
        lines.extend(render_batch3_status(scenarios))
    lines.append(STATUS_END_MARKER)
    return "\n".join(lines)


def _replace_generated_status(content: str, status: str) -> str:
    newline = _newline_of(content)
    lines = content.splitlines(keepends=True)
    begins = [i for i, line in enumerate(lines) if line.strip() == STATUS_BEGIN_MARKER]
    ends = [i for i, line in enumerate(lines) if line.strip() == STATUS_END_MARKER]
    if len(begins) != 1 or len(ends) != 1 or begins[0] >= ends[0]:
        raise LedgerError("Generated audit status markers are missing, duplicated, or out of order")
    start, end = begins[0], ends[0]
    prefix = "".join(lines[:start])
    suffix = "".join(lines[end + 1 :])
    if prefix and not prefix.endswith(("\n", "\r")):
        prefix += newline
    if suffix and not suffix.startswith(("\n", "\r")):
        suffix = newline + suffix
    normalized_status = status.replace("\r\n", "\n").replace("\r", "\n").replace("\n", newline)
    return prefix + normalized_status + newline + suffix


def _replace_handoff_status_summary(content: str) -> str:
    newline = _newline_of(content)
    lines = content.splitlines(keepends=True)
    summary_indexes = [i for i, line in enumerate(lines) if line.startswith("Status:")]
    if len(summary_indexes) != 1:
        raise LedgerError("Expected exactly one hand-maintained Status summary to normalize")
    index = summary_indexes[0]
    has_newline = lines[index].endswith(("\n", "\r"))
    lines[index] = HANDOFF_STATUS_SUMMARY + (newline if has_newline else "")
    return "".join(lines)


def validate_no_manual_batch3_counts(content: str) -> None:
    lines = content.splitlines()
    begins = [i for i, line in enumerate(lines) if line.strip() == STATUS_BEGIN_MARKER]
    ends = [i for i, line in enumerate(lines) if line.strip() == STATUS_END_MARKER]
    if len(begins) != 1 or len(ends) != 1 or begins[0] >= ends[0]:
        raise LedgerError("Generated audit status markers are missing, duplicated, or out of order")
    for index, line in enumerate(lines):
        if begins[0] <= index <= ends[0]:
            continue
        if line.startswith("Status:") and re.search(r"\d", line):
            raise LedgerError("Hand-maintained Status summary must not duplicate generated counts")
        if re.search(r"\bBatch 3\b", line, re.IGNORECASE) and re.search(
            r"\b\d+\s*(?:/|of)\s*\d+\b|\b\d+\s+(?:scenarios?|tests?|records?|verified|unreviewed|parked|blocked|missing|partial)\b|\b(?:scenarios?|tests?|verified|unreviewed|parked|blocked|missing|partial)\s*[:=]\s*\d+",
            line,
            re.IGNORECASE,
        ):
            raise LedgerError("Batch 3 counts must appear only in the generated audit status block")


def import_existing_table() -> list[Row]:
    content = HANDOFF_PATH.read_bytes().decode("utf-8")
    rows = parse_table_rows(content)
    validate_rows(rows)
    return rows


def write_csv(rows: Iterable[Row], path: Path | None = None) -> None:
    path = CSV_PATH if path is None else path
    path.parent.mkdir(parents=True, exist_ok=True)
    line_ending = "\r\n" if path.exists() and b"\r\n" in path.read_bytes() else "\n"
    temporary_path: Path | None = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="w",
            encoding="utf-8",
            newline="",
            dir=path.parent,
            delete=False,
        ) as handle:
            temporary_path = Path(handle.name)
            writer = csv.DictWriter(handle, fieldnames=CSV_FIELDS, lineterminator=line_ending)
            writer.writeheader()
            writer.writerows(row.as_csv() for row in rows)
        temporary_path.replace(path)
    finally:
        if temporary_path is not None and temporary_path.exists():
            temporary_path.unlink()


def open_path_queue(
    rows: list[Row], offset: int = 0, limit: int | None = None
) -> list[Row]:
    if offset < 0:
        raise LedgerError("Path queue offset must be non-negative")
    if limit is not None and limit < 0:
        raise LedgerError("Path queue limit must be non-negative")
    open_rows = sorted(
        (row for row in rows if row.audit_status == "OPEN"),
        key=lambda row: row.row_id,
    )
    return open_rows[offset:] if limit is None else open_rows[offset : offset + limit]


def next_open_path(rows: list[Row]) -> Row | None:
    queued = open_path_queue(rows, limit=1)
    return queued[0] if queued else None


def audit_completion_gaps(rows: list[Row]) -> list[Row]:
    return [
        row
        for row in rows
        if row.audit_status != "VERIFIED"
        or not row.audit_evidence_ref.strip()
        or not row.audit_note.strip()
    ]


def _format_path_row(row: Row) -> str:
    return (
        f"{row.row_id} | {row.source_path} | source={row.source_status} "
        f"local={row.local_exact_path} | {row.audit_status} | {row.disposition} | {row.sync_status}"
    )


def read_handoff() -> str:
    return HANDOFF_PATH.read_bytes().decode("utf-8")


def write_handoff(content: str) -> None:
    HANDOFF_PATH.write_bytes(content.encode("utf-8"))


def validate_source(rows: list[Row], gymmane_repo: Path) -> None:
    if not gymmane_repo.is_dir():
        raise LedgerError(f"GymMane repository directory not found: {gymmane_repo}")
    resolved_base = _git(gymmane_repo, "rev-parse", "--verify", f"{SOURCE_BASE}^{{commit}}").decode().strip()
    resolved_head = _git(gymmane_repo, "rev-parse", "--verify", f"{SOURCE_HEAD}^{{commit}}").decode().strip()
    if resolved_base != SOURCE_BASE or resolved_head != SOURCE_HEAD:
        raise LedgerError("Pinned GymMane revisions resolved to unexpected commits")

    actual_diff = source_diff(gymmane_repo)
    ledger_diff = {row.source_path: row.source_status for row in rows}
    if ledger_diff != actual_diff:
        missing = sorted(set(actual_diff) - set(ledger_diff))
        extra = sorted(set(ledger_diff) - set(actual_diff))
        wrong = sorted(
            path for path in set(actual_diff) & set(ledger_diff) if actual_diff[path] != ledger_diff[path]
        )
        details = []
        if missing:
            details.append(f"missing paths ({len(missing)}): {missing[:5]}")
        if extra:
            details.append(f"extra paths ({len(extra)}): {extra[:5]}")
        if wrong:
            details.append(f"status mismatches ({len(wrong)}): {wrong[:5]}")
        raise LedgerError("CSV does not match pinned GymMane diff: " + "; ".join(details))
    actual_order = list(actual_diff.items())
    ledger_order = [(row.source_path, row.source_status) for row in rows]
    if ledger_order != actual_order:
        raise LedgerError("CSV row order does not match pinned GymMane diff order")

    local_paths = _git_path_set(ROOT, LOCAL_HEAD)
    for row in rows:
        expected = "P" if row.source_path in local_paths else "A"
        if row.local_exact_path != expected:
            raise LedgerError(
                f"{row.row_id}: local exact-path flag is {row.local_exact_path}, "
                f"but {LOCAL_HEAD} yields {expected} for {row.source_path}"
            )


def batch1_rows(rows: list[Row]) -> list[Row]:
    return [
        row
        for row in rows
        if row.source_path.startswith("lib/catalog/")
        or row.source_path.startswith("lib/l10n/")
        or row.source_path in BATCH1_TEST_PATHS
    ]


def batch1_progress(rows: list[Row]) -> str:
    scoped_rows = batch1_rows(rows)
    if len(scoped_rows) != 66:
        raise LedgerError(f"Expected 66 pinned Batch 1 source paths; found {len(scoped_rows)}")
    counts = Counter(row.audit_status for row in scoped_rows)
    verified = counts["VERIFIED"]
    percentage = verified / len(scoped_rows) * 100
    return (
        f"Batch 1 path-ledger completion: {verified}/{len(scoped_rows)} VERIFIED "
        f"({percentage:.1f}%); OPEN/BLOCKED/SUPERSEDED "
        f"{counts['OPEN']}/{counts['BLOCKED']}/{counts['SUPERSEDED']}. "
        "Scope is the exact changed lib/catalog and lib/l10n paths plus the seven "
        "listed catalog/localization test paths; it is an evidence-closure rate, "
        "not a complexity- or effort-weighted estimate."
    )


def english_arb_report(comparison: dict[str, set[str]], groups: dict[str, int]) -> str:
    crosswalk_summary = ", ".join(
        f"{groups[group_name]} {group_name.replace('_', ' ')}"
        for group_name, _, _, _ in ARB_CROSSWALKS
    )
    return (
        "Pinned GymMane English ARB vs live Jesselicious worktree membership verified: "
        f"GymMane {len(comparison['shared']) + len(comparison['source_only'])}, "
        f"Jesselicious {len(comparison['shared']) + len(comparison['local_only'])}, "
        f"shared {len(comparison['shared'])}, GymMane-only {len(comparison['source_only'])}, "
        f"Jesselicious-only {len(comparison['local_only'])}. "
        f"Named key-list membership/accessor checks passed: {crosswalk_summary} "
        f"({groups['accounted_source_only']}/{len(comparison['source_only'])} current source-only keys; "
        f"{groups['crosswalk_shared_keys']} baseline crosswalk keys now shared); "
        f"{groups['unmapped_source_only']} source-only keys remain unmapped. "
        f"{groups['implemented_shared_keys']} implementation-tracked residual keys are shared. "
        "This checks exact ARB membership and generated API presence, not runtime callsite semantics."
    )


def summary(rows: list[Row]) -> str:
    source_counts = Counter(row.source_status for row in rows)
    audit_counts = Counter(row.audit_status for row in rows)
    sync_counts = Counter(row.sync_status for row in rows)
    return (
        f"Rows: {len(rows)}; source A/M/D: {source_counts['A']}/{source_counts['M']}/{source_counts['D']}; "
        f"audit OPEN/VERIFIED/BLOCKED/SUPERSEDED: "
        f"{audit_counts['OPEN']}/{audit_counts['VERIFIED']}/{audit_counts['BLOCKED']}/{audit_counts['SUPERSEDED']}; "
        f"sync NOT STARTED/IN PROGRESS/DONE/EXCLUDED: "
        f"{sync_counts['NOT STARTED']}/{sync_counts['IN PROGRESS']}/{sync_counts['DONE']}/{sync_counts['EXCLUDED']}\n"
        f"{batch1_progress(rows)}"
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)

    import_parser = subparsers.add_parser("import-markdown", help="bootstrap CSV from the current handoff table")
    import_parser.add_argument("--force", action="store_true", help="overwrite an existing CSV")

    scenario_update_parser = subparsers.add_parser(
        "scenario-update",
        help="update one scenario row in the canonical CSV; run render afterward to publish the handoff",
    )
    scenario_update_parser.add_argument("scenario_id", help="stable scenario ID, such as B3-S004")
    scenario_update_parser.add_argument(
        "--set",
        dest="scenario_assignments",
        action="append",
        required=True,
        metavar="FIELD=VALUE",
        help="field assignment; repeat to update multiple fields",
    )

    subparsers.add_parser("next", help="show the lowest-ID open path row")

    queue_parser = subparsers.add_parser(
        "queue", help="list open path rows in deterministic UP-ID order"
    )
    queue_parser.add_argument("--offset", type=int, default=0)
    queue_parser.add_argument("--limit", type=int)

    path_update_parser = subparsers.add_parser(
        "path-update",
        help="update one path row; closing it requires a concrete evidence reference",
    )
    path_update_parser.add_argument("path_id", help="stable path ID, such as UP-0001")
    path_update_parser.add_argument(
        "--set",
        dest="path_assignments",
        action="append",
        default=[],
        metavar="FIELD=VALUE",
        help="status/disposition assignment; repeat for multiple fields",
    )
    path_update_parser.add_argument(
        "--evidence-ref",
        help="concrete source/local evidence or handoff note reference for this path",
    )
    path_update_parser.add_argument(
        "--note",
        help="concise finding, rationale, and later action for this path",
    )

    subparsers.add_parser(
        "migrate",
        help="add row-level evidence-reference and audit-note columns to a legacy path ledger",
    )

    render_parser = subparsers.add_parser(
        "render", help="render the CSV-backed status and table into gymmane_sync_handoff.md"
    )
    render_parser.add_argument(
        "--gymmane-repo",
        type=Path,
        default=SOURCE_REPO_DEFAULT,
        help=f"GymMane checkout (default: {SOURCE_REPO_DEFAULT})",
    )

    check_parser = subparsers.add_parser(
        "check", help="validate both ledgers and exact generated Markdown synchronization"
    )
    check_parser.add_argument(
        "--gymmane-repo",
        type=Path,
        default=SOURCE_REPO_DEFAULT,
        help=f"GymMane checkout (default: {SOURCE_REPO_DEFAULT})",
    )
    check_parser.add_argument(
        "--skip-source-check",
        action="store_true",
        help="skip pinned GymMane/local Git path checks for both ledgers",
    )
    check_parser.add_argument(
        "--require-complete",
        action="store_true",
        help="fail unless all path rows are VERIFIED with an evidence reference and audit note",
    )
    arb_parser = subparsers.add_parser(
        "arb-audit", help="compare pinned English ARB membership and validate named crosswalks"
    )
    arb_parser.add_argument(
        "--gymmane-repo",
        type=Path,
        default=SOURCE_REPO_DEFAULT,
        help=f"GymMane checkout (default: {SOURCE_REPO_DEFAULT})",
    )
    arb_parser.add_argument(
        "--show-keys",
        action="store_true",
        help="print the exact remaining GymMane-only keys after validated named crosswalks",
    )

    args = parser.parse_args(argv)
    try:
        if args.command == "migrate":
            rows = read_csv(CSV_PATH, allow_legacy=True)
            write_csv(rows, CSV_PATH)
            print(f"Migrated {len(rows)} path rows to the evidence-and-note schema in {CSV_PATH}")
            return 0

        if args.command == "scenario-update":
            updates = _scenario_updates(args.scenario_assignments)
            updated = update_scenario_row(args.scenario_id, updates, SCENARIO_CSV_PATH)
            print(f"Updated {updated['scenario_id']} fields: {', '.join(updates)} in {SCENARIO_CSV_PATH}")
            print("Run 'render' to publish the updated scenario status to the handoff.")
            return 0

        if args.command == "path-update":
            updates = _path_updates(args.path_assignments)
            updated = update_path_row(
                args.path_id,
                updates,
                args.evidence_ref,
                args.note,
                path=CSV_PATH,
            )
            changed_fields = [*updates]
            if args.evidence_ref is not None:
                changed_fields.append("audit_evidence_ref")
            if args.note is not None:
                changed_fields.append("audit_note")
            print(f"Updated {updated.row_id} fields: {', '.join(changed_fields)} in {CSV_PATH}")
            print("Run 'render' to publish the updated path status to the handoff.")
            return 0

        if args.command in {"next", "queue"}:
            rows = read_csv(CSV_PATH)
            open_rows = [row for row in rows if row.audit_status == "OPEN"]
            if args.command == "next":
                next_row = next_open_path(rows)
                print(
                    f"Next open path: {_format_path_row(next_row)}"
                    if next_row
                    else "No open path rows remain."
                )
                return 0
            queued = open_path_queue(rows, args.offset, args.limit)
            print(
                f"Open path rows: {len(open_rows)}; showing {len(queued)} "
                f"from offset {args.offset} in ascending UP-ID order."
            )
            for row in queued:
                print(_format_path_row(row))
            return 0

        if args.command == "import-markdown":
            if CSV_PATH.exists() and not args.force:
                raise LedgerError(f"Refusing to overwrite existing CSV without --force: {CSV_PATH}")
            rows = import_existing_table()
            write_csv(rows, CSV_PATH)
            print(f"Imported existing handoff table into {CSV_PATH}")
            print(summary(rows))
            return 0

        if args.command == "arb-audit":
            comparison, groups = validate_english_arb(
                args.gymmane_repo.resolve(), read_handoff()
            )
            print(english_arb_report(comparison, groups))
            if args.show_keys:
                accounted = set()
                for _, heading, label, _ in ARB_CROSSWALKS:
                    accounted.update(_crosswalk_keys(read_handoff(), heading, label))
                print("Remaining GymMane-only English keys:")
                print("\n".join(sorted(comparison["source_only"] - accounted)))
            return 0

        rows = read_csv(CSV_PATH)
        scenarios = read_scenarios()
        validate_scenarios(scenarios, rows)
        current = read_handoff()
        expected = _replace_handoff_status_summary(current)
        table = render_table(rows, _newline_of(current))
        expected = _replace_generated_table(expected, table)
        expected = _replace_generated_status(expected, render_audit_status(rows, scenarios))
        validate_no_manual_batch3_counts(expected)

        if args.command == "render":
            gymmane_repo = args.gymmane_repo.resolve()
            validate_source(rows, gymmane_repo)
            validate_scenario_references(scenarios, gymmane_repo)
            comparison, groups = validate_english_arb(gymmane_repo, current)
            write_handoff(expected)
            print(f"Rendered {len(rows)} ledger rows into {HANDOFF_PATH}")
            print(english_arb_report(comparison, groups))
            print(summary(rows))
            return 0

        current_rows = parse_table_rows(current)
        validate_no_manual_batch3_counts(current)
        if _table_row_values(current_rows) != _table_row_values(rows) or expected != current:
            raise LedgerError(
                "Handoff summary, generated audit status, or ledger table differs from CSV; "
                "run the 'render' command"
            )
        if not args.skip_source_check:
            validate_source(rows, args.gymmane_repo.resolve())
            validate_scenario_references(scenarios, args.gymmane_repo.resolve())
            print(f"Pinned source/path and local exact-path checks passed ({SOURCE_BASE}..{SOURCE_HEAD})")
            comparison, groups = validate_english_arb(
                args.gymmane_repo.resolve(), current
            )
            print(english_arb_report(comparison, groups))
        else:
            print("Source Git reconciliation skipped by request")
        print("Both ledgers, pinned revisions, cross-references, and generated handoff status/table passed")
        print(summary(rows))
        print("Note: this validates inventory and evidence-record consistency only, not semantic parity or runtime success.")
        if args.require_complete:
            incomplete_rows = audit_completion_gaps(rows)
            if incomplete_rows:
                raise LedgerError(
                    f"Step 6 completeness gate failed: {len(incomplete_rows)} of {len(rows)} rows "
                    "are not VERIFIED with both an evidence reference and audit note; "
                    f"first gap: {_format_path_row(incomplete_rows[0])}"
                )
            print(f"Step 6 completeness gate passed: all {len(rows)} rows have verified evidence and notes.")
        return 0
    except (LedgerError, OSError, UnicodeError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
