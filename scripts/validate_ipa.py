import plistlib
import re
import sys
import zipfile
from pathlib import Path

if len(sys.argv) != 3:
    sys.exit("Usage: validate_ipa.py IPA TAG")

ipa, tag = sys.argv[1:]

if not re.fullmatch(r"v?(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)", tag):
    sys.exit(f"Invalid stable tag: {tag}")

version = tag.removeprefix("v")
settings = (Path(__file__).resolve().parents[1] / "PhotochemApp/Version.xcconfig").read_text(encoding="utf-8")

builds = re.findall(r"(?m)^CURRENT_PROJECT_VERSION = ([0-9]+)$", settings)

if len(builds) != 1:
    sys.exit("Expected one build version in Version.xcconfig.")

expected_build = builds[0]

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

    app_info = plistlib.loads(archive.read(f"{app_path}/Info.plist"))
    build = app_info.get("CFBundleVersion")

    if not isinstance(build, str) or not build:
        sys.exit("App build version is missing.")

    if build != expected_build:
        sys.exit("App build version does not match Version.xcconfig.")

    for path in (f"{app_path}/Info.plist", extension_path):
        info = plistlib.loads(archive.read(path))

        if path == extension_path:
            expected_id = "siberia.djachenko.ios.Photochem.widgets"
        else:
            expected_id = "siberia.djachenko.ios.Photochem"

        if info.get("CFBundleIdentifier") != expected_id:
            sys.exit(f"{path} bundle identifier does not match {expected_id}.")

        if info.get("CFBundleShortVersionString") != version:
            sys.exit(f"{path} version does not match {tag}.")

        if info.get("CFBundleVersion") != build:
            sys.exit(f"{path} build version does not match the app.")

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
