#!/usr/bin/env bash
# Publishes vX.Y.Z for the current origin/main and moves the major tag (vX) to
# it. Release tags are protected by the "protect-release-tags" ruleset, so only
# repository admins can run this.
#
#   scripts/release.sh v2.1.0
set -euo pipefail
tag=${1:-}
[[ "$tag" =~ ^v([0-9]+)\.[0-9]+\.[0-9]+$ ]] || { echo "usage: $0 vX.Y.Z" >&2; exit 2; }
major="v${BASH_REMATCH[1]}"
repo=wooto/actions

sha=$(gh api "repos/$repo/commits/main" --jq .sha)
gh release create "$tag" --repo "$repo" --target "$sha" --title "$tag" --generate-notes
if gh api "repos/$repo/git/ref/tags/$major" >/dev/null 2>&1; then
  gh api -X PATCH "repos/$repo/git/refs/tags/$major" -f sha="$sha" -F force=true >/dev/null
else
  gh api -X POST "repos/$repo/git/refs" -f ref="refs/tags/$major" -f sha="$sha" >/dev/null
fi
echo "$tag and $major -> $sha"
