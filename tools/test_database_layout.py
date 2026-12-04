import json
import unittest
from pathlib import Path

import build_wago_extra_details
import build_localized_spell_metadata
import update_wago_spells
import update_wowhead_abilities


ROOT = Path(__file__).resolve().parents[1]


class DatabaseLayoutTests(unittest.TestCase):
    def test_toc_files_exist(self):
        lines = (ROOT / "ForeverNPCAbilities.toc").read_text(encoding="utf-8-sig").splitlines()
        for line in lines:
            path = line.strip()
            if path and not path.startswith("#"):
                with self.subTest(path=path):
                    self.assertTrue((ROOT / path).is_file())

    def test_wowhead_generator_state_matches_runtime_file(self):
        state = update_wowhead_abilities.load_state(update_wowhead_abilities.DEFAULT_STATE)
        actual = update_wowhead_abilities.DEFAULT_LUA.read_text(encoding="utf-8")
        self.assertEqual(update_wowhead_abilities.render_lua(state), actual)

    def test_extra_details_source_matches_runtime_file(self):
        source = ROOT / "Database" / "sources" / "wago_extra_details.json"
        runtime = ROOT / "Database" / "runtime" / "wago_extra_details.lua"
        data = json.loads(source.read_text(encoding="utf-8"))
        records = {int(key): value for key, value in data["spells"].items()}
        self.assertEqual(build_wago_extra_details.render_lua(records), runtime.read_text(encoding="utf-8"))

    def test_wago_generator_input_paths_exist(self):
        for path in (update_wago_spells.DEFAULT_STATE, update_wago_spells.EXISTING_ENUS,
                     update_wago_spells.EXISTING_SCHOOLS):
            with self.subTest(path=path):
                self.assertTrue(path.is_file())

    def test_localized_metadata_matches_full_source(self):
        records = build_localized_spell_metadata.load_records(build_localized_spell_metadata.SOURCE)
        runtime = ROOT / "Database" / "runtime"
        self.assertEqual(build_localized_spell_metadata.render_locale(records, "en"),
                         (runtime / "EN_spell_metadata.lua").read_text(encoding="utf-8"))
        self.assertEqual(build_localized_spell_metadata.render_locale(records, "de"),
                         (runtime / "DE_spell_metadata.lua").read_text(encoding="utf-8"))
        self.assertEqual(build_localized_spell_metadata.render_details(records),
                         (runtime / "spell_details.lua").read_text(encoding="utf-8"))

    def test_additive_generator_does_not_target_full_metadata(self):
        self.assertNotEqual(update_wago_spells.DEFAULT_JSON, build_localized_spell_metadata.SOURCE)


if __name__ == "__main__":
    unittest.main()
