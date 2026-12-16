import plistlib
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
VALIDATOR = ROOT / 'scripts/validate_ipa.py'
APP_ID = 'siberia.djachenko.ios.Photochem'


class ValidateIPATests(unittest.TestCase):
    def validate(self, app_changes=None, widget_changes=None):
        build = next(
            line.split(' = ')[1] for line in
            (ROOT / 'PhotochemApp/Version.xcconfig').read_text().splitlines()
            if line.startswith('CURRENT_PROJECT_VERSION = ')
        )

        common = {
            'CFBundleShortVersionString': '0.2.0',
            'CFBundleVersion': build,
            'CFBundleSupportedPlatforms': ['iPhoneOS'],
        }

        app = {
            **common,
            'CFBundleIdentifier': APP_ID,
            'NSSupportsLiveActivities': True,
        }

        widget = {
            **common,
            'CFBundleIdentifier': f'{APP_ID}.widgets',
            'NSExtension': {
                'NSExtensionPointIdentifier': 'com.apple.widgetkit-extension',
            },
        }

        app.update(app_changes or {})
        widget.update(widget_changes or {})

        with tempfile.TemporaryDirectory() as directory:
            ipa = Path(directory) / 'app.ipa'

            with zipfile.ZipFile(ipa, 'w') as archive:
                archive.writestr(
                    'Payload/App.app/Info.plist',
                    plistlib.dumps(app),
                )
                archive.writestr(
                    'Payload/App.app/PlugIns/PhotochemWidgetsExtension.appex/Info.plist',
                    plistlib.dumps(widget),
                )

            return subprocess.run(
                [sys.executable, str(VALIDATOR), str(ipa), '0.2.0'],
                capture_output=True,
                text=True,
            )

        return None

    def test_accepts_matching_app_and_widget(self):
        result = self.validate()
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_rejects_invalid_app_and_widget_metadata(self):
        cases = [
            ({'CFBundleIdentifier': 'siberia.djachenko.photochem'}, {}, 'bundle identifier'),
            ({}, {'CFBundleIdentifier': 'siberia.djachenko.photochem.widgets'}, 'bundle identifier'),
            ({'CFBundleVersion': '999999'}, {}, 'build version'),
            ({}, {'CFBundleShortVersionString': '0.1.0'}, 'version'),
            ({}, {'CFBundleSupportedPlatforms': ['iPhoneSimulator']}, 'not an iPhoneOS build'),
            ({'NSSupportsLiveActivities': False}, {}, 'Live Activities are disabled'),
            ({}, {'NSExtension': {}}, 'WidgetKit extension'),
        ]

        for app_changes, widget_changes, message in cases:
            with self.subTest(app_changes=app_changes, widget_changes=widget_changes):
                result = self.validate(app_changes, widget_changes)

                self.assertNotEqual(result.returncode, 0)
                self.assertIn(message, result.stderr)


if __name__ == '__main__':
    unittest.main()
