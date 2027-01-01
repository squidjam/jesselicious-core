import json
import unittest
from unittest import mock

import gymmane_arb_locale_audit as audit


class ArbLocaleAuditTests(unittest.TestCase):
    def test_compares_message_keys_values_and_placeholder_names(self):
        source = audit.parse_arb(
            json.dumps(
                {
                    "@@locale": "ar",
                    "greeting": "Hello {name}",
                    "@greeting": {"placeholders": {"name": {"type": "String"}}},
                    "sourceOnly": "Source",
                }
            ).encode(),
            "source",
        )
        local = audit.parse_arb(
            json.dumps(
                {
                    "@@locale": "ar",
                    "greeting": "مرحبا {name}",
                    "@greeting": {"placeholders": {"name": {"type": "String"}}},
                    "localOnly": "Local",
                }
            ).encode(),
            "local",
        )

        report = audit.compare_arb_documents(
            source, local, include_keys=True, include_values=True
        )

        self.assertEqual(report["source_message_count"], 2)
        self.assertEqual(report["local_message_count"], 2)
        self.assertEqual(report["shared_message_count"], 1)
        self.assertEqual(report["source_only_keys"], ["sourceOnly"])
        self.assertEqual(report["local_only_keys"], ["localOnly"])
        self.assertEqual(report["shared_value_difference_count"], 1)
        self.assertEqual(
            report["shared_value_differences"],
            [{"key": "greeting", "source": "Hello {name}", "local": "مرحبا {name}"}],
        )
        self.assertEqual(report["placeholder_name_mismatches"], [])
        self.assertEqual(report["placeholder_type_mismatches"], [])

    def test_reports_placeholder_name_mismatch(self):
        report = audit.compare_arb_documents(
            {"@@locale": "ar", "message": "Hello {name}"},
            {"@@locale": "ar", "message": "Hello {person}"},
        )

        self.assertEqual(
            report["placeholder_name_mismatches"],
            [{"key": "message", "source": ["name"], "local": ["person"]}],
        )

    def test_separates_brand_substitutions_from_other_copy_differences(self):
        report = audit.compare_arb_documents(
            {
                "@@locale": "en",
                "brand": "Welcome to GymMane",
                "scanner": "No barcode scanner",
            },
            {
                "@@locale": "en",
                "brand": "Welcome to Jesselicious",
                "scanner": "Optional barcode search",
            },
            include_other_values=True,
        )

        self.assertEqual(report["brand_only_value_difference_count"], 1)
        self.assertEqual(report["other_value_difference_keys"], ["scanner"])
        self.assertEqual(
            report["other_value_differences"],
            [{"key": "scanner", "source": "No barcode scanner", "local": "Optional barcode search"}],
        )

    def test_rejects_non_object_arb_json(self):
        with self.assertRaisesRegex(audit.ArbLocaleAuditError, "not a JSON object"):
            audit.parse_arb(b"[]", "fixture")

    def test_compares_generated_accessor_membership_to_arb_messages(self):
        document = {"@@locale": "en", "greeting": "Hello", "count": "{n}"}
        generated = b"""\
String get greeting => 'Hello';
String count(int n);
String get localeName => 'en';
"""

        report = audit.compare_generated_accessors(document, generated, "generated")

        self.assertEqual(report["arb_message_count"], 2)
        self.assertEqual(report["generated_accessor_count"], 2)
        self.assertEqual(report["missing_accessor_count"], 0)
        self.assertEqual(report["extra_accessor_count"], 0)

    def test_all_locale_summary_excludes_unavailable_sources_from_totals(self):
        with mock.patch.object(audit, "audit_locale") as audit_locale, mock.patch.object(
            audit, "audit_base_api", return_value={"source": {}, "local": {}}
        ):
            audit_locale.side_effect = [
                {
                    "locale": "ar",
                    "source_message_count": 2,
                    "local_message_count": 3,
                    "shared_message_count": 2,
                    "source_only_count": 0,
                    "local_only_count": 1,
                    "shared_value_difference_count": 1,
                    "brand_only_value_difference_count": 0,
                    "other_value_difference_keys": ["message"],
                    "placeholder_name_mismatches": [],
                    "placeholder_type_mismatches": [],
                    "generated_accessors": {
                        "source": {
                            "missing_accessor_count": 0,
                            "extra_accessor_count": 0,
                        },
                        "local": {
                            "missing_accessor_count": 0,
                            "extra_accessor_count": 0,
                        },
                    },
                    "translation_coverage": {
                        "source_fallback_count": 0,
                        "local_fallback_count": 1,
                        "source_uncompiled_locale_key_count": 0,
                        "local_uncompiled_locale_key_count": 0,
                    },
                },
                audit.ledger.LedgerError("source locale absent"),
            ]

            report = audit.audit_all_locales(
                audit.Path("source"),
                [audit.Path("app_ar.arb"), audit.Path("app_bn.arb")],
            )

        self.assertEqual(report["local_locale_count"], 2)
        self.assertEqual(report["matched_source_locale_count"], 1)
        self.assertEqual(report["source_missing_locales"], ["bn"])
        self.assertEqual(report["local_only_key_total"], 1)


if __name__ == "__main__":
    unittest.main()