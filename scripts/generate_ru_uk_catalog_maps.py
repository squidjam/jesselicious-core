#!/usr/bin/env python3
"""Generate Russian and Ukrainian maps for the local exercise IDs."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

import gymmane_catalog_audit as audit


ROOT = Path(__file__).resolve().parents[1]
SOURCE_ROOT = ROOT.parent / "GymMane"
SOURCE_SHA = "782a9960eac14ac7009f43ea1987556c5fada6d7"
LOCALES = ("ru", "uk")
UK_NAME_OVERRIDES = {"7xeukSt": "Лопаткові віджимання на паралельних брусах"}
UK_STEP_OVERRIDES = {
    "bZq4bwK": [
        "Прикріпи диск до пояса для обтяжень або затисни гантель між щиколотками.",
        "Візьмися за паралельні бруси та піднімися в упор на прямих руках, тримаючи тулуб вертикально.",
        "Плавно опускайся, тримаючи лікті близько до тулуба.",
        "Опустися, доки верхня частина рук не стане паралельною до підлоги або трохи нижче.",
        "Сильно відштовхнися від брусів і випрями руки.",
    ],
    "7xeukSt": [
        "Стань в упор на паралельних брусах на прямих руках, напруж м'язи корпуса.",
        "Не згинай лікті протягом усього руху.",
        "Повільно опусти тулуб між плечима, дозволяючи лопаткам піднятися до вух.",
        "Зроби коротку паузу внизу, потім відштовхнися від брусів, опусти плечі й підніми груди.",
        "Повтори потрібну кількість разів.",
    ],
}


def dart_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False).replace("$", r"\$")


def render_map(locale: str, names: dict[str, str], steps: dict[str, list[str]]) -> str:
    suffix = locale.capitalize()
    lines = [f"const Map<String, String> kExerciseName{suffix} = {{"]
    lines.extend(f"  {dart_string(key)}: {dart_string(value)}," for key, value in names.items())
    lines.extend(["};", "", f"const Map<String, List<String>> kExerciseSteps{suffix} = {{"])
    for key, values in steps.items():
        lines.append(f"  {dart_string(key)}: [")
        lines.extend(f"    {dart_string(value)}," for value in values)
        lines.append("  ],")
    lines.extend(["};", ""])
    return "\n".join(lines)


def generated_files() -> dict[Path, str]:
    revision = subprocess.run(
        ["git", "-C", str(SOURCE_ROOT), "rev-parse", "HEAD"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout.strip()
    if revision != SOURCE_SHA:
        raise audit.CatalogAuditError(f"GymMane must be at {SOURCE_SHA}, found {revision}")

    local_catalog = audit.parse_exercises((ROOT / "lib/catalog/exercise_catalog.dart").read_text(encoding="utf-8"))
    source_catalog = audit.parse_exercises(
        (SOURCE_ROOT / "lib/catalog/exercise_catalog.dart").read_text(encoding="utf-8")
    )
    local_ids = set(local_catalog)
    source_ids = set(source_catalog)
    if len(local_ids) != 515 or len(source_ids) != 515 or local_ids != source_ids:
        raise audit.CatalogAuditError(
            f"unexpected catalog scope: {len(local_ids)} local IDs, {len(source_ids)} source IDs"
        )

    result = {}
    for locale in LOCALES:
        source_text = (SOURCE_ROOT / f"lib/l10n/catalog_{locale}.dart").read_text(encoding="utf-8")
        suffix = locale.capitalize()
        names = audit._dart_constant_value(source_text, f"kExerciseName{suffix}")
        steps = audit._dart_constant_value(source_text, f"kExerciseSteps{suffix}")
        if not isinstance(names, dict) or not isinstance(steps, dict):
            raise audit.CatalogAuditError(f"unexpected {locale} map shape")
        if set(names) != source_ids or set(steps) != source_ids:
            raise audit.CatalogAuditError(f"{locale} maps do not exactly cover source exercise IDs")

        local_names = {key: value for key, value in names.items() if key in local_ids}
        local_steps = {key: value for key, value in steps.items() if key in local_ids}
        if set(local_names) != local_ids or set(local_steps) != local_ids:
            raise audit.CatalogAuditError(f"{locale} maps do not cover every local exercise ID")
        if locale == "uk":
            local_names.update(UK_NAME_OVERRIDES)
            local_steps.update(UK_STEP_OVERRIDES)
        mismatched_steps = [
            key for key in local_ids if len(local_steps[key]) != len(local_catalog[key].steps)
        ]
        if mismatched_steps:
            raise audit.CatalogAuditError(
                f"{locale} step counts differ from local exercises: {sorted(mismatched_steps)}"
            )

        result[ROOT / f"lib/l10n/catalog_{locale}.dart"] = render_map(locale, local_names, local_steps)
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="write generated Dart catalogs")
    args = parser.parse_args()
    files = generated_files()
    differences = [
        path for path, content in files.items()
        if not path.exists() or path.read_text(encoding="utf-8") != content
    ]
    if args.write:
        for path, content in files.items():
            path.write_text(content, encoding="utf-8", newline="\n")
        print(
            f"Generated {len(files)} locale maps for 515 exercise IDs from GymMane "
            f"{SOURCE_SHA} with the documented Ukrainian movement corrections."
        )
        return 0
    if differences:
        raise audit.CatalogAuditError(
            "generated catalogs differ: " + ", ".join(str(path) for path in differences)
        )
    print(
        f"Russian and Ukrainian maps match GymMane {SOURCE_SHA} for all 515 IDs plus "
        "the documented Ukrainian movement corrections."
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except audit.CatalogAuditError as error:
        print(f"catalog generation failed: {error}", file=sys.stderr)
        raise SystemExit(1)