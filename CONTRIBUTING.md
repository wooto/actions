# Contributing

Every change here reaches the CI of all wooto repositories, so changes go
through a pull request reviewed by a code owner.

## Adding an action

1. Create a top-level directory named `setup-<thing>` (or a verb-object name
   when it is not a setup step) with `action.yml` and `README.md`.
2. Pin every `uses:` inside it to a full commit SHA with a version comment.
3. Pass inputs to shell steps through `env:`, never by expanding
   `${{ inputs.* }}` inside `run:`.
4. Put scripts next to `action.yml` and tests under `tests/<action>/`. Add the
   test or a smoke step to `.github/workflows/ci.yml`.
5. Add a row to the README table, including whether the action is safe in
   release and deploy jobs.

## Releasing

After merging, tag the merge commit on `main`:

```sh
gh release create vX.Y.Z --target <merge commit sha> --generate-notes
```

Bump the major version when an input is removed or renamed or behaviour changes
incompatibly; the minor version for new inputs or actions; the patch version
for fixes.

This repository is public. Its own CI runs on GitHub-hosted runners; do not
point it at the self-hosted ARC runners.
