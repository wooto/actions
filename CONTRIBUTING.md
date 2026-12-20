# Contributing

Every change here reaches the CI of all wooto repositories, so changes go
through a pull request reviewed by a code owner.

## Adding an action

1. Create a top-level directory named after its purpose (`setup-<tool>`,
   `setup-<lang>-cache`) with `action.yml` and `README.md`. To install a
   release binary, call `lib/install-binary.sh` with a pinned URL and sha256
   (see `setup-sops`).
2. Pin every `uses:` inside it to a full commit SHA with a version comment.
3. Pass inputs to shell steps through `env:`, never by expanding
   `${{ inputs.* }}` inside `run:`.
4. Put scripts next to `action.yml` and tests under `tests/<action>/`. Add the
   test or a smoke step to `.github/workflows/ci.yml`.
5. Add a row to the README table, including whether the action is safe in
   release and deploy jobs.

## Releasing

After merging, a repository admin publishes the release from `main`:

```sh
scripts/release.sh vX.Y.Z
```

It creates the release and moves the major tag (`vX`) to it, which every caller
picks up on its next run. Treat it like a deploy to all repositories. The
`protect-release-tags` ruleset lets only admins create, move or delete `v*`
tags; GitHub Actions cannot be exempted from a repository ruleset, so this runs
from an admin's machine rather than a workflow.

Callers that use `@v2` get the newest `v2.x.y` on their next run; callers
that use `@v2.0.1` stay on that release. GitHub does not resolve version
ranges: `v2` is a tag this script moves.

To roll back, point the major tag at the previous release:

```sh
gh api -X PATCH repos/wooto/actions/git/refs/tags/v2 -F force=true \
  -f sha="$(gh api repos/wooto/actions/commits/v2.0.1 --jq .sha)"
```

Bump the major version when an input is removed or renamed or behaviour changes
incompatibly; the minor version for new inputs or actions; the patch version
for fixes.

This repository is public. Its own CI runs on GitHub-hosted runners; do not
point it at the self-hosted ARC runners.
