import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / 'update_version.py'


class UpdateVersionTests(unittest.TestCase):
    def test_updates_version_and_increments_build(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'PhotochemApp').mkdir()

            settings = root / 'PhotochemApp/Version.xcconfig'
            settings.write_text('MARKETING_VERSION = 0.2.0\nCURRENT_PROJECT_VERSION = 1\n')

            subprocess.run([sys.executable, str(SCRIPT), '0.3.0'], cwd=root, check=True)

            self.assertEqual(settings.read_text(), 'MARKETING_VERSION = 0.3.0\nCURRENT_PROJECT_VERSION = 2\n')

    def test_invalid_settings_are_left_unchanged(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'PhotochemApp').mkdir()

            settings = root / 'PhotochemApp/Version.xcconfig'

            original = 'MARKETING_VERSION = 0.2.0\nCURRENT_PROJECT_VERSION = invalid\n'
            settings.write_text(original)

            result = subprocess.run([sys.executable, str(SCRIPT), '0.3.0'], cwd=root, capture_output=True)

            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(settings.read_text(), original)


if __name__ == '__main__':
    unittest.main()
