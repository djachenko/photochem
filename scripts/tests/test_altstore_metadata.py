import plistlib
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from altstore_metadata import metadata


class MetadataTests(unittest.TestCase):
    def test_extracts_app_and_extension_privacy(self):
        with tempfile.TemporaryDirectory() as directory:
            ipa = Path(directory) / 'app.ipa'
            with zipfile.ZipFile(ipa, 'w') as archive:
                archive.writestr('Payload/App.app/Info.plist', plistlib.dumps({
                    'CFBundleIdentifier': 'example.app', 'CFBundleVersion': '3', 'MinimumOSVersion': '18.0'}))
                archive.writestr('Payload/App.app/PlugIns/Widget.appex/Info.plist', plistlib.dumps({
                    'NSCameraUsageDescription': 'Camera for the widget'}))
            result = metadata(ipa, ['example.entitlement'])
        self.assertEqual(result, {'bundleIdentifier': 'example.app', 'buildVersion': '3', 'minOSVersion': '18.0',
                                  'appPermissions': {'entitlements': ['example.entitlement'],
                                                     'privacy': {'NSCameraUsageDescription': 'Camera for the widget'}}})


if __name__ == '__main__':
    unittest.main()
