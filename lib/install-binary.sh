#!/usr/bin/env bash
# Shared by the setup-<tool> actions. They pass NAME, URL, SHA256 and
# ARCHIVE_PATH as environment variables.
set -euo pipefail
case "$NAME" in '' | */* | .*) echo "install-binary: invalid name '$NAME'" >&2; exit 1 ;; esac
[[ "$SHA256" =~ ^[0-9a-f]{64}$ ]] || { echo "install-binary: sha256 must be 64 lowercase hex digits" >&2; exit 1; }

dir="$HOME/.cache/wooto-binaries/$SHA256"
file="$dir/download"
mkdir -p "$dir"
if [ ! -s "$file" ]; then
  curl --fail --silent --show-error --location --retry 3 "$URL" --output "$file.tmp"
  mv "$file.tmp" "$file"
fi
echo "$SHA256  $file" | sha256sum -c

bin="$RUNNER_TEMP/wooto-bin"
mkdir -p "$bin"
if [ -n "$ARCHIVE_PATH" ]; then
  work="$(mktemp -d)"
  tar -xzf "$file" -C "$work" "$ARCHIVE_PATH"
  install -m 0755 "$work/$ARCHIVE_PATH" "$bin/$NAME"
  rm -rf "$work"
else
  install -m 0755 "$file" "$bin/$NAME"
fi
echo "$bin" >> "$GITHUB_PATH"
echo "install-binary: $NAME -> $bin/$NAME"
