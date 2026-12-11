import importlib.util
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[1] / "release.py"
SPEC = importlib.util.spec_from_file_location("release", SCRIPT)
release = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(release)


class ReleasePlanTests(unittest.TestCase):
    def test_first_release_starts_at_0_1_0(self):
        with tempfile.TemporaryDirectory() as directory:
            notes = Path(directory) / "notes.md"

            with patch.object(release, "git", side_effect=["commit-sha", "", ""]), \
                    patch.object(release, "output") as output, \
                    patch.object(release.subprocess, "check_output", return_value="release notes"):
                release.plan_release(notes)

            output.assert_called_once_with(released="true", tag="0.1.0", sha="commit-sha")

            self.assertEqual(notes.read_text(), "release notes")


if __name__ == "__main__":
    unittest.main()
