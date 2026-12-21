#!/usr/bin/env bash
set -euo pipefail

[[ "$RUNNER_OS" == macOS ]] || { echo "::error::Xcode requires macOS"; exit 1; }
if [[ -n "$VERSION" ]]; then
  [[ "$VERSION" =~ ^[0-9]+(\.[0-9]+){1,2}$ ]] || { echo "::error::Expected a numeric Xcode version"; exit 1; }
  candidate="/Applications/Xcode_${VERSION}.app/Contents/Developer"
  if [[ -d "$candidate" ]]; then
    export DEVELOPER_DIR="$candidate"
    # Only a numeric version can enter this fixed path.
    printf 'DEVELOPER_DIR=%s\n' "$candidate" >> "$GITHUB_ENV"
  fi
  xcodebuild -version | grep -Fx "Xcode $VERSION" || { echo "::error::Xcode $VERSION is unavailable"; exit 1; }
fi
xcrun --sdk iphoneos --show-sdk-version
xcrun --sdk iphonesimulator --show-sdk-version
