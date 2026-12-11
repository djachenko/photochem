#!/usr/bin/env bash
set -euo pipefail

udid=$(xcrun simctl list devices available -j | jq -er '[.devices[][] | select(.name | startswith("iPhone"))][0].udid')

xcodebuild test -workspace Photochem.xcworkspace -scheme Photochem \
  -destination "id=$udid" \
  -skipPackagePluginValidation -skipMacroValidation
