#!/usr/bin/env bash
set -euo pipefail

output_dir=${1:?Usage: build-ipa.sh OUTPUT_DIR}
source_dir=$(cd "$(dirname "$0")/.." && pwd)

mkdir -p "$output_dir"

output_dir=$(cd "$output_dir" && pwd)
workspace="$source_dir/Photochem.xcworkspace"

build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT

# AltStore signs the archive with the recipient's Apple account.
version_setting=()
if [[ -n ${VERSION:-} ]]; then
  version_setting=("MARKETING_VERSION=$VERSION")
fi

xcodebuild archive \
  -workspace "$workspace" \
  -scheme Photochem \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$build_dir/Photochem.xcarchive" \
  -derivedDataPath "$build_dir/DerivedData" \
  -skipPackagePluginValidation -skipMacroValidation \
  ${version_setting[@]+"${version_setting[@]}"} \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO

apps=("$build_dir/Photochem.xcarchive/Products/Applications/"*.app)

if [[ ${#apps[@]} -ne 1 || ! -d ${apps[0]} ]]; then
  echo 'Expected exactly one app in the Xcode archive.' >&2
  exit 1
fi

mkdir "$build_dir/Payload"

ditto "${apps[0]}" "$build_dir/Payload/${apps[0]##*/}"
ditto -c -k --keepParent "$build_dir/Payload" "$build_dir/Photochem.ipa"

mv -f "$build_dir/Photochem.ipa" "$output_dir/Photochem.ipa"

echo "IPA: $output_dir/Photochem.ipa"
