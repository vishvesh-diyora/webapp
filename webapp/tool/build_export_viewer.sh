#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf assets/export_viewer
flutter build web \
  -t lib/export_viewer_main.dart \
  --release \
  --wasm \
  --dart-define=EXPORT_VIEWER=true \
  --base-href / \
  --no-wasm-dry-run \
  -O4 \
  -o assets/export_viewer
rm -f assets/export_viewer/assets/assets/export_viewer_bundle.zip
node "$(dirname "$0")/patch_export_index_html.js"
(
  cd assets/export_viewer
  zip -r ../export_viewer_bundle.zip . -x "*.DS_Store"
)
echo "Built assets/export_viewer/ and assets/export_viewer_bundle.zip"
