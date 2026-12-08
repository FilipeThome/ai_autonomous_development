"""Run: python3 .agents/skills/caveman/scripts/test_compact_text.py"""

from __future__ import annotations

import os
import subprocess
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from compact_text import compact_segment, compact_text


class CompactTextTests(unittest.TestCase):
    def test_full_rewrites_in_order_to(self) -> None:
        got = compact_segment("In order to deploy, run make.", "full")
        self.assertIn("to deploy", got)
        self.assertNotIn("In order to", got)

    def test_full_strips_basically(self) -> None:
        got = compact_segment("Basically, this is fine.", "full")
        self.assertNotIn("Basically", got)

    def test_lite_strips_closing_fluff(self) -> None:
        got = compact_segment("Done. I hope this helps.", "lite")
        self.assertNotIn("hope this helps", got.lower())

    def test_ultra_abbreviates(self) -> None:
        got = compact_segment("Update the application configuration.", "ultra")
        self.assertIn("app", got.lower())
        self.assertIn("config", got.lower())

    def test_fenced_block_untouched(self) -> None:
        src = "Basically outer.\n```\nActually inner.\n```\nTail."
        got = compact_text(src, "full")
        self.assertIn("Actually inner.", got)
        self.assertNotIn("Basically", got.split("```")[0])

    def test_unknown_level_raises(self) -> None:
        with self.assertRaises(ValueError):
            compact_segment("x", "nope")

    def test_savings_report_runs(self) -> None:
        script = os.path.join(os.path.dirname(__file__), "savings_report.py")
        proc = subprocess.run(
            [sys.executable, script],
            check=True,
            capture_output=True,
            text=True,
        )
        self.assertIn("level=lite", proc.stdout)
        self.assertIn("% fewer", proc.stdout)


if __name__ == "__main__":
    unittest.main()
