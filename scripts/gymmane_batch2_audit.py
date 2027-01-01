#!/usr/bin/env python3
"""Validate the isolated Batch 2 persisted-data contract register."""

from __future__ import annotations

import argparse
import csv
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path, PurePosixPath
from typing import Iterable, Mapping

import gymmane_sync_ledger as sync_ledger


ROOT = Path(__file__).resolve().parents[1]
CONTRACTS_PATH = ROOT / "scripts" / "gymmane_batch2_contracts.csv"
LEDGER_PATH = ROOT / "scripts" / "gymmane_sync_ledger.csv"
HANDOFF_PATH = ROOT / "gymmane_sync_handoff.md"
SOURCE_REPO_DEFAULT = sync_ledger.SOURCE_REPO_DEFAULT
PINNED_SOURCE_HEAD = sync_ledger.SOURCE_HEAD
PINNED_LOCAL_HEAD = sync_ledger.LOCAL_HEAD
BATCH2_STATUS_BEGIN = "<!-- BEGIN GENERATED BATCH 2 CONTRACT STATUS -->"
BATCH2_STATUS_END = "<!-- END GENERATED BATCH 2 CONTRACT STATUS -->"
BATCH2_STATUS_INSERT_AFTER = "<!-- END GENERATED AUDIT STATUS -->"

CONTRACT_FIELDS = (
    "contract_id",
    "contract_name",
    "scope",
    "scope_reason",
    "field_keys",
    "source_paths",
    "local_paths",
    "linked_path_ids",
    "audit_status",
    "disposition",
    "source_reader_status",
    "source_reader_ref",
    "source_reader_na_reason",
    "source_writer_status",
    "source_writer_ref",
    "source_writer_na_reason",
    "local_reader_status",
    "local_reader_ref",
    "local_reader_na_reason",
    "local_writer_status",
    "local_writer_ref",
    "local_writer_na_reason",
    "cache_status",
    "cache_ref",
    "cache_na_reason",
    "backup_import_export_status",
    "backup_import_export_ref",
    "backup_import_export_na_reason",
    "sync_consumer_status",
    "sync_consumer_ref",
    "sync_consumer_na_reason",
    "unresolved_questions",
    "later_action",
    "evidence_notes",
)
LEDGER_FIELDS = (
    "id",
    "source_status",
    "source_path",
    "local_exact_path",
    "disposition",
    "audit_status",
    "sync_status",
)
EVIDENCE_DIMENSIONS = (
    "source_reader",
    "source_writer",
    "local_reader",
    "local_writer",
    "cache",
    "backup_import_export",
    "sync_consumer",
)
EVIDENCE_STATUSES = {"OPEN", "CHECKED", "NOT_APPLICABLE"}
AUDIT_STATUSES = {"OPEN", "VERIFIED", "BLOCKED", "SUPERSEDED"}
DISPOSITIONS = {
    "COMPATIBLE",
    "LOCAL_OVERLAY",
    "LOSSY_ASYMMETRIC",
    "ADAPTER_OR_MIGRATION_REQUIRED",
    "EXCLUDED",
    "SUPERSEDED",
    "UNRESOLVED",
}
SCOPES = {
    "IN_SCOPE",
    "EXCLUDED_BATCH1",
    "EXCLUDED_BATCH3",
    "EXCLUDED_LATER_BATCH",
}
REQUIRED_INITIAL_SCOPES = {
    "B2-0001": "IN_SCOPE",
    "B2-0002": "IN_SCOPE",
    "B2-0003": "IN_SCOPE",
    "B2-0004": "IN_SCOPE",
    "B2-0005": "IN_SCOPE",
    "B2-0006": "IN_SCOPE",
    "B2-0007": "IN_SCOPE",
    "B2-0008": "IN_SCOPE",
    "B2-0009": "IN_SCOPE",
    "B2-0010": "IN_SCOPE",
    "B2-0011": "EXCLUDED_BATCH1",
    "B2-0012": "EXCLUDED_BATCH3",
    "B2-0013": "EXCLUDED_LATER_BATCH",
    "B2-0014": "EXCLUDED_LATER_BATCH",
    "B2-0015": "EXCLUDED_LATER_BATCH",
}
CONTRACT_ID = re.compile(r"B2-(\d{4})\Z")
PATH_ID = re.compile(r"UP-\d{4}\Z")


class AuditError(ValueError):
    """Raised when the register, references, or pinned revisions are invalid."""


def _read_csv(path: Path, expected_fields: tuple[str, ...], label: str) -> list[dict[str, str]]:
    if not path.is_file():
        raise AuditError(f"{label} CSV not found: {path}")

    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        if reader.fieldnames != list(expected_fields):
            expected = ",".join(expected_fields)
            raise AuditError(
                f"{label} CSV header must be exactly {expected}; got {reader.fieldnames}"
            )

        rows: list[dict[str, str]] = []
        for line_number, row in enumerate(reader, start=2):
            if None in row or any(value is None for value in row.values()):
                extra_columns = row.get(None, [])
                missing_columns = [key for key, value in row.items() if key is not None and value is None]
                details = []
                if extra_columns:
                    details.append(f"extra values: {extra_columns!r}")
                if missing_columns:
                    last_present = next(
                        (key for key, value in reversed(tuple(row.items())) if value is not None),
                        "<none>",
                    )
                    details.append(
                        f"missing values for: {missing_columns!r}; last populated column: {last_present}"
                    )
                raise AuditError(
                    f"{label} CSV row {line_number} has the wrong number of columns "
                    f"({'; '.join(details)})"
                )
            rows.append({key: value.strip() for key, value in row.items()})
    return rows


def read_contracts(path: Path = CONTRACTS_PATH) -> list[dict[str, str]]:
    return _read_csv(path, CONTRACT_FIELDS, "Batch 2 contract")


def read_path_ledger(path: Path = LEDGER_PATH) -> dict[str, dict[str, str]]:
    rows = _read_csv(path, LEDGER_FIELDS, "Upstream path ledger")
    by_id: dict[str, dict[str, str]] = {}
    for row in rows:
        path_id = row["id"]
        if not PATH_ID.fullmatch(path_id):
            raise AuditError(f"Invalid upstream path ID in ledger: {path_id!r}")
        if path_id in by_id:
            raise AuditError(f"Duplicate upstream path ID in ledger: {path_id}")
        if row["local_exact_path"] not in {"A", "P"}:
            raise AuditError(
                f"{path_id}: unsupported local path status {row['local_exact_path']!r}"
            )
        by_id[path_id] = row
    if not by_id:
        raise AuditError("Upstream path ledger is empty")
    return by_id


def _split_values(value: str) -> tuple[str, ...]:
    return tuple(part.strip() for part in value.split("|") if part.strip())


def _validate_relative_path(path: str, contract_id: str, kind: str, issues: list[str]) -> str:
    normalized = path.replace("\\", "/")
    candidate = PurePosixPath(normalized)
    if (
        not path
        or candidate.is_absolute()
        or ".." in candidate.parts
        or re.match(r"^[A-Za-z]:", normalized)
    ):
        issues.append(f"{contract_id}: invalid {kind} repository path {path!r}")
    return candidate.as_posix()


def _contract_path_values(
    row: Mapping[str, str], field: str, contract_id: str, issues: list[str]
) -> tuple[str, ...]:
    values = _split_values(row[field])
    if not values:
        issues.append(f"{contract_id}: {field} must name at least one path")
    normalized = tuple(
        _validate_relative_path(value, contract_id, field, issues) for value in values
    )
    if len(set(normalized)) != len(normalized):
        issues.append(f"{contract_id}: duplicate path in {field}")
    return normalized


def _check_evidence(row: Mapping[str, str], contract_id: str, issues: list[str]) -> None:
    for dimension in EVIDENCE_DIMENSIONS:
        status_field = f"{dimension}_status"
        reference_field = f"{dimension}_ref"
        reason_field = f"{dimension}_na_reason"
        status = row[status_field]
        reference = row[reference_field]
        reason = row[reason_field]

        if status not in EVIDENCE_STATUSES:
            issues.append(
                f"{contract_id}: {status_field} must be one of "
                f"{sorted(EVIDENCE_STATUSES)}; got {status!r}"
            )
        elif status == "CHECKED" and not reference:
            issues.append(f"{contract_id}: {reference_field} is required when {status_field}=CHECKED")
        elif status == "NOT_APPLICABLE" and not reason:
            issues.append(
                f"{contract_id}: {reason_field} is required when {status_field}=NOT_APPLICABLE"
            )
        elif status == "OPEN" and (reference or reason):
            issues.append(
                f"{contract_id}: {reference_field} and {reason_field} must be blank while open"
            )


def validate_register(
    rows: list[dict[str, str]],
    ledger: Mapping[str, Mapping[str, str]],
    required_initial_scopes: Mapping[str, str] = REQUIRED_INITIAL_SCOPES,
) -> list[str]:
    """Validate explicit scope, ordered IDs, evidence metadata, and UP path links."""
    issues: list[str] = []
    if not rows:
        return ["Batch 2 contract register is empty"]

    seen_ids: set[str] = set()
    seen_scopes: dict[str, str] = {}
    in_scope_field_keys: dict[str, str] = {}
    for index, row in enumerate(rows, start=1):
        contract_id = row["contract_id"]
        match = CONTRACT_ID.fullmatch(contract_id)
        if match is None:
            issues.append(f"Row {index + 1}: invalid contract ID {contract_id!r}")
        else:
            expected = f"B2-{index:04d}"
            if contract_id != expected:
                issues.append(
                    f"Contract IDs must be unique and sequential: row {index} is "
                    f"{contract_id}; expected {expected}"
                )
        if contract_id in seen_ids:
            issues.append(f"Duplicate contract ID: {contract_id}")
        seen_ids.add(contract_id)

        for field in ("contract_name", "scope_reason", "field_keys", "later_action"):
            if not row[field]:
                issues.append(f"{contract_id}: {field} is required")

        scope = row["scope"]
        seen_scopes[contract_id] = scope
        if scope not in SCOPES:
            issues.append(f"{contract_id}: unsupported scope {scope!r}")
        audit_status = row["audit_status"]
        if audit_status not in AUDIT_STATUSES:
            issues.append(f"{contract_id}: unsupported audit status {audit_status!r}")
        disposition = row["disposition"]
        if disposition and disposition not in DISPOSITIONS:
            issues.append(f"{contract_id}: unsupported disposition {disposition!r}")

        fields = _split_values(row["field_keys"])
        if not fields:
            issues.append(f"{contract_id}: field_keys must name at least one candidate field")
        if scope == "IN_SCOPE":
            if disposition == "EXCLUDED":
                issues.append(f"{contract_id}: an in-scope contract cannot have EXCLUDED disposition")
            for field in fields:
                previous = in_scope_field_keys.get(field)
                if previous is not None:
                    issues.append(
                        f"{contract_id}: candidate field {field!r} is already accounted for by {previous}"
                    )
                else:
                    in_scope_field_keys[field] = contract_id
        elif scope in SCOPES - {"IN_SCOPE"}:
            if audit_status != "VERIFIED" or disposition != "EXCLUDED":
                issues.append(
                    f"{contract_id}: excluded scope must be VERIFIED with EXCLUDED disposition"
                )

        if audit_status != "OPEN" and not disposition:
            issues.append(f"{contract_id}: non-open audit status requires a disposition")
        if audit_status == "VERIFIED" and row["unresolved_questions"]:
            issues.append(f"{contract_id}: VERIFIED contract cannot retain unresolved questions")
        if audit_status == "BLOCKED" and not row["unresolved_questions"]:
            issues.append(f"{contract_id}: BLOCKED contract requires an unresolved question or blocker")
        if audit_status == "SUPERSEDED" and disposition != "SUPERSEDED":
            issues.append(f"{contract_id}: SUPERSEDED status requires SUPERSEDED disposition")

        _check_evidence(row, contract_id, issues)
        if audit_status == "VERIFIED":
            for dimension in EVIDENCE_DIMENSIONS:
                if row[f"{dimension}_status"] == "OPEN":
                    issues.append(
                        f"{contract_id}: VERIFIED contract cannot have OPEN {dimension} evidence"
                    )

        linked_ids = _split_values(row["linked_path_ids"])
        if not linked_ids:
            issues.append(f"{contract_id}: linked_path_ids must not be empty")
        if len(set(linked_ids)) != len(linked_ids):
            issues.append(f"{contract_id}: duplicate UP path ID link")
        for path_id in linked_ids:
            if not PATH_ID.fullmatch(path_id):
                issues.append(f"{contract_id}: invalid linked path ID {path_id!r}")
            elif path_id not in ledger:
                issues.append(f"{contract_id}: unknown linked path ID {path_id}")

        source_paths = _contract_path_values(row, "source_paths", contract_id, issues)
        local_paths = _contract_path_values(row, "local_paths", contract_id, issues)
        linked_rows = [ledger[path_id] for path_id in linked_ids if path_id in ledger]
        source_members = {item["source_path"].replace("\\", "/") for item in linked_rows}
        local_members = {
            item["source_path"].replace("\\", "/")
            for item in linked_rows
            if item["local_exact_path"] == "P"
        }
        for path in source_paths:
            if path not in source_members:
                issues.append(
                    f"{contract_id}: source path {path!r} is not represented by its linked UP IDs"
                )
        for path in local_paths:
            if path not in local_members:
                issues.append(
                    f"{contract_id}: local path {path!r} has no exact local match among its linked UP IDs"
                )

    for contract_id, expected_scope in required_initial_scopes.items():
        actual_scope = seen_scopes.get(contract_id)
        if actual_scope is None:
            issues.append(f"Missing seeded Batch 2 contract {contract_id}")
        elif actual_scope != expected_scope:
            issues.append(
                f"{contract_id}: seeded scope must remain {expected_scope}; got {actual_scope}"
            )

    return issues


def evidence_gaps(rows: Iterable[Mapping[str, str]]) -> list[str]:
    gaps: list[str] = []
    for row in rows:
        if row["scope"] != "IN_SCOPE":
            continue
        contract_id = row["contract_id"]
        if row["audit_status"] in {"OPEN", "BLOCKED"}:
            gaps.append(f"{contract_id}: audit status is {row['audit_status']}")
        for dimension in EVIDENCE_DIMENSIONS:
            if row[f"{dimension}_status"] == "OPEN":
                gaps.append(f"{contract_id}: {dimension} evidence is OPEN")
    return gaps


def git_head(repo: Path) -> str:
    if not repo.is_dir():
        raise AuditError(f"Git repository not found: {repo}")
    result = subprocess.run(
        ["git", "-C", str(repo), "rev-parse", "HEAD"],
        check=False,
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        message = result.stderr.strip() or "git rev-parse failed"
        raise AuditError(f"Could not read Git HEAD for {repo}: {message}")
    return result.stdout.strip().lower()


def validate_pinned_revisions(
    source_repo: Path = SOURCE_REPO_DEFAULT,
    local_repo: Path = ROOT,
    expected_source_head: str = PINNED_SOURCE_HEAD,
    expected_local_head: str = PINNED_LOCAL_HEAD,
) -> list[str]:
    issues: list[str] = []
    for label, repo, expected in (
        ("GymMane", source_repo, expected_source_head),
        ("Jesselicious", local_repo, expected_local_head),
    ):
        try:
            actual = git_head(repo)
        except AuditError as error:
            issues.append(str(error))
            continue
        if actual != expected.lower():
            issues.append(
                f"{label} HEAD mismatch: expected {expected.lower()} but found {actual}"
            )
    return issues


def _add_input_arguments(parser: argparse.ArgumentParser) -> None:
    parser.add_argument("--contracts", type=Path, default=CONTRACTS_PATH)
    parser.add_argument("--ledger", type=Path, default=LEDGER_PATH)
    parser.add_argument("--source-repo", type=Path, default=SOURCE_REPO_DEFAULT)
    parser.add_argument("--local-repo", type=Path, default=ROOT)
    parser.add_argument("--expected-source-head", default=PINNED_SOURCE_HEAD)
    parser.add_argument("--expected-local-head", default=PINNED_LOCAL_HEAD)


def _load_and_validate(args: argparse.Namespace) -> tuple[list[dict[str, str]], dict[str, dict[str, str]]]:
    rows = read_contracts(args.contracts)
    ledger = read_path_ledger(args.ledger)
    issues = validate_register(rows, ledger)
    issues.extend(
        validate_pinned_revisions(
            args.source_repo,
            args.local_repo,
            args.expected_source_head,
            args.expected_local_head,
        )
    )
    if issues:
        raise AuditError("\n".join(issues))
    return rows, ledger


def _status_summary(rows: Iterable[Mapping[str, str]]) -> str:
    counts = Counter(row["audit_status"] for row in rows)
    return ", ".join(f"{status}={counts.get(status, 0)}" for status in sorted(AUDIT_STATUSES))


def next_open_contract(rows: Iterable[Mapping[str, str]]) -> Mapping[str, str] | None:
    return next(
        (row for row in rows if row["scope"] == "IN_SCOPE" and row["audit_status"] == "OPEN"),
        None,
    )


def render_batch2_status(rows: list[Mapping[str, str]], newline: str = "\n") -> str:
    audit_counts = Counter(row["audit_status"] for row in rows)
    scope_counts = Counter(row["scope"] for row in rows)
    status_summary = "; ".join(
        f"{status}={audit_counts.get(status, 0)}"
        for status in ("OPEN", "VERIFIED", "BLOCKED", "SUPERSEDED")
    )
    scope_summary = "; ".join(
        f"{scope}={scope_counts.get(scope, 0)}"
        for scope in ("IN_SCOPE", "EXCLUDED_BATCH1", "EXCLUDED_BATCH3", "EXCLUDED_LATER_BATCH")
    )
    next_contract = next_open_contract(rows)
    next_summary = (
        f"`{next_contract['contract_id']}` — {next_contract['contract_name']}"
        if next_contract is not None
        else "none"
    )
    return newline.join(
        (
            BATCH2_STATUS_BEGIN,
            "### Batch 2 persisted-data contract status",
            f"- Contract inventory: {len(rows)} total; {scope_summary}.",
            f"- Audit status: {status_summary}.",
            f"- Next open contract: {next_summary}.",
            "- VERIFIED means the audit decision is evidence-complete; it does not mean implemented or runtime/device-validated.",
            BATCH2_STATUS_END,
        )
    )


def replace_batch2_status(content: str, rows: list[Mapping[str, str]]) -> str:
    newline = "\r\n" if "\r\n" in content else "\n"
    lines = content.splitlines(keepends=True)
    begins = [index for index, line in enumerate(lines) if line.strip() == BATCH2_STATUS_BEGIN]
    ends = [index for index, line in enumerate(lines) if line.strip() == BATCH2_STATUS_END]
    if begins or ends:
        if len(begins) != 1 or len(ends) != 1 or begins[0] >= ends[0]:
            raise AuditError("Batch 2 generated status markers are missing, duplicated, or out of order")
        start, end = begins[0], ends[0]
        if start > 0 and lines[start - 1].strip():
            lines.insert(start, newline)
            start += 1
            end += 1
        status_lines = [
            f"{line}{newline}" for line in render_batch2_status(rows).splitlines()
        ]
        lines[start : end + 1] = status_lines
        return "".join(lines)

    anchors = [index for index, line in enumerate(lines) if line.strip() == BATCH2_STATUS_INSERT_AFTER]
    if len(anchors) != 1:
        raise AuditError("Expected exactly one Batch 2 status insertion anchor in the handoff")
    anchor = anchors[0]
    if not lines[anchor].endswith(("\n", "\r")):
        lines[anchor] += newline
    lines[anchor + 1 : anchor + 1] = [
        newline,
        newline.join(render_batch2_status(rows).splitlines()) + newline,
    ]
    return "".join(lines)


def read_handoff(path: Path = HANDOFF_PATH) -> str:
    try:
        return path.read_bytes().decode("utf-8")
    except (OSError, UnicodeDecodeError) as error:
        raise AuditError(f"Could not read handoff {path}: {error}") from error


def write_handoff(path: Path, content: str) -> None:
    try:
        path.write_bytes(content.encode("utf-8"))
    except OSError as error:
        raise AuditError(f"Could not write handoff {path}: {error}") from error


def handoff_status_is_current(path: Path, rows: list[Mapping[str, str]]) -> bool:
    current = read_handoff(path)
    return replace_batch2_status(current, rows) == current


def run_check(args: argparse.Namespace) -> int:
    rows, _ = _load_and_validate(args)
    print(f"Batch 2 register structure and pinned revisions are valid ({_status_summary(rows)}).")
    handoff_current = handoff_status_is_current(args.handoff, rows)
    if handoff_current:
        print("Batch 2 generated handoff status is current.")
    else:
        print("Batch 2 generated handoff status is stale; run the 'render' command.")
    gaps = evidence_gaps(rows)
    if gaps:
        print("Batch 2 audit is incomplete:")
        for gap in gaps:
            print(f"- {gap}")
    if gaps or not handoff_current:
        return 1
    print("All in-scope Batch 2 contracts are evidence-complete.")
    return 0


def run_render(args: argparse.Namespace) -> int:
    rows, _ = _load_and_validate(args)
    current = read_handoff(args.handoff)
    rendered = replace_batch2_status(current, rows)
    if rendered != current:
        write_handoff(args.handoff, rendered)
    print(f"Rendered Batch 2 status to {args.handoff}")
    return 0


def run_next(args: argparse.Namespace) -> int:
    rows, _ = _load_and_validate(args)
    next_contract = next_open_contract(rows)
    if next_contract is None:
        print("No OPEN in-scope Batch 2 contract remains.")
        return 0
    print(f"{next_contract['contract_id']}: {next_contract['contract_name']}")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    check_parser = commands.add_parser("check", help="validate the register and report evidence gaps")
    _add_input_arguments(check_parser)
    check_parser.add_argument("--handoff", type=Path, default=HANDOFF_PATH)
    render_parser = commands.add_parser("render", help="render only the Batch 2 status region in the handoff")
    _add_input_arguments(render_parser)
    render_parser.add_argument("--handoff", type=Path, default=HANDOFF_PATH)
    next_parser = commands.add_parser("next", help="show the earliest open in-scope contract")
    _add_input_arguments(next_parser)
    args = parser.parse_args(argv)

    try:
        if args.command == "check":
            return run_check(args)
        if args.command == "render":
            return run_render(args)
        return run_next(args)
    except AuditError as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())