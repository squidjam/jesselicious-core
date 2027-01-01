import subprocess
import tempfile
import unittest
from pathlib import Path

import gymmane_batch2_audit as audit


def make_contract(
    contract_id="B2-0001",
    *,
    scope="IN_SCOPE",
    audit_status="OPEN",
    disposition="",
    path_id="UP-0001",
    source_path="lib/models/example.dart",
    field_key="Example.value",
):
    row = {field: "" for field in audit.CONTRACT_FIELDS}
    row.update(
        {
            "contract_id": contract_id,
            "contract_name": f"{contract_id} fixture contract",
            "scope": scope,
            "scope_reason": "Fixture scope is explicit",
            "field_keys": field_key,
            "source_paths": source_path,
            "local_paths": source_path,
            "linked_path_ids": path_id,
            "audit_status": audit_status,
            "disposition": disposition,
            "later_action": "Review the contract with source and local evidence",
        }
    )
    if scope == "IN_SCOPE":
        for dimension in audit.EVIDENCE_DIMENSIONS:
            row[f"{dimension}_status"] = "OPEN"
    else:
        row["audit_status"] = "VERIFIED"
        row["disposition"] = "EXCLUDED"
        for dimension in audit.EVIDENCE_DIMENSIONS:
            row[f"{dimension}_status"] = "NOT_APPLICABLE"
            row[f"{dimension}_na_reason"] = "Fixture scope excludes this evidence dimension"
    return row


def make_complete_contract(contract_id="B2-0001", **kwargs):
    row = make_contract(
        contract_id,
        audit_status="VERIFIED",
        disposition="COMPATIBLE",
        **kwargs,
    )
    for dimension in audit.EVIDENCE_DIMENSIONS:
        row[f"{dimension}_status"] = "CHECKED"
        row[f"{dimension}_ref"] = f"test_gymmane_batch2_audit.py:{dimension}"
    return row


def make_ledger_row(path_id="UP-0001", source_path="lib/models/example.dart", local_status="P"):
    return {
        "id": path_id,
        "source_status": "M",
        "source_path": source_path,
        "local_exact_path": local_status,
        "disposition": "REFRESH*",
        "audit_status": "OPEN",
        "sync_status": "NOT STARTED",
    }


class Batch2AuditTests(unittest.TestCase):
    def setUp(self):
        self.ledger = {"UP-0001": make_ledger_row()}
        self.open_contract = make_contract()

    def validate(self, rows, ledger=None, required_initial_scopes=None):
        return audit.validate_register(
            rows,
            self.ledger if ledger is None else ledger,
            {} if required_initial_scopes is None else required_initial_scopes,
        )

    def test_repository_manifest_matches_live_path_ledger(self):
        rows = audit.read_contracts()
        ledger = audit.read_path_ledger()

        self.assertEqual(self.validate(rows, ledger, audit.REQUIRED_INITIAL_SCOPES), [])
        self.assertEqual(len(rows), 15)
        self.assertEqual(sum(row["scope"] == "IN_SCOPE" for row in rows), 10)

    def test_csv_reader_rejects_rows_with_missing_columns(self):
        with tempfile.TemporaryDirectory() as temporary_directory:
            csv_path = Path(temporary_directory) / "contracts.csv"
            csv_path.write_text(
                ",".join(audit.CONTRACT_FIELDS) + "\nB2-0001,short\n",
                encoding="utf-8",
            )

            with self.assertRaisesRegex(audit.AuditError, "wrong number of columns"):
                audit.read_contracts(csv_path)

    def test_rejects_duplicate_contract_ids(self):
        second = make_contract(
            "B2-0001",
            path_id="UP-0002",
            source_path="lib/models/second.dart",
            field_key="Second.value",
        )
        ledger = {
            "UP-0001": make_ledger_row(),
            "UP-0002": make_ledger_row("UP-0002", "lib/models/second.dart"),
        }

        issues = self.validate([self.open_contract, second], ledger)

        self.assertTrue(any("Duplicate contract ID" in issue for issue in issues))

    def test_rejects_non_sequential_contract_ids(self):
        row = make_contract("B2-0002")

        issues = self.validate([row])

        self.assertTrue(any("expected B2-0001" in issue for issue in issues))

    def test_requires_all_seeded_contracts_and_scope_fences(self):
        issues = audit.validate_register([self.open_contract], self.ledger)

        self.assertTrue(
            any("Missing seeded Batch 2 contract B2-0002" in issue for issue in issues)
        )

    def test_rejects_unknown_linked_up_id(self):
        row = make_contract(path_id="UP-9999")

        issues = self.validate([row])

        self.assertTrue(any("unknown linked path ID UP-9999" in issue for issue in issues))

    def test_rejects_malformed_linked_up_id(self):
        row = make_contract(path_id="UP-123")

        issues = self.validate([row])

        self.assertTrue(any("invalid linked path ID 'UP-123'" in issue for issue in issues))

    def test_rejects_candidate_path_not_accounted_by_linked_ids(self):
        row = make_contract(source_path="lib/models/not-in-ledger.dart")

        issues = self.validate([row])

        self.assertTrue(
            any("source path" in issue and "not represented" in issue for issue in issues)
        )

    def test_rejects_unsupported_audit_status_and_disposition(self):
        row = make_contract()
        row["audit_status"] = "IN_PROGRESS"
        row["disposition"] = "ASSUMED_COMPATIBLE"

        issues = self.validate([row])

        self.assertTrue(any("unsupported audit status" in issue for issue in issues))
        self.assertTrue(any("unsupported disposition" in issue for issue in issues))

    def test_verified_contract_requires_closed_evidence(self):
        row = make_contract(audit_status="VERIFIED", disposition="COMPATIBLE")

        issues = self.validate([row])

        self.assertTrue(
            any(
                "VERIFIED contract cannot have OPEN source_reader evidence" in issue
                for issue in issues
            )
        )

    def test_checked_evidence_requires_a_concrete_reference(self):
        row = make_contract()
        row["source_reader_status"] = "CHECKED"

        issues = self.validate([row])

        self.assertTrue(any("source_reader_ref is required" in issue for issue in issues))

    def test_not_applicable_evidence_requires_a_reason(self):
        row = make_contract()
        row["cache_status"] = "NOT_APPLICABLE"

        issues = self.validate([row])

        self.assertTrue(any("cache_na_reason is required" in issue for issue in issues))

    def test_exclusion_requires_explicit_scope_and_na_reasons(self):
        row = make_contract(scope="EXCLUDED_LATER_BATCH")
        self.assertEqual(self.validate([row]), [])

        row["sync_consumer_na_reason"] = ""
        issues = self.validate([row])

        self.assertTrue(any("sync_consumer_na_reason is required" in issue for issue in issues))

    def test_open_contract_reports_missing_evidence(self):
        gaps = audit.evidence_gaps([self.open_contract])

        self.assertIn("B2-0001: audit status is OPEN", gaps)
        self.assertIn("B2-0001: source_reader evidence is OPEN", gaps)

    def test_next_open_selection_is_stable_and_skips_closed_or_excluded_rows(self):
        rows = [
            self.open_contract,
            make_complete_contract(
                "B2-0002", path_id="UP-0002", source_path="lib/models/second.dart"
            ),
            make_contract("B2-0003", path_id="UP-0003", source_path="lib/models/third.dart"),
            make_contract(
                "B2-0004",
                scope="EXCLUDED_BATCH3",
                path_id="UP-0004",
                source_path="lib/models/fourth.dart",
            ),
        ]

        selected = [audit.next_open_contract(rows) for _ in range(5)]

        self.assertTrue(all(row["contract_id"] == "B2-0001" for row in selected))

    def test_rendered_status_is_reproducible_and_separates_scope_totals(self):
        rows = [
            self.open_contract,
            make_contract(
                "B2-0002",
                scope="EXCLUDED_BATCH1",
                path_id="UP-0002",
                source_path="lib/models/second.dart",
            ),
        ]

        first = audit.render_batch2_status(rows)
        second = audit.render_batch2_status(rows)

        self.assertEqual(first, second)
        self.assertIn("IN_SCOPE=1; EXCLUDED_BATCH1=1", first)
        self.assertIn("OPEN=1; VERIFIED=1", first)
        self.assertIn("`B2-0001`", first)

    def test_handoff_render_is_idempotent_and_preserves_existing_generated_regions(self):
        batch1_status = (
            "<!-- BEGIN GENERATED AUDIT STATUS -->\n"
            "- Batch 1 generated status is unchanged.\n"
            "<!-- END GENERATED AUDIT STATUS -->\n"
        )
        batch1_table = (
            "<!-- BEGIN GENERATED UPSTREAM PATH LEDGER -->\n"
            "| UP-0001 | existing Batch 1 table row |\n"
            "<!-- END GENERATED UPSTREAM PATH LEDGER -->\n"
        )
        original = "# Fixture handoff\n" + batch1_status + "\n" + batch1_table + "\nTail\n"
        rendered = audit.replace_batch2_status(original, [self.open_contract])

        self.assertEqual(audit.replace_batch2_status(rendered, [self.open_contract]), rendered)
        self.assertIn(batch1_status, rendered)
        self.assertIn(batch1_table, rendered)

        with tempfile.TemporaryDirectory() as temporary_directory:
            handoff_path = Path(temporary_directory) / "handoff.md"
            handoff_path.write_text(rendered, encoding="utf-8")
            self.assertTrue(audit.handoff_status_is_current(handoff_path, [self.open_contract]))
            stale = rendered.replace("Next open contract: `B2-0001`", "Next open contract: stale")
            handoff_path.write_text(stale, encoding="utf-8")
            self.assertFalse(audit.handoff_status_is_current(handoff_path, [self.open_contract]))

    def test_handoff_rejects_duplicate_or_misordered_markers(self):
        duplicate = (
            "<!-- BEGIN GENERATED BATCH 2 CONTRACT STATUS -->\n"
            "<!-- BEGIN GENERATED BATCH 2 CONTRACT STATUS -->\n"
            "<!-- END GENERATED BATCH 2 CONTRACT STATUS -->\n"
        )

        with self.assertRaisesRegex(
            audit.AuditError, "markers are missing, duplicated, or out of order"
        ):
            audit.replace_batch2_status(duplicate, [self.open_contract])

    def test_pinned_revision_check_reads_both_repository_heads(self):
        with tempfile.TemporaryDirectory() as temporary_directory:
            source_repo = Path(temporary_directory) / "source"
            local_repo = Path(temporary_directory) / "local"
            source_head = self.make_git_repo(source_repo)
            local_head = self.make_git_repo(local_repo)

            self.assertEqual(
                audit.validate_pinned_revisions(
                    source_repo, local_repo, source_head, local_head
                ),
                [],
            )
            mismatch = audit.validate_pinned_revisions(
                source_repo,
                local_repo,
                "0" * 40,
                local_head,
            )
            self.assertTrue(any("GymMane HEAD mismatch" in issue for issue in mismatch))

    def make_git_repo(self, repo_path):
        repo_path.mkdir()
        self.run_git(repo_path, "init", "--quiet")
        self.run_git(repo_path, "config", "user.email", "batch2-test@example.com")
        self.run_git(repo_path, "config", "user.name", "Batch 2 Test")
        (repo_path / "tracked.txt").write_text("fixture\n", encoding="utf-8")
        self.run_git(repo_path, "add", "tracked.txt")
        self.run_git(repo_path, "commit", "--quiet", "-m", "fixture")
        return audit.git_head(repo_path)

    def run_git(self, repo_path, *arguments):
        return subprocess.run(
            ["git", "-C", str(repo_path), *arguments],
            check=True,
            capture_output=True,
            text=True,
        )


if __name__ == "__main__":
    unittest.main()