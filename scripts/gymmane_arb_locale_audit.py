#!/usr/bin/env python3
"""Compare a pinned GymMane ARB locale with its Jesselicious counterpart."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

import gymmane_sync_ledger as ledger


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SOURCE_REPO = ROOT.parent / "GymMane"
PLACEHOLDER = re.compile(r"\{\s*([A-Za-z_][A-Za-z0-9_]*)")


class ArbLocaleAuditError(ValueError):
    """Raised when an ARB file is invalid or cannot be compared safely."""


def parse_arb(content: bytes, path: str) -> dict[str, Any]:
    try:
        document = json.loads(content.decode("utf-8"))
    except (UnicodeError, json.JSONDecodeError) as error:
        raise ArbLocaleAuditError(f"could not parse ARB file {path}: {error}") from error
    if not isinstance(document, dict):
        raise ArbLocaleAuditError(f"ARB file is not a JSON object: {path}")
    return document


def _messages(document: dict[str, Any]) -> dict[str, str]:
    messages = {
        key: value
        for key, value in document.items()
        if isinstance(key, str) and key != "@@locale" and not key.startswith("@")
    }
    invalid = [key for key, value in messages.items() if not isinstance(value, str)]
    if invalid:
        raise ArbLocaleAuditError(f"ARB messages must be strings: {sorted(invalid)}")
    return messages


def _placeholder_names(message: str) -> set[str]:
    return set(PLACEHOLDER.findall(message))


def _placeholder_types(document: dict[str, Any], key: str) -> dict[str, Any]:
    metadata = document.get(f"@{key}")
    if not isinstance(metadata, dict):
        return {}
    placeholders = metadata.get("placeholders")
    if not isinstance(placeholders, dict):
        return {}
    result = {}
    for name, spec in placeholders.items():
        result[name] = spec.get("type") if isinstance(spec, dict) else None
    return result


def compare_arb_documents(
    source: dict[str, Any],
    local: dict[str, Any],
    *,
    include_keys: bool = False,
    include_values: bool = False,
    include_other_values: bool = False,
) -> dict[str, Any]:
    source_messages = _messages(source)
    local_messages = _messages(local)
    source_keys = set(source_messages)
    local_keys = set(local_messages)
    shared = source_keys & local_keys
    placeholder_name_mismatches = []
    placeholder_type_mismatches = []

    for key in sorted(shared):
        source_names = _placeholder_names(source_messages[key])
        local_names = _placeholder_names(local_messages[key])
        if source_names != local_names:
            placeholder_name_mismatches.append(
                {
                    "key": key,
                    "source": sorted(source_names),
                    "local": sorted(local_names),
                }
            )
        source_types = _placeholder_types(source, key)
        local_types = _placeholder_types(local, key)
        type_differences = {
            name: {"source": source_types[name], "local": local_types[name]}
            for name in sorted(source_types.keys() & local_types.keys())
            if source_types[name] != local_types[name]
        }
        if type_differences:
            placeholder_type_mismatches.append({"key": key, "placeholders": type_differences})

    source_only = sorted(source_keys - local_keys)
    local_only = sorted(local_keys - source_keys)
    value_differences = [
        {"key": key, "source": source_messages[key], "local": local_messages[key]}
        for key in sorted(shared)
        if source_messages[key] != local_messages[key]
    ]
    brand_only_differences = [
        difference
        for difference in value_differences
        if "GymMane" in difference["source"]
        and difference["source"].replace("GymMane", "Jesselicious") == difference["local"]
    ]
    other_value_difference_keys = sorted(
        {difference["key"] for difference in value_differences}
        - {difference["key"] for difference in brand_only_differences}
    )
    other_value_differences = [
        difference
        for difference in value_differences
        if difference["key"] in other_value_difference_keys
    ]
    report: dict[str, Any] = {
        "source_locale": source.get("@@locale"),
        "local_locale": local.get("@@locale"),
        "source_message_count": len(source_messages),
        "local_message_count": len(local_messages),
        "shared_message_count": len(shared),
        "source_only_count": len(source_only),
        "local_only_count": len(local_only),
        "shared_value_difference_count": len(value_differences),
        "brand_only_value_difference_count": len(brand_only_differences),
        "other_value_difference_keys": other_value_difference_keys,
        "placeholder_name_mismatches": placeholder_name_mismatches,
        "placeholder_type_mismatches": placeholder_type_mismatches,
    }
    if include_keys:
        report["source_only_keys"] = source_only
        report["local_only_keys"] = local_only
    if include_values:
        report["shared_value_differences"] = value_differences
    if include_other_values:
        report["other_value_differences"] = other_value_differences
    return report


def compare_generated_accessors(
    document: dict[str, Any], generated: bytes, path: str, *, include_keys: bool = False
) -> dict[str, Any]:
    message_keys = set(_messages(document))
    accessor_keys = ledger._dart_string_accessors(generated, path) - {"localeName"}
    missing = sorted(message_keys - accessor_keys)
    extra = sorted(accessor_keys - message_keys)
    report: dict[str, Any] = {
        "arb_message_count": len(message_keys),
        "generated_accessor_count": len(accessor_keys),
        "missing_accessor_count": len(missing),
        "extra_accessor_count": len(extra),
    }
    if include_keys:
        report["missing_accessors"] = missing
        report["extra_accessors"] = extra
    return report


def audit_base_api(source_repo: Path, *, include_keys: bool = False) -> dict[str, Any]:
    source_arb_path = "lib/l10n/app_en.arb"
    local_arb_path = ROOT / source_arb_path
    source_api_path = "lib/l10n/app_localizations.dart"
    local_api_path = ROOT / source_api_path
    source_arb = parse_arb(
        ledger._revision_file(source_repo, ledger.SOURCE_HEAD, source_arb_path), source_arb_path
    )
    local_arb = parse_arb(local_arb_path.read_bytes(), str(local_arb_path))
    source_api = ledger._revision_file(source_repo, ledger.SOURCE_HEAD, source_api_path)
    local_api = local_api_path.read_bytes()
    return {
        "source": compare_generated_accessors(
            source_arb, source_api, source_api_path, include_keys=include_keys
        ),
        "local": compare_generated_accessors(
            local_arb, local_api, str(local_api_path), include_keys=include_keys
        ),
    }


def audit_locale(
    source_repo: Path,
    locale: str,
    *,
    include_keys: bool = False,
    include_values: bool = False,
    include_other_values: bool = False,
) -> dict[str, Any]:
    source_path = f"lib/l10n/app_{locale}.arb"
    local_path = ROOT / "lib" / "l10n" / f"app_{locale}.arb"
    source = parse_arb(
        ledger._revision_file(source_repo, ledger.SOURCE_HEAD, source_path), source_path
    )
    local = parse_arb(local_path.read_bytes(), str(local_path))
    source_base_path = "lib/l10n/app_en.arb"
    local_base_path = ROOT / source_base_path
    source_base = parse_arb(
        ledger._revision_file(source_repo, ledger.SOURCE_HEAD, source_base_path),
        source_base_path,
    )
    local_base = parse_arb(local_base_path.read_bytes(), str(local_base_path))
    report = compare_arb_documents(
        source,
        local,
        include_keys=include_keys,
        include_values=include_values,
        include_other_values=include_other_values,
    )
    generated_locale = "zh" if locale == "zh_Hant" else locale
    source_generated_path = f"lib/l10n/app_localizations_{generated_locale}.dart"
    local_generated_path = ROOT / source_generated_path
    source_generated = ledger._revision_file(
        source_repo, ledger.SOURCE_HEAD, source_generated_path
    )
    local_generated = local_generated_path.read_bytes()
    report["generated_accessors"] = {
        "source": compare_generated_accessors(
            source_base,
            source_generated,
            source_generated_path,
            include_keys=include_keys,
        ),
        "local": compare_generated_accessors(
            local_base,
            local_generated,
            str(local_generated_path),
            include_keys=include_keys,
        ),
    }
    source_base_keys = set(_messages(source_base))
    local_base_keys = set(_messages(local_base))
    source_locale_keys = set(_messages(source))
    local_locale_keys = set(_messages(local))
    source_fallback_keys = sorted(source_base_keys - source_locale_keys)
    local_fallback_keys = sorted(local_base_keys - local_locale_keys)
    source_uncompiled_keys = sorted(source_locale_keys - source_base_keys)
    local_uncompiled_keys = sorted(local_locale_keys - local_base_keys)
    report["translation_coverage"] = {
        "source_fallback_count": len(source_fallback_keys),
        "local_fallback_count": len(local_fallback_keys),
        "source_uncompiled_locale_key_count": len(source_uncompiled_keys),
        "local_uncompiled_locale_key_count": len(local_uncompiled_keys),
    }
    if include_keys:
        report["translation_coverage"].update(
            {
                "source_fallback_keys": source_fallback_keys,
                "local_fallback_keys": local_fallback_keys,
                "source_uncompiled_locale_keys": source_uncompiled_keys,
                "local_uncompiled_locale_keys": local_uncompiled_keys,
            }
        )
    report["locale"] = locale
    report["source_revision"] = ledger.SOURCE_HEAD
    return report


def audit_all_locales(
    source_repo: Path, local_paths: list[Path] | None = None
) -> dict[str, Any]:
    locale_reports = []
    if local_paths is None:
        local_paths = list((ROOT / "lib" / "l10n").glob("app_*.arb"))
    for local_path in sorted(local_paths):
        locale = local_path.stem.removeprefix("app_")
        try:
            full_report = audit_locale(source_repo, locale)
        except ledger.LedgerError as error:
            locale_reports.append(
                {"locale": locale, "source_available": False, "source_error": str(error)}
            )
            continue
        locale_reports.append(
            {
                "locale": locale,
                "source_available": True,
                "source_message_count": full_report["source_message_count"],
                "local_message_count": full_report["local_message_count"],
                "shared_message_count": full_report["shared_message_count"],
                "source_only_count": full_report["source_only_count"],
                "local_only_count": full_report["local_only_count"],
                "shared_value_difference_count": full_report["shared_value_difference_count"],
                "brand_only_value_difference_count": full_report[
                    "brand_only_value_difference_count"
                ],
                "other_value_difference_keys": full_report["other_value_difference_keys"],
                "placeholder_name_mismatch_keys": [
                    item["key"] for item in full_report["placeholder_name_mismatches"]
                ],
                "placeholder_type_mismatch_keys": [
                    item["key"] for item in full_report["placeholder_type_mismatches"]
                ],
                "source_generated_missing": full_report["generated_accessors"]["source"][
                    "missing_accessor_count"
                ],
                "source_generated_extra": full_report["generated_accessors"]["source"][
                    "extra_accessor_count"
                ],
                "local_generated_missing": full_report["generated_accessors"]["local"][
                    "missing_accessor_count"
                ],
                "local_generated_extra": full_report["generated_accessors"]["local"][
                    "extra_accessor_count"
                ],
                "source_fallback_count": full_report["translation_coverage"][
                    "source_fallback_count"
                ],
                "local_fallback_count": full_report["translation_coverage"][
                    "local_fallback_count"
                ],
                "source_uncompiled_locale_key_count": full_report["translation_coverage"][
                    "source_uncompiled_locale_key_count"
                ],
                "local_uncompiled_locale_key_count": full_report["translation_coverage"][
                    "local_uncompiled_locale_key_count"
                ],
            }
        )

    matched = [report for report in locale_reports if report["source_available"]]
    return {
        "source_revision": ledger.SOURCE_HEAD,
        "local_locale_count": len(locale_reports),
        "matched_source_locale_count": len(matched),
        "source_missing_locales": [
            report["locale"] for report in locale_reports if not report["source_available"]
        ],
        "source_only_key_total": sum(report["source_only_count"] for report in matched),
        "local_only_key_total": sum(report["local_only_count"] for report in matched),
        "placeholder_name_mismatch_total": sum(
            len(report["placeholder_name_mismatch_keys"]) for report in matched
        ),
        "placeholder_type_mismatch_total": sum(
            len(report["placeholder_type_mismatch_keys"]) for report in matched
        ),
        "generated_accessor_missing_total": sum(
            report["source_generated_missing"] + report["local_generated_missing"]
            for report in matched
        ),
        "generated_accessor_extra_total": sum(
            report["source_generated_extra"] + report["local_generated_extra"]
            for report in matched
        ),
        "source_translation_fallback_total": sum(
            report["source_fallback_count"] for report in matched
        ),
        "local_translation_fallback_total": sum(
            report["local_fallback_count"] for report in matched
        ),
        "uncompiled_locale_key_total": sum(
            report["source_uncompiled_locale_key_count"]
            + report["local_uncompiled_locale_key_count"]
            for report in matched
        ),
        "base_api": audit_base_api(source_repo),
        "locale_summary_format": "locale source/local shared source-only/local-only changed-values brand-only other-value-keys placeholder-name-keys placeholder-type-keys generated-missing-source/local generated-extra-source/local source/local-fallbacks source/local-uncompiled-locale-keys",
        "locales": [
            "{} {} / {} {} {}/{} {} {} {} {} {} {}/{} {}/{} {}/{} {}/{}".format(
                report["locale"],
                report.get("source_message_count", "missing"),
                report.get("local_message_count", "missing"),
                report.get("shared_message_count", "missing"),
                report.get("source_only_count", "missing"),
                report.get("local_only_count", "missing"),
                report.get("shared_value_difference_count", "missing"),
                report.get("brand_only_value_difference_count", "missing"),
                "+".join(report.get("other_value_difference_keys", [])) or "-",
                "+".join(report.get("placeholder_name_mismatch_keys", [])) or "-",
                "+".join(report.get("placeholder_type_mismatch_keys", [])) or "-",
                report.get("source_generated_missing", "missing"),
                report.get("local_generated_missing", "missing"),
                report.get("source_generated_extra", "missing"),
                report.get("local_generated_extra", "missing"),
                report.get("source_fallback_count", "missing"),
                report.get("local_fallback_count", "missing"),
                report.get("source_uncompiled_locale_key_count", "missing"),
                report.get("local_uncompiled_locale_key_count", "missing"),
            )
            for report in locale_reports
        ],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    scope = parser.add_mutually_exclusive_group()
    scope.add_argument("--locale", help="ARB locale suffix (default: ar)")
    scope.add_argument("--all-locales", action="store_true", help="summarize every local app_*.arb")
    scope.add_argument("--base-api", action="store_true", help="audit the generated base API against English ARB")
    parser.add_argument("--source-repo", type=Path, default=DEFAULT_SOURCE_REPO)
    parser.add_argument("--show-keys", action="store_true", help="include exact source/local-only keys")
    parser.add_argument("--show-values", action="store_true", help="include changed shared message values")
    parser.add_argument(
        "--show-other-values",
        action="store_true",
        help="include changed shared values other than exact brand substitutions",
    )
    args = parser.parse_args()
    try:
        if args.all_locales:
            if args.show_keys or args.show_values or args.show_other_values:
                parser.error(
                    "--all-locales cannot be combined with --show-keys, --show-values, or --show-other-values"
                )
            report = audit_all_locales(args.source_repo.resolve())
        elif args.base_api:
            if args.show_values or args.show_other_values:
                parser.error("--base-api cannot be combined with --show-values or --show-other-values")
            report = audit_base_api(args.source_repo.resolve(), include_keys=args.show_keys)
        else:
            report = audit_locale(
                args.source_repo.resolve(),
                args.locale or "ar",
                include_keys=args.show_keys,
                include_values=args.show_values,
                include_other_values=args.show_other_values,
            )
    except (ArbLocaleAuditError, ledger.LedgerError, OSError) as error:
        parser.error(str(error))
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    print(json.dumps(report, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())