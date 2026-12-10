import unittest

from build_wago_descriptions import description_from_row, render_lua, resolve_description, unique_index


class DescriptionTests(unittest.TestCase):
    def setUp(self):
        self.misc = {1: {"DurationIndex": "2"}}
        self.durations = {2: {"Duration": "30000", "DurationPerLevel": "0",
                              "DurationPerResource": "0", "MaxDuration": "30000"}}
        self.effects = {(1, 0): {"EffectAuraPeriod": "1500"}}

    def resolve(self, text, language="en"):
        return resolve_description(text, language, self.misc, self.durations, self.effects, 1)

    def test_literal_and_fixed_duration_interval(self):
        self.assertEqual(self.resolve("Literal text."), "Literal text.")
        self.assertEqual(self.resolve("Every $t1 sec. for $d."), "Every 1.5 sec. for 30 seconds.")
        self.assertEqual(self.resolve("Alle $t1 Sek. für $d.", "de"), "Alle 1,5 Sek. für 30 Sek.")

    def test_unresolved_tokens_and_dynamic_duration_are_not_displayed(self):
        for value in ("Damage $s1 for $d.", "Every $t1s.", "Spell $123d.", "Value ${$m1}."):
            self.assertIsNone(self.resolve(value))
        self.durations[2]["DurationPerLevel"] = "1000"
        self.assertIsNone(self.resolve("Lasts $d."))
        self.durations[2]["DurationPerLevel"] = "0"
        self.durations[2]["MaxDuration"] = "60000"
        self.assertIsNone(self.resolve("Lasts $d."))

    def test_missing_and_duplicate_rows_are_not_guessed(self):
        rows = [{"id": 2}, {"id": 2}, {"id": 3}]
        with self.assertRaisesRegex(ValueError, "duplicate Wago record"):
            unique_index(rows, lambda row: row["id"])
        self.effects.clear()
        self.assertIsNone(self.resolve("Every $t1 sec."))
        self.misc.clear()
        self.assertIsNone(self.resolve("For $d."))

    def test_output_escapes_text(self):
        lua = render_lua({1: {"en": 'A "quote"\nnext line', "de": "Deutsch"}}, "en")
        self.assertIn(r'[1] = "A \"quote\"\nnext line"', lua)
        self.assertNotIn("Deutsch", lua)
        german = render_lua({1: {"en": "English", "de": "Deutsch"}}, "de")
        self.assertIn('[1] = "Deutsch"', german)
        self.assertNotIn("English", german)

    def test_aura_fallback_and_fixed_stat_reduction(self):
        row = {"Description_lang": "", "AuraDescription_lang": "Every $t1 sec."}
        self.assertEqual(description_from_row(row, "en", self.misc, self.durations, self.effects, 1),
                         "Every 1.5 sec.")
        row["Description_lang"] = "Regular description."
        self.assertEqual(description_from_row(row, "en", self.misc, self.durations, self.effects, 1),
                         "Regular description.")
        row["Description_lang"] = "Damage $s1."
        self.assertIsNone(description_from_row(row, "en", self.misc, self.durations, self.effects, 1))
        self.effects[(1, 0)] = {
            "Effect": "6", "EffectAura": "137", "EffectBasePointsF": "-20",
            "EffectRealPointsPerLevel": "0", "EffectPointsPerResource": "0",
            "BonusCoefficientFromAP": "0", "Coefficient": "0", "Variance": "0",
            "ResourceCoefficient": "0", "ScalingClass": "0",
        }
        self.assertEqual(self.resolve("Intellect reduced by $s1%."), "Intellect reduced by 20%.")
        for field in ("EffectRealPointsPerLevel", "EffectPointsPerResource",
                      "BonusCoefficientFromAP", "Coefficient", "Variance", "ResourceCoefficient", "ScalingClass"):
            self.effects[(1, 0)][field] = "1"
            self.assertIsNone(self.resolve("Intellect reduced by $s1%."))
            self.effects[(1, 0)][field] = "0"
        self.effects[(1, 0)]["EffectAura"] = "3"
        self.assertIsNone(self.resolve("Intellect reduced by $s1%."))

    def test_burning_tar_omits_potentially_scaling_damage(self):
        effects = {(14797, 0): {"Effect": "6", "EffectAura": "3", "EffectAuraPeriod": "3000"}}
        row = {"Description_lang": "", "AuraDescription_lang": "$s1 Fire damage inflicted every $t1 sec."}
        self.assertEqual(description_from_row(row, "en", {}, {}, effects, 14797),
                         "Fire damage inflicted every 3 sec.")
        row["AuraDescription_lang"] = "Alle $t1 Sek. $s1 Punkt(e) Feuerschaden zugefügt."
        self.assertEqual(description_from_row(row, "de", {}, {}, effects, 14797),
                         "Alle 3 Sek. Feuerschaden zugefügt.")
        effects[(14797, 0)]["EffectAuraPeriod"] = "0"
        self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 14797))
        effects[(14797, 0)]["EffectAuraPeriod"] = "3000"
        effects[(14797, 0)]["EffectAura"] = "1"
        self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 14797))
        self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 1))

    def test_lightning_shield_omits_unknown_damage_and_charges(self):
        effects = {(23552, 0): {"Effect": "6", "EffectAura": "42", "EffectTriggerSpell": "26545"}}
        row = {"Description_lang": "", "AuraDescription_lang":
               "Causes $s1 Nature damage to attacker on hit.  $n charges."}
        self.assertEqual(description_from_row(row, "en", {}, {}, effects, 23552),
                         "Causes Nature damage to attacker on hit.")
        row["AuraDescription_lang"] = (
            "Verursacht beim Angreifer bei einem Treffer $s1 Naturschaden. $n Aufladungen."
        )
        self.assertEqual(description_from_row(row, "de", {}, {}, effects, 23552),
                         "Verursacht beim Angreifer bei einem Treffer Naturschaden.")
        effects[(23552, 0)]["EffectTriggerSpell"] = "1"
        self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 23552))
        effects[(23552, 0)]["EffectTriggerSpell"] = "26545"
        row["AuraDescription_lang"] += " Extra effect."
        self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 23552))
        self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 1))

    def test_soot_covering_checks_template_effect_and_fixed_value(self):
        effect = {"Effect": "6", "EffectAura": "319", "EffectBasePointsF": "-50",
                  "EffectRealPointsPerLevel": "0", "EffectPointsPerResource": "0",
                  "EffectBonusCoefficient": "0", "BonusCoefficientFromAP": "0",
                  "Coefficient": "0", "Variance": "0", "ResourceCoefficient": "0",
                  "ScalingClass": "0"}
        effects = {(7998, 0): effect}
        row = {"Description_lang": "", "AuraDescription_lang": "Time between attacks increased by $s1%."}
        self.assertEqual(description_from_row(row, "en", {}, {}, effects, 7998),
                         "Time between attacks increased by 50%.")
        row["AuraDescription_lang"] = "Zeit zwischen Angriffen um $s1% erhöht."
        self.assertEqual(description_from_row(row, "de", {}, {}, effects, 7998),
                         "Zeit zwischen Angriffen um 50% erhöht.")
        for field, value in (("Effect", "1"), ("EffectAura", "1"), ("EffectBasePointsF", "-40"),
                             ("EffectRealPointsPerLevel", "1"), ("EffectBonusCoefficient", "1")):
            original = effect[field]
            effect[field] = value
            self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 7998))
            effect[field] = original
        row["AuraDescription_lang"] += " Extra effect."
        self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 7998))
        self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 1))

    def test_chilled_uses_fixed_percentages_for_known_template(self):
        row = {
            "Description_lang": "",
            "AuraDescription_lang": (
                "Time between attacks increased by $s1%.\r\n"
                "Movement speed reduced by $s2%."
            ),
        }
        self.assertEqual(
            description_from_row(row, "en", {}, {}, {}, 15850),
            "Time between attacks increased by 25%.\nMovement speed reduced by 30%.",
        )
        row["AuraDescription_lang"] = (
            "Zeit zwischen Angriffen um $s1% erhöht.\r\n"
            "Bewegungstempo um $s2% verlangsamt."
        )
        self.assertEqual(
            description_from_row(row, "de", {}, {}, {}, 15850),
            "Zeit zwischen Angriffen um 25% erhöht.\nBewegungstempo um 30% verlangsamt.",
        )
        row["AuraDescription_lang"] += " Extra effect."
        self.assertIsNone(description_from_row(row, "de", {}, {}, {}, 15850))

    def test_enrage_omits_scaling_damage_and_checks_attack_speed(self):
        effects = {
            (8599, 0): {"Effect": "6", "EffectAura": "13"},
            (8599, 1): {"Effect": "6", "EffectAura": "319", "EffectBasePointsF": "30",
                        "EffectRealPointsPerLevel": "0", "EffectPointsPerResource": "0",
                        "EffectBonusCoefficient": "0", "BonusCoefficientFromAP": "0",
                        "Coefficient": "0", "Variance": "0", "ResourceCoefficient": "0",
                        "ScalingClass": "0"},
        }
        row = {"Description_lang": "", "AuraDescription_lang":
               "Physical damage dealt is increased by $s1.\r\nAttack speed increased by $s2%."}
        self.assertEqual(description_from_row(row, "en", {}, {}, effects, 8599),
                         "Physical damage dealt is increased.\nAttack speed increased by 30%.")
        row["AuraDescription_lang"] = (
            "Verursachter körperlicher Schaden um $s1 Punkt(e) erhöht.\r\n"
            "Angriffstempo um $s2% erhöht."
        )
        self.assertEqual(description_from_row(row, "de", {}, {}, effects, 8599),
                         "Verursachter körperlicher Schaden erhöht.\nAngriffstempo um 30% erhöht.")
        for field in ("EffectRealPointsPerLevel", "EffectBonusCoefficient", "Variance"):
            effects[(8599, 1)][field] = "1"
            self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 8599))
            effects[(8599, 1)][field] = "0"
        effects[(8599, 1)]["EffectAura"] = "1"
        self.assertIsNone(description_from_row(row, "de", {}, {}, effects, 8599))


if __name__ == "__main__":
    unittest.main()
