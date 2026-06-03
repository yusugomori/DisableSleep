#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="DisableSleep"
BUILD_DIR="build"
APP_BUNDLE="${BUILD_DIR}/${APP_NAME}.app"
BIN_DIR="${APP_BUNDLE}/Contents/MacOS"
RES_DIR="${APP_BUNDLE}/Contents/Resources"

rm -rf "${BUILD_DIR}"
mkdir -p "${BIN_DIR}" "${RES_DIR}"

swiftc \
    -O \
    -parse-as-library \
    -target arm64-apple-macos13.0 \
    -framework SwiftUI \
    -framework AppKit \
    -o "${BIN_DIR}/${APP_NAME}" \
    Sources/App.swift

cp Info.plist "${APP_BUNDLE}/Contents/Info.plist"

codesign --force --deep --sign - "${APP_BUNDLE}"

echo ""
echo "Built: ${APP_BUNDLE}"
echo "Run:   open ${APP_BUNDLE}"
echo "Install (optional): cp -R ${APP_BUNDLE} /Applications/"
