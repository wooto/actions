#!/usr/bin/env bash
# Tests setup-binary/install.sh on Linux: first download, cached reuse and a
# tampered cache entry that must be rejected. Needs network access.
set -euo pipefail
script="$(cd "$(dirname "$0")/../../setup-binary" && pwd)/install.sh"
root="$(mktemp -d)"
trap 'rm -rf "$root"' EXIT

export HOME="$root/home" RUNNER_TEMP="$root/tmp" GITHUB_PATH="$root/path"
export NAME=actionlint ARCHIVE_PATH=actionlint
export SHA256=8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8
release=https://github.com/rhysd/actionlint/releases/download/v1.7.12/actionlint_1.7.12_linux_amd64.tar.gz

URL=$release bash "$script"
"$RUNNER_TEMP/wooto-bin/actionlint" -version | grep -q '^1.7.12'
grep -qx "$RUNNER_TEMP/wooto-bin" "$GITHUB_PATH"

# A cached download is used without touching the network.
rm -rf "$RUNNER_TEMP"
URL=https://example.invalid/ bash "$script"
test -x "$RUNNER_TEMP/wooto-bin/actionlint"

# A changed cache entry fails the checksum and installs nothing.
echo tampered > "$HOME/.cache/wooto-binaries/$SHA256/download"
rm -rf "$RUNNER_TEMP"
if URL=https://example.invalid/ bash "$script" 2>/dev/null; then
  echo "tampered download was installed" >&2
  exit 1
fi
test ! -e "$RUNNER_TEMP/wooto-bin/actionlint"

# Invalid inputs are rejected before any download.
if NAME=../x URL=$release bash "$script" 2>/dev/null; then echo "bad name accepted" >&2; exit 1; fi
if SHA256=abc URL=$release bash "$script" 2>/dev/null; then echo "bad sha256 accepted" >&2; exit 1; fi

echo "setup-binary tests passed"
