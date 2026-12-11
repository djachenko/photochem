import plistlib
import re
import sys
import zipfile

if len(sys.argv) != 3:
    sys.exit("Usage: validate_ipa.py IPA TAG")

ipa, tag = sys.argv[1:]

if not re.fullmatch(r"v?(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)", tag):
    sys.exit(f"Invalid stable tag: {tag}")

version = tag.removeprefix("v")

with zipfile.ZipFile(ipa) as archive:
    app_paths = {
        match.group()
        for name in archive.namelist()
        if (match := re.match(r"Payload/[^/]+\.app(?=/|$)", name))
    }

    if len(app_paths) != 1:
        sys.exit("Expected exactly one app in the IPA payload.")

    app_path = app_paths.pop()
    extension_path = f"{app_path}/PlugIns/PhotochemWidgetsExtension.appex/Info.plist"

    if extension_path not in archive.namelist():
        sys.exit("Missing Photochem Live Activity extension.")

    for path in (f"{app_path}/Info.plist", extension_path):
        info = plistlib.loads(archive.read(path))

        expected_id = ("siberia.djachenko.photochem.widgets" if path == extension_path
                       else "siberia.djachenko.photochem")
        if info.get("CFBundleIdentifier") != expected_id:
            sys.exit(f"{path} bundle identifier does not match {expected_id}.")

        if info.get("CFBundleShortVersionString") != version:
            sys.exit(f"{path} version does not match {tag}.")

        if info.get("CFBundleSupportedPlatforms") != ["iPhoneOS"]:
            sys.exit(f"{path} is not an iPhoneOS build.")

        if path != extension_path and info.get("NSSupportsLiveActivities") is not True:
            sys.exit("Live Activities are disabled in the app plist.")

        if path == extension_path:
            if info.get("NSExtension", {}).get("NSExtensionPointIdentifier") != "com.apple.widgetkit-extension":
                sys.exit("Expected a WidgetKit extension.")

        for key, value in info.items():
            if key.startswith("NS") and "UsageDescription" in key:
                if not isinstance(value, str) or not value.strip():
                    sys.exit(f"{path} contains an empty or invalid {key}.")

print(f"Validated {ipa} for {tag}.")
