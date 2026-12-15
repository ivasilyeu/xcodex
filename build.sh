#!/bin/sh
set -eu
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
xcodebuild -quiet -destination platform=macOS,arch=arm64 -project XCodex.xcodeproj -scheme XCodex -configuration Debug -derivedDataPath .build build
