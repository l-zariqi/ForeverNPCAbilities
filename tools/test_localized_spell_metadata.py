import json
import subprocess
import sys
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from build_localized_spell_metadata import load_records, render_details, render_locale


class LocalizedSpellMetadataTests(unittest.TestCase):
    def test_locale_text_and_shared_fields_are_separate(self):
        records = {1: {"name": "Name", "description": "English",
                       "german_name": "Name DE", "german_description": "Deutsch",
                       "range": "5 yards ", "cast_time": "Instant",
                       "dispel_type": "Magic", "mechanic": None, "school": 4,
                       "build": "test"}}
        english = render_locale(records, "en")
        german = render_locale(records, "de")
        details = render_details(records)
        self.assertIn('description = "English"', english)
        self.assertNotIn("Deutsch", english)
        self.assertIn('description = "Deutsch"', german)
        self.assertNotIn("English", german)
        self.assertNotIn("range", english)
        self.assertNotIn("range", german)
        self.assertIn('range = "5 yards "', details)
        self.assertNotIn("Deutsch", details)

    def test_generating_one_locale_does_not_touch_other_outputs(self):
        with TemporaryDirectory() as directory:
            root = Path(directory)
            source = root / "source.json"
            source.write_text(json.dumps({"1": {
                "name": "English", "description": None, "german_name": "Deutsch",
                "german_description": None, "range": "5 yards ", "cast_time": "Instant",
                "dispel_type": None, "mechanic": None, "school": 4, "build": "test",
            }}), encoding="utf-8")
            for name in ("EN_spell_metadata.lua", "spell_details.lua"):
                (root / name).write_text("unchanged", encoding="utf-8")
            script = Path(__file__).with_name("build_localized_spell_metadata.py")
            result = subprocess.run([sys.executable, str(script), "--source", str(source),
                                     "--output", str(root), "--part", "de"],
                                    capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual((root / "EN_spell_metadata.lua").read_text(), "unchanged")
            self.assertEqual((root / "spell_details.lua").read_text(), "unchanged")
            self.assertIn("Deutsch", (root / "DE_spell_metadata.lua").read_text(encoding="utf-8"))

    def test_invalid_source_fails_before_generation(self):
        with TemporaryDirectory() as directory:
            path = Path(directory) / "source.json"
            path.write_text('{"1": {"name": "incomplete"}}', encoding="utf-8")
            with self.assertRaises(ValueError):
                load_records(path)


if __name__ == "__main__":
    unittest.main()
