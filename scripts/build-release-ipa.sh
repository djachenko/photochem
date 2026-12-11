#!/usr/bin/env bash
set -euo pipefail

output_dir=${1:?Missing output directory}
tag=${2:?Missing release version}

scripts/build-ipa.sh "$output_dir"
python3 scripts/validate_ipa.py "$output_dir/Photochem.ipa" "$tag"
python3 scripts/altstore_metadata.py "$output_dir/Photochem.ipa" "$output_dir/altstore.json" --entitlements scripts/altstore-entitlements.json
