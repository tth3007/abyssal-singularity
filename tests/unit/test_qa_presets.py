"""Packaging boundary for the optional GM extension. No export, SDK or signing needed."""

import configparser
from fnmatch import fnmatchcase
import hashlib
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[2]


class QaPresets(unittest.TestCase):
    def test_qa_only(self):
        config = configparser.ConfigParser(interpolation=None)
        config.read(ROOT / "export_presets.cfg")
        prod, qa = config["preset.0"], config["preset.1"]
        self.assertEqual(prod["name"], '"Android"')
        self.assertEqual(qa["name"], '"Android QA"')
        self.assertEqual(prod["custom_features"], '""')
        self.assertEqual(qa["custom_features"], '"abyssal_qa"')
        self.assertEqual(config["preset.0.options"], config["preset.1.options"])
        self.assertEqual(config["preset.1.options"]["package/unique_name"], '"org.abyssalsingularity.game"')
        workflow = (ROOT / ".github/workflows/android-debug.yml").read_text()
        self.assertIn('godot --headless --export-debug "Android QA"', workflow)
        for preset in (prod, qa):
            self.assertEqual(preset["export_filter"], '"all_resources"')
            excludes = preset["exclude_filter"].strip('"').split(",")
            self.assertIn("tests/*", excludes)
            self.assertIn("tools/*", excludes)
            for folder in ("scripts/core/qa", "scripts/features/qa/ui", "assets/ui/qa"):
                paths = [p.relative_to(ROOT).as_posix() for p in (ROOT / folder).iterdir() if p.suffix in (".gd", ".png")]
                self.assertTrue(paths)
                for path in paths:
                    self.assertEqual(any(fnmatchcase(path, pattern) for pattern in excludes), preset is prod, path)
        icon = ROOT / "assets/ui/qa/gm_tool_crystal.png"
        self.assertEqual(hashlib.sha256(icon.read_bytes()).hexdigest(),
                         "75949dd0ec99ad0d9a5c477ec9ae77cdd38bed42871cda233da0e7d59ec87cfd")
