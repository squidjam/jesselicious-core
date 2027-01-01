#!/usr/bin/env python3
"""Compare GymMane and Jesselicious exercise catalog records."""

from __future__ import annotations

import argparse
import ast
import json
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Mapping


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SOURCE = ROOT.parent / "GymMane" / "lib" / "catalog" / "exercise_catalog.dart"
DEFAULT_LOCAL = ROOT / "lib" / "catalog" / "exercise_catalog.dart"
DEFAULT_SOURCE_L10N = DEFAULT_SOURCE.parents[1] / "l10n"
DEFAULT_LOCAL_L10N = DEFAULT_LOCAL.parents[1] / "l10n"
EXERCISE_BLOCK = re.compile(r"\bExercise\(\s*(.*?)^\s*\),", re.DOTALL | re.MULTILINE)
STRING_TOKEN = re.compile(
    r"""(?P<quote>['"])(?P<value>(?:\\.|(?!(?P=quote)).)*)(?P=quote)"""
)
MAP_KEY = re.compile(
    r"""(?m)^\s*(?P<quote>['"])(?P<value>(?:\\.|(?!(?P=quote)).)*)(?P=quote)\s*:"""
)
FIELDS = (
    "name",
    "primary",
    "secondary",
    "equipment",
    "difficulty",
    "art",
    "steps",
    "mode",
    "aliases",
    "kind",
)
CATALOG_CONSTANTS = (
    "kNeedsKit",
    "kWarmupIds",
    "kStretchIds",
    "kCalisthenicsEquipment",
    "kSportIcons",
    "kCardioExtras",
    "kProgressions",
    "kSlowReps",
    "kExerciseModes",
)


class CatalogAuditError(ValueError):
    """Raised when a catalog record cannot be parsed unambiguously."""


@dataclass(frozen=True)
class ExerciseRecord:
    exercise_id: str
    name: str
    primary: str
    secondary: tuple[str, ...]
    equipment: str
    difficulty: str
    art: str
    steps: tuple[str, ...]
    mode: str = ""
    aliases: tuple[str, ...] = ()
    kind: str = ""


def _decode_string(value: str, quote: str) -> str:
    try:
        decoded = ast.literal_eval(f"{quote}{value}{quote}")
    except (SyntaxError, ValueError) as error:
        raise CatalogAuditError(f"invalid Dart string literal: {value}") from error
    if not isinstance(decoded, str):
        raise CatalogAuditError(f"expected a string literal: {value}")
    return decoded


def _string_field(body: str, field: str, exercise_id: str) -> str:
    value = _optional_string_field(body, field)
    if value is None:
        raise CatalogAuditError(f"{exercise_id}: missing {field} string field")
    return value


def _optional_string_field(body: str, field: str) -> str | None:
    pattern = re.compile(
        r"(?m)^\s*"
        + re.escape(field)
        + r""":\s*(?P<quote>['"])(?P<value>(?:\\.|(?!(?P=quote)).)*)(?P=quote),"""
    )
    match = pattern.search(body)
    if match is None:
        return None
    return _decode_string(match.group("value"), match.group("quote"))


def _list_field(body: str, field: str, exercise_id: str) -> tuple[str, ...]:
    value = _optional_list_field(body, field)
    if value is None:
        raise CatalogAuditError(f"{exercise_id}: missing {field} list field")
    return value


def _optional_list_field(body: str, field: str) -> tuple[str, ...] | None:
    pattern = re.compile(
        r"(?ms)^\s*{}:\s*\[(.*?)\],".format(re.escape(field))
    )
    match = pattern.search(body)
    if match is None:
        return None
    return tuple(
        _decode_string(token.group("value"), token.group("quote"))
        for token in STRING_TOKEN.finditer(match.group(1))
    )


def parse_exercises(source: str) -> dict[str, ExerciseRecord]:
    """Parse the exercise constructor records and the fields used for parity review."""
    records: dict[str, ExerciseRecord] = {}
    for match in EXERCISE_BLOCK.finditer(source):
        body = match.group(1)
        exercise_id = _string_field(body, "id", "<unknown>")
        if exercise_id in records:
            raise CatalogAuditError(f"duplicate exercise ID: {exercise_id}")
        records[exercise_id] = ExerciseRecord(
            exercise_id=exercise_id,
            name=_string_field(body, "name", exercise_id),
            primary=_string_field(body, "primary", exercise_id),
            secondary=_list_field(body, "secondary", exercise_id),
            equipment=_string_field(body, "equipment", exercise_id),
            difficulty=_string_field(body, "difficulty", exercise_id),
            art=_string_field(body, "art", exercise_id),
            steps=_list_field(body, "steps", exercise_id),
            mode=_optional_string_field(body, "mode") or "",
            aliases=_optional_list_field(body, "aliases") or (),
            kind=_optional_string_field(body, "kind") or "",
        )
    if not records:
        raise CatalogAuditError("no Exercise records found")
    return records


def parse_map_keys(source: str, declaration: str) -> set[str]:
    """Return the string keys of a named Dart map declaration."""
    pattern = re.compile(
        r"\b" + re.escape(declaration) + r"\s*=\s*\{(.*?)^\s*\};",
        re.DOTALL | re.MULTILINE,
    )
    match = pattern.search(source)
    if match is None:
        raise CatalogAuditError(f"missing Dart map declaration: {declaration}")
    values = [
        _decode_string(key.group("value"), key.group("quote"))
        for key in MAP_KEY.finditer(match.group(1))
    ]
    keys = set(values)
    if len(keys) != len(values):
        raise CatalogAuditError(f"duplicate keys in Dart map: {declaration}")
    return keys


def compare_locale_map_keys(
    source_catalog: Mapping[str, ExerciseRecord],
    local_catalog: Mapping[str, ExerciseRecord],
    source_map: str,
    local_map: str,
    declaration: str,
) -> dict[str, object]:
    source_keys = parse_map_keys(source_map, declaration)
    local_keys = parse_map_keys(local_map, declaration)
    source_ids = set(source_catalog)
    local_ids = set(local_catalog)
    return {
        "source_key_count": len(source_keys),
        "local_key_count": len(local_keys),
        "source_keys_not_in_source_catalog": sorted(source_keys - source_ids),
        "source_catalog_ids_without_key": sorted(source_ids - source_keys),
        "local_keys_not_in_local_catalog": sorted(local_keys - local_ids),
        "local_catalog_ids_without_key": sorted(local_ids - local_keys),
        "source_keys_absent_from_local_catalog": sorted(source_keys - local_ids),
        "source_only_map_keys": sorted(source_keys - local_keys),
    }


def _dart_constant_value(source: str, declaration: str) -> object:
    assignment = re.search(r"\b" + re.escape(declaration) + r"\s*=\s*", source)
    if assignment is None:
        raise CatalogAuditError(f"missing Dart constant: {declaration}")

    start = assignment.end()
    delimiters = {"[": "]", "{": "}", "(": ")"}
    closing = {value: key for key, value in delimiters.items()}
    stack: list[str] = []
    quote: str | None = None
    escaped = False
    line_comment = False
    block_comment = False
    index = start
    while index < len(source):
        char = source[index]
        next_char = source[index + 1] if index + 1 < len(source) else ""
        if line_comment:
            if char == "\n":
                line_comment = False
        elif block_comment:
            if char == "*" and next_char == "/":
                block_comment = False
                index += 1
        elif quote is not None:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == quote:
                quote = None
        elif char == "/" and next_char == "/":
            line_comment = True
            index += 1
        elif char == "/" and next_char == "*":
            block_comment = True
            index += 1
        elif char in "'\"":
            quote = char
        elif char in delimiters:
            stack.append(char)
        elif char in closing:
            if not stack or stack.pop() != closing[char]:
                raise CatalogAuditError(f"unbalanced Dart constant: {declaration}")
        elif char == ";" and not stack:
            expression = source[start:index].strip()
            try:
                return ast.literal_eval(expression)
            except (SyntaxError, ValueError) as error:
                raise CatalogAuditError(
                    f"unsupported Dart constant literal: {declaration}"
                ) from error
        index += 1
    raise CatalogAuditError(f"unterminated Dart constant: {declaration}")


def _compare_constant_values(name: str, source: object, local: object) -> dict[str, object]:
    if isinstance(source, dict) and isinstance(local, dict):
        source_keys = set(source)
        local_keys = set(local)
        shared = source_keys & local_keys
        return {
            "source_entry_count": len(source),
            "local_entry_count": len(local),
            "source_only_entries": sorted(source_keys - local_keys),
            "local_only_entries": sorted(local_keys - source_keys),
            "shared_value_differences": [
                {"key": key, "source": source[key], "local": local[key]}
                for key in sorted(shared)
                if source[key] != local[key]
            ],
        }

    if isinstance(source, set) and isinstance(local, set):
        return {
            "source_entry_count": len(source),
            "local_entry_count": len(local),
            "source_only_entries": sorted(source - local),
            "local_only_entries": sorted(local - source),
        }

    if isinstance(source, list) and isinstance(local, list):
        source_nested = bool(source) and isinstance(source[0], list)
        local_nested = bool(local) and isinstance(local[0], list)
        if source_nested != local_nested:
            raise CatalogAuditError(f"constant shape differs: {name}")
        if source_nested:
            source_entries = {tuple(entry) for entry in source}
            local_entries = {tuple(entry) for entry in local}
            return {
                "source_entry_count": len(source),
                "local_entry_count": len(local),
                "source_only_entries": [list(entry) for entry in sorted(source_entries - local_entries)],
                "local_only_entries": [list(entry) for entry in sorted(local_entries - source_entries)],
            }
        source_entries = set(source)
        local_entries = set(local)
        return {
            "source_entry_count": len(source),
            "local_entry_count": len(local),
            "source_only_entries": sorted(source_entries - local_entries),
            "local_only_entries": sorted(local_entries - source_entries),
            "order_differs": source != local,
        }

    raise CatalogAuditError(f"unsupported or mismatched Dart constant type: {name}")


def compare_catalog_constants(
    source: str, local: str, declarations: tuple[str, ...] = CATALOG_CONSTANTS
) -> dict[str, dict[str, object]]:
    return {
        declaration: _compare_constant_values(
            declaration,
            _dart_constant_value(source, declaration),
            _dart_constant_value(local, declaration),
        )
        for declaration in declarations
    }


def compare_catalogs(
    source: Mapping[str, ExerciseRecord], local: Mapping[str, ExerciseRecord]
) -> dict[str, object]:
    source_ids = set(source)
    local_ids = set(local)
    source_only = source_ids - local_ids
    local_only = local_ids - source_ids
    shared = source_ids & local_ids
    field_differences = {
        field: sorted(
            exercise_id
            for exercise_id in shared
            if getattr(source[exercise_id], field) != getattr(local[exercise_id], field)
        )
        for field in FIELDS
    }

    def summary(record: ExerciseRecord) -> dict[str, str]:
        return {"id": record.exercise_id, "name": record.name, "art": record.art}

    return {
        "source_record_count": len(source),
        "local_record_count": len(local),
        "shared_id_count": len(shared),
        "source_only_count": len(source_only),
        "source_only_exercises": [summary(source[key]) for key in sorted(source_only)],
        "local_only_count": len(local_only),
        "local_only_exercises": [summary(local[key]) for key in sorted(local_only)],
        "shared_field_difference_counts": {
            field: len(exercise_ids) for field, exercise_ids in field_differences.items()
        },
        "shared_field_differences": field_differences,
        "shared_art_mismatches": [
            {
                "id": exercise_id,
                "source": source[exercise_id].art,
                "local": local[exercise_id].art,
            }
            for exercise_id in field_differences["art"]
        ],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE)
    parser.add_argument("--local", type=Path, default=DEFAULT_LOCAL)
    parser.add_argument(
        "--source-spanish", type=Path, default=DEFAULT_SOURCE_L10N / "catalog_es.dart"
    )
    parser.add_argument(
        "--local-spanish", type=Path, default=DEFAULT_LOCAL_L10N / "catalog_es.dart"
    )
    parser.add_argument(
        "--source-vietnamese", type=Path, default=DEFAULT_SOURCE_L10N / "catalog_vi.dart"
    )
    parser.add_argument(
        "--local-vietnamese", type=Path, default=DEFAULT_LOCAL_L10N / "catalog_vi.dart"
    )
    args = parser.parse_args()
    source_text = args.source.read_text(encoding="utf-8")
    local_text = args.local.read_text(encoding="utf-8")
    source = parse_exercises(source_text)
    local = parse_exercises(local_text)
    report = compare_catalogs(source, local)
    report["catalog_constant_audits"] = compare_catalog_constants(source_text, local_text)
    report["locale_map_key_audits"] = {
        "spanish_names": compare_locale_map_keys(
            source,
            local,
            args.source_spanish.read_text(encoding="utf-8"),
            args.local_spanish.read_text(encoding="utf-8"),
            "kExerciseNameEs",
        ),
        "vietnamese_steps": compare_locale_map_keys(
            source,
            local,
            args.source_vietnamese.read_text(encoding="utf-8"),
            args.local_vietnamese.read_text(encoding="utf-8"),
            "kExerciseStepsVi",
        ),
    }
    print(json.dumps(report, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())