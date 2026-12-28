from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from tools.quality.check_architecture import check
from tools.validation.check_json import read_config


class QualityFixtureTest(unittest.TestCase):
    def setUp(self):
        workspace = TemporaryDirectory()
        self.addCleanup(workspace.cleanup)
        self.root = Path(workspace.name)

    def write(self, path, source):
        file = self.root / path
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(source, encoding="utf-8")
        return file

    def test_existing_resource_and_one_way_dependency_pass(self):
        self.write("scripts/shared/value.gd", "class_name SharedValue\nextends RefCounted")
        self.write("scripts/core/game_manager.gd", "extends Node\nvar value: SharedValue")
        self.write("scenes/main/main.tscn", '[ext_resource path="res://scripts/core/game_manager.gd"]')
        self.write(".godot/Invalid.gd", "var BadName")
        self.assertEqual(list(check(self.root)), [])

    def test_names_and_size(self):
        self.write("scenes/main/main.gd", "var BadName\n" + "\n" * 50)
        self.write("scripts/core/wrong-name.gd", 'var name: String = "var IgnoredName"')
        findings = {(severity, rule) for _, _, severity, rule, _ in check(self.root)}
        self.assertEqual(findings, {
            ("error", "identifier-name"),
            ("error", "script-name"),
            ("warning", "script-size"),
        })

    def test_wrong_direction_and_cycle_with_script_class_and_paths(self):
        self.write("scripts/shared/value.gd", "class_name SharedValue\nvar core: CoreValue")
        self.write(
            "scripts/core/core_value.gd",
            'class_name CoreValue\nconst VALUE = preload("res://scripts/shared/value.gd")',
        )
        findings = {rule for _, _, _, rule, _ in check(self.root)}
        self.assertEqual(findings, {"dependency-direction", "dependency-cycle"})

    def test_scene_resource_reference_and_script_inheritance(self):
        self.write("scenes/main/main.tscn", '[ext_resource path="res://resources/themes/missing.tres"]')
        self.write("scenes/main/main.gd", 'extends "../shared/missing.gd"')
        targets = {message for _, _, _, rule, message in check(self.root) if rule == "missing-resource"}
        self.assertEqual(targets, {"resources/themes/missing.tres", "scenes/shared/missing.gd"})

    def test_valid_config_envelope(self):
        file = self.write("data/example.json", '{"schema_version":1,"example":{"number":"1e500"}}')
        self.assertEqual(read_config(file)["example"]["number"], "1e500")

    def test_invalid_config_envelopes(self):
        for malformed in (
            '{"schema_version":true,"example":{}}',
            '{"schema_version":2,"example":{}}',
            '{"schema_version":1,"example":{"value":1e999}}',
            '{"schema_version":1,"example":{"value":NaN}}',
            '{"schema_version":1,"example":{"id":"a","id":"b"}}',
            '{"schema_version":1}',
            '{"schema_version":1,',
        ):
            with self.subTest(malformed=malformed):
                file = self.write("data/example.json", malformed)
                with self.assertRaises(ValueError):
                    read_config(file)


if __name__ == "__main__":
    unittest.main()
