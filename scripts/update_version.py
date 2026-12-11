"""Update the Xcode version settings for a planned release."""

import argparse
import re
from pathlib import Path


SETTINGS = Path("PhotochemApp/Version.xcconfig")
VERSION = re.compile(r"(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("version")

    args = parser.parse_args()

    version = args.version.removeprefix("v")

    if not VERSION.fullmatch(version):
        parser.error("Expected a stable version.")

    content = SETTINGS.read_text(encoding="utf-8")

    marketing = re.findall(r"(?m)^MARKETING_VERSION = (.+)$", content)
    builds = re.findall(r"(?m)^CURRENT_PROJECT_VERSION = ([0-9]+)$", content)

    if len(marketing) != 1 or len(builds) != 1 or not VERSION.fullmatch(marketing[0]):
        raise SystemExit("Expected one valid marketing version and build number.")

    content = re.sub(r"(?m)^MARKETING_VERSION = .+$", f"MARKETING_VERSION = {version}", content)
    content = re.sub(r"(?m)^CURRENT_PROJECT_VERSION = [0-9]+$", f"CURRENT_PROJECT_VERSION = {int(builds[0]) + 1}", content)

    SETTINGS.write_text(content, encoding="utf-8")


if __name__ == "__main__":
    main()
