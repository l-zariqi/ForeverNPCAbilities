import unittest

from build_instance_npc_metadata import parse_instance_page, parse_page, render_lua


class InstanceNpcMetadataTests(unittest.TestCase):
    def test_page_extracts_model_level_range_and_classification(self):
        page = (
            'linksButton.dataset.displayId = 11609;'
            '$.extend(g_npcs[11318], {"id":11318,"minlevel":13,"maxlevel":15,"classification":1});'
        )
        self.assertEqual(parse_page(page, 11318), (11609, 13, 15, 1))

    def test_missing_optional_fields_are_not_invented(self):
        page = '$.extend(g_npcs[42], {"id":42});'
        self.assertEqual(parse_page(page, 42), (None, None, None, None))
        with self.assertRaises(ValueError):
            parse_page(page, 43)

    def test_render_preserves_missing_fields_and_orders_ids(self):
        result = render_lua({42: (None, None, None, 1), 3: (17, 12, 14, None)})
        self.assertLess(result.index("[3]"), result.index("[42]"))
        self.assertIn("[42] = {nil, nil, nil, 1}", result)

    def test_instance_page_supplies_level_and_rank_without_a_portrait(self):
        page = '[{"classification":1,"displayName":"Example","id":42,"minlevel":12,"maxlevel":14}]'
        self.assertEqual(parse_instance_page(page, 42), (None, 12, 14, 1))
        with self.assertRaises(ValueError):
            parse_instance_page(page, 43)


if __name__ == "__main__":
    unittest.main()
