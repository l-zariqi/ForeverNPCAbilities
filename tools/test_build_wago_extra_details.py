import csv
import json
import tempfile
import unittest
from pathlib import Path

from build_wago_extra_details import COOLDOWN_FIELDS, POWER_FIELDS, build_records, display_fields, load_targets, read_rows, render_lua


def row(fields, **changes):
    return {"ID": 1, **{field: 0 for field in fields}, **changes}


class ExtraDetailsTests(unittest.TestCase):
    def test_cooldown_excludes_global_and_other_difficulties(self):
        normal = row(COOLDOWN_FIELDS, RecoveryTime=1000, CategoryRecoveryTime=30000, StartRecoveryTime=1500)
        heroic = row(COOLDOWN_FIELDS, DifficultyID=1, RecoveryTime=90000)
        self.assertEqual(display_fields({"cooldowns": [normal, heroic]})[0], 30000)
        self.assertIsNone(display_fields({"cooldowns": [row(COOLDOWN_FIELDS, StartRecoveryTime=1500)]})[0])
        self.assertIsNone(display_fields({"cooldowns": [row(COOLDOWN_FIELDS, AuraSpellID=4, RecoveryTime=1000)]})[0])
        self.assertIsNone(display_fields({"cooldowns": [normal, normal]})[0])

    def test_only_simple_unambiguous_resource_costs_are_displayed(self):
        simple = row(POWER_FIELDS, ManaCost=85, PowerType=0)
        self.assertEqual(display_fields({"powers": [simple]})[1], (85, 0))
        for changed in ({"ManaCostPerLevel": 5}, {"PowerCostPct": 10}, {"PowerType": 1}, {"RequiredAuraSpellID": 5}):
            self.assertIsNone(display_fields({"powers": [{**simple, **changed}]})[1])
        self.assertIsNone(display_fields({"powers": [simple, simple]})[1])

    def test_filter_csv_and_preserve_raw_records(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "power.csv"
            with path.open("w", newline="", encoding="utf-8") as handle:
                writer = csv.DictWriter(handle, fieldnames=["SpellID", "ID", *POWER_FIELDS])
                writer.writeheader()
                writer.writerow({"SpellID": 1, **row(POWER_FIELDS, ManaCost=12)})
                writer.writerow({"SpellID": 2, **row(POWER_FIELDS, ManaCost=20)})
            records = build_records({1}, [], read_rows(path, POWER_FIELDS, {1}))
            self.assertEqual(records[1]["powers"][0]["ManaCost"], 12)
            self.assertNotIn(2, records)
            self.assertIn("[1] = { cost = 12, power_type = 0 }", render_lua(records))

    def test_incomplete_progress_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "progress.json"
            path.write_text(json.dumps({"1": {"id": 1, "status": "failed"}}), encoding="utf-8")
            with self.assertRaises(ValueError):
                load_targets(path)


if __name__ == "__main__":
    unittest.main()
