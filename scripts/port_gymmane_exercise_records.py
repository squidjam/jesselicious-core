#!/usr/bin/env python3
"""Port the source-only exercise records and data from the pinned GymMane revision."""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
from collections import Counter
from pathlib import Path
from typing import Any

import generate_exercise_artwork as artwork
import gymmane_catalog_audit as audit


ROOT = Path(__file__).resolve().parents[1]
SOURCE_ROOT = ROOT.parent / "GymMane"
SOURCE_SHA = "782a9960eac14ac7009f43ea1987556c5fada6d7"
SOURCE_CATALOG = SOURCE_ROOT / "lib/catalog/exercise_catalog.dart"
LOCAL_CATALOG = ROOT / "lib/catalog/exercise_catalog.dart"
ARTWORK_MANIFEST = ROOT / "assets/data/exercise_artwork_manifest.json"
EXPECTED_SOURCE_COUNT = 515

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

LOCALE_MAPS = {
    "es": ("kExerciseNameEs", "kExerciseStepsEs"),
    "it": ("kExerciseNameIt", "kExerciseStepsIt"),
    "pt": ("kExerciseNamePt", "kExerciseStepsPt"),
    "vi": ("kExerciseStepsVi",),
    "zh": ("kExerciseNameZh", "kExerciseStepsZh"),
}
TABLE_ADDITION_COUNTS = {
    "kNeedsKit": 9,
    "kProgressions": 8,
    "kSlowReps": 2,
    "kExerciseModes": 19,
}
EXTERNAL_ARTWORK_REASON = (
    "No external-provider artwork mapping was approved during this source catalog port."
)


class PortError(ValueError):
    """Raised when source data or the existing local state is outside the port scope."""


def dart_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False).replace("$", r"\$")


def write_lf(path: Path, content: str) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as handle:
        handle.write(content)


def source_revision() -> str:
    return subprocess.run(
        ["git", "-C", str(SOURCE_ROOT), "rev-parse", "HEAD"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout.strip()


def record_blocks(source_text: str) -> tuple[list[str], dict[str, str]]:
    order: list[str] = []
    blocks: dict[str, str] = {}
    for match in audit.EXERCISE_BLOCK.finditer(source_text):
        exercise_id = audit._string_field(match.group(1), "id", "<unknown>")
        if exercise_id in blocks:
            raise PortError(f"duplicate source exercise block: {exercise_id}")
        order.append(exercise_id)
        blocks[exercise_id] = match.group(0)
    return order, blocks


def insert_records(local_text: str, source_text: str, local_ids: set[str]) -> str:
    source_order, source_blocks = record_blocks(source_text)
    local_blocks = list(audit.EXERCISE_BLOCK.finditer(local_text))
    local_order = [
        audit._string_field(match.group(1), "id", "<unknown>") for match in local_blocks
    ]
    source_shared_order = [exercise_id for exercise_id in source_order if exercise_id in local_ids]
    if source_shared_order != local_order:
        raise PortError("shared exercise ordering differs from GymMane; refusing to reorder local records")

    missing = PORTED_EXERCISE_IDS - local_ids
    insertions: list[tuple[int, list[str]]] = []
    pending: list[str] = []
    local_positions = {
        exercise_id: local_text.rfind("\n", 0, match.start()) + 1
        for exercise_id, match in zip(local_order, local_blocks)
    }
    for exercise_id in source_order:
        if exercise_id in missing:
            pending.append(exercise_id)
        elif pending:
            insertions.append((local_positions[exercise_id], pending))
            pending = []

    if pending:
        terminator = re.search(r"(?m)^\];\s*$", local_text)
        if terminator is None:
            raise PortError("could not find the end of kExercises")
        insertions.append((terminator.start(), pending))

    for position, ids in reversed(insertions):
        addition = "".join(f"  {source_blocks[exercise_id]}\n" for exercise_id in ids)
        local_text = local_text[:position] + addition + local_text[position:]
    return local_text


def append_literal_entries(text: str, declaration: str, closing: str, rendered: list[str]) -> str:
    if not rendered:
        return text
    assignment = re.search(r"\b" + re.escape(declaration) + r"\s*=", text)
    if assignment is None:
        raise PortError(f"missing local Dart constant: {declaration}")
    close = re.search(r"(?m)^\s*" + re.escape(closing) + r";", text[assignment.end():])
    if close is None:
        raise PortError(f"could not locate the end of {declaration}")
    position = assignment.end() + close.start()
    return text[:position] + "".join(f"{line}\n" for line in rendered) + text[position:]


def merge_table(text: str, source_text: str, declaration: str) -> str:
    source_value = audit._dart_constant_value(source_text, declaration)
    local_value = audit._dart_constant_value(text, declaration)

    if isinstance(source_value, set) and isinstance(local_value, set):
        desired = {
            value for value in source_value
            if isinstance(value, str) and value in PORTED_EXERCISE_IDS
        }
        if len(desired) != TABLE_ADDITION_COUNTS[declaration]:
            raise PortError(f"unexpected {declaration} additions: {len(desired)}")
        additions = sorted(desired - local_value)
        return append_literal_entries(
            text, declaration, "}", [f"  {dart_string(value)}," for value in additions]
        )

    if isinstance(source_value, dict) and isinstance(local_value, dict):
        for key in source_value.keys() & local_value.keys():
            if key in PORTED_EXERCISE_IDS and source_value[key] != local_value[key]:
                raise PortError(f"refusing to overwrite local {declaration} value for {key}")
        desired = [
            (key, value)
            for key, value in source_value.items()
            if key in PORTED_EXERCISE_IDS
        ]
        if len(desired) != TABLE_ADDITION_COUNTS[declaration]:
            raise PortError(f"unexpected {declaration} additions: {len(desired)}")
        additions = [(key, value) for key, value in desired if key not in local_value]
        rendered = [f"  {dart_string(key)}: {dart_string(value)}," for key, value in additions]
        return append_literal_entries(text, declaration, "}", rendered)

    if isinstance(source_value, list) and isinstance(local_value, list):
        desired = [
            value
            for value in source_value
            if isinstance(value, list)
            and any(item in PORTED_EXERCISE_IDS for item in value)
        ]
        if len(desired) != TABLE_ADDITION_COUNTS[declaration]:
            raise PortError(f"unexpected {declaration} additions: {len(additions)}")
        additions = [value for value in desired if value not in local_value]
        rendered = [
            "  [\n" + "".join(f"    {dart_string(item)},\n" for item in value) + "  ],"
            for value in additions
        ]
        return append_literal_entries(text, declaration, "]", rendered)

    raise PortError(f"unexpected Dart literal shape for {declaration}")


def render_map_entry(key: str, value: Any) -> list[str]:
    if isinstance(value, str):
        return [f"  {dart_string(key)}: {dart_string(value)},"]
    if isinstance(value, list) and all(isinstance(item, str) for item in value):
        return [
            f"  {dart_string(key)}: [",
            *(f"    {dart_string(item)}," for item in value),
            "  ],",
        ]
    raise PortError(f"unsupported localized map value for {key}")


def merge_locale_map(local_text: str, source_text: str, declaration: str) -> str:
    source_map = audit._dart_constant_value(source_text, declaration)
    local_map = audit._dart_constant_value(local_text, declaration)
    if not isinstance(source_map, dict) or not isinstance(local_map, dict):
        raise PortError(f"unexpected localized map shape: {declaration}")

    additions: list[str] = []
    for exercise_id, value in source_map.items():
        if exercise_id not in PORTED_EXERCISE_IDS:
            continue
        if exercise_id in local_map:
            if local_map[exercise_id] != value:
                raise PortError(f"refusing to overwrite local {declaration} value for {exercise_id}")
            continue
        additions.extend(render_map_entry(exercise_id, value))

    return append_literal_entries(local_text, declaration, "}", additions)


def build_artwork_manifest(
    source_records: dict[str, audit.ExerciseRecord],
    final_records: dict[str, audit.ExerciseRecord],
) -> tuple[dict[str, Any], str]:
    payload = json.loads(ARTWORK_MANIFEST.read_text(encoding="utf-8"))
    entries = payload["exercises"]
    if not set(entries) <= set(final_records):
        raise PortError("artwork manifest has IDs outside the final exercise catalog")

    for exercise_id in source_records:
        if exercise_id not in PORTED_EXERCISE_IDS:
            continue
        exercise = source_records[exercise_id]
        original_asset = f"assets/art/{exercise.art}.txt"
        if exercise_id not in entries:
            providers: dict[str, Any] = {
                "original": {
                    "status": "mapped",
                    "format": "jesselicious-path-sequence",
                    "asset": original_asset,
                    "source": "original",
                    "sourceRepository": "InlitX/GymMane",
                    "sourceRevision": SOURCE_SHA,
                }
            }
            for provider in artwork.SOURCES:
                providers[provider] = {
                    "status": "unmatched",
                    "reason": EXTERNAL_ARTWORK_REASON,
                }
            entries[exercise_id] = {
                "name": exercise.name,
                "equipment": exercise.equipment,
                "aliases": list(exercise.aliases),
                "providers": providers,
            }
        else:
            existing = entries[exercise_id]
            original = existing["providers"]["original"]
            if (
                existing["name"] != exercise.name
                or existing["equipment"] != exercise.equipment
                or existing["aliases"] != list(exercise.aliases)
                or original.get("status") != "mapped"
                or original.get("asset") != original_asset
            ):
                raise PortError(f"existing artwork manifest entry differs for {exercise_id}")

    summary: dict[str, dict[str, int]] = {}
    for provider in ("original", *artwork.SOURCES):
        totals: Counter[str] = Counter()
        for entry in entries.values():
            status = entry["providers"][provider]["status"]
            if provider == "original":
                totals["matched" if status == "mapped" else "unmatched"] += 1
            elif status == "mapped":
                totals["matched"] += 1
            elif status in {"ambiguous", "unmatched"}:
                totals[status] += 1
            else:
                raise PortError(f"unexpected {provider} mapping status: {status}")
        if provider == "original":
            summary[provider] = {"matched": totals["matched"], "unmatched": totals["unmatched"]}
        else:
            summary[provider] = {
                "matched": totals["matched"],
                "ambiguous": totals["ambiguous"],
                "unmatched": totals["unmatched"],
            }

    payload["catalogVersion"] = 2
    payload["inventoryCount"] = len(final_records)
    payload["summary"] = summary

    review: dict[str, dict[str, list[dict[str, Any]]]] = {
        provider: {"unmatched": [], "ambiguous": []}
        for provider in ("original", *artwork.SOURCES)
    }
    for exercise_id, entry in entries.items():
        for provider in review:
            mapping = entry["providers"][provider]
            status = mapping["status"]
            if provider == "original" and status == "missing":
                status = "unmatched"
            if status not in review[provider]:
                continue
            item = {
                "id": exercise_id,
                "name": entry["name"],
                "equipment": entry["equipment"],
                "aliases": entry["aliases"],
            }
            if mapping.get("candidates"):
                item["candidates"] = mapping["candidates"]
            review[provider][status].append(item)

    return payload, artwork.render_review(payload, review)


def build_updates() -> tuple[dict[Path, str], list[tuple[Path, Path]]]:
    revision = source_revision()
    if revision != SOURCE_SHA:
        raise PortError(f"GymMane must be at {SOURCE_SHA}, found {revision}")

    source_text = SOURCE_CATALOG.read_text(encoding="utf-8")
    local_text = LOCAL_CATALOG.read_text(encoding="utf-8")
    source_records = audit.parse_exercises(source_text)
    local_records = audit.parse_exercises(local_text)
    source_ids = set(source_records)
    local_ids = set(local_records)
    if len(source_ids) != EXPECTED_SOURCE_COUNT or len(PORTED_EXERCISE_IDS) != 44:
        raise PortError("pinned source catalog or port ID inventory has an unexpected size")
    if not PORTED_EXERCISE_IDS <= source_ids or not local_ids <= source_ids:
        raise PortError("catalog IDs do not match the pinned source scope")
    if source_ids - local_ids != PORTED_EXERCISE_IDS - local_ids:
        raise PortError("local source-only IDs differ from the authorized 44-record port")

    target_text = insert_records(local_text, source_text, local_ids)
    for declaration in TABLE_ADDITION_COUNTS:
        target_text = merge_table(target_text, source_text, declaration)
    final_records = audit.parse_exercises(target_text)
    if set(final_records) != source_ids:
        raise PortError("ported catalog does not exactly cover the pinned source IDs")
    for exercise_id in PORTED_EXERCISE_IDS:
        if final_records[exercise_id] != source_records[exercise_id]:
            raise PortError(f"ported exercise differs from pinned source: {exercise_id}")

    updates: dict[Path, str] = {LOCAL_CATALOG: target_text}
    for locale, declarations in LOCALE_MAPS.items():
        source_path = SOURCE_ROOT / "lib" / "l10n" / f"catalog_{locale}.dart"
        local_path = ROOT / "lib" / "l10n" / f"catalog_{locale}.dart"
        source_locale_text = source_path.read_text(encoding="utf-8")
        local_locale_text = local_path.read_text(encoding="utf-8")
        for declaration in declarations:
            local_locale_text = merge_locale_map(local_locale_text, source_locale_text, declaration)
        updates[local_path] = local_locale_text

    spanish_names = audit._dart_constant_value(
        (SOURCE_ROOT / "lib/l10n/catalog_es.dart").read_text(encoding="utf-8"),
        "kExerciseNameEs",
    )
    spanish_steps = audit._dart_constant_value(
        (SOURCE_ROOT / "lib/l10n/catalog_es.dart").read_text(encoding="utf-8"),
        "kExerciseStepsEs",
    )
    if not PORTED_EXERCISE_IDS <= set(spanish_names) or not PORTED_EXERCISE_IDS <= set(spanish_steps):
        raise PortError("pinned Spanish maps do not cover all ported exercises")

    manifest, review = build_artwork_manifest(source_records, final_records)
    updates[ARTWORK_MANIFEST] = json.dumps(manifest, ensure_ascii=False, indent=2) + "\n"
    updates[artwork.REVIEW] = review

    source_order, _ = record_blocks(source_text)
    artwork_files: list[tuple[Path, Path]] = []
    for exercise_id in source_order:
        if exercise_id not in PORTED_EXERCISE_IDS:
            continue
        art = source_records[exercise_id].art
        source_art = SOURCE_ROOT / "assets" / "art" / f"{art}.txt"
        local_art = ROOT / "assets" / "art" / f"{art}.txt"
        if not source_art.is_file():
            raise PortError(f"pinned original art file is missing: {source_art}")
        if local_art.exists() and local_art.read_bytes() != source_art.read_bytes():
            raise PortError(f"refusing to overwrite different local art: {local_art}")
        if not local_art.exists():
            artwork_files.append((source_art, local_art))

    return updates, artwork_files


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="write the source-pinned catalog port")
    args = parser.parse_args()
    updates, artwork_files = build_updates()
    differences = [
        path for path, content in updates.items()
        if not path.exists() or path.read_text(encoding="utf-8") != content
    ]
    if args.write:
        for source, destination in artwork_files:
            shutil.copyfile(source, destination)
        for path, content in updates.items():
            write_lf(path, content)
        print(
            f"Ported the 44 source-only exercise records and related data from GymMane {SOURCE_SHA}; "
            f"added {len(artwork_files)} original art files and updated {len(differences)} data files."
        )
        return 0
    if differences or artwork_files:
        paths = [str(path.relative_to(ROOT)) for path in differences]
        paths.extend(str(destination.relative_to(ROOT)) for _, destination in artwork_files)
        raise PortError("source port is incomplete; run with --write: " + ", ".join(paths))
    print(f"All 44 source-only exercise records match GymMane {SOURCE_SHA}.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (PortError, audit.CatalogAuditError) as error:
        print(f"exercise catalog port failed: {error}", file=sys.stderr)
        raise SystemExit(1)