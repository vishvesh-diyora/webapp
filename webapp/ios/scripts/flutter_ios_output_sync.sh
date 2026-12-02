#!/bin/sh
# Xcode 16+ puts the app in build/ios/Debug-iphoneos; Flutter CLI expects build/ios/iphoneos.
set -e
APP_ROOT="${SRCROOT}/.."
BUILT_APP="${BUILT_PRODUCTS_DIR}/${WRAPPER_NAME}"
DEST_DIR="${APP_ROOT}/build/ios/iphoneos"
if [ -d "$BUILT_APP" ]; then
  mkdir -p "$DEST_DIR"
  rm -rf "${DEST_DIR}/${WRAPPER_NAME}"
  cp -R "$BUILT_APP" "${DEST_DIR}/"
fi