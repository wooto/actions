# wooto/actions

Shared GitHub Actions building blocks for wooto repositories: composite actions
at the top level and reusable workflows in `.github/workflows`.

| Name | Kind | Purpose | Safe in release/deploy jobs |
| --- | --- | --- | --- |
| [`setup-mise`](setup-mise) | action | Install mise tools with the mise cache on | No |
| [`setup-binary`](setup-binary) | action | Download a release binary, verify its sha256, cache it, put it on `PATH` | Yes |
| [`setup-go-cache`](setup-go-cache) | action | Cache Go modules and build outputs | No |
| [`workflow-lint`](.github/workflows/workflow-lint.yml) | reusable workflow | actionlint, zizmor and the workflow contract for the caller repository | Yes |
| [`workflow-contract`](workflow-contract) | action | Used by `workflow-lint` | Yes |

"Safe in release/deploy jobs" means a poisoned cache entry cannot change what
runs. `setup-binary` checks the sha256 after every restore; the other caching
actions restore content as is, so keep them out of jobs that publish or deploy.
On wooto ARC runners `actions/cache` is served by an in-cluster cache server, so
restoring is faster than downloading.

## Usage

Pin every reference to a full commit SHA with the release tag as a comment.
Dependabot reads the comment to propose updates.

```yaml
steps:
  - uses: wooto/actions/setup-mise@<sha> # v1.0.0
    with:
      install_args: go node
  - uses: wooto/actions/setup-go-cache@<sha> # v1.0.0
    with:
      go-sum: server/go.sum
  - uses: wooto/actions/setup-binary@<sha> # v1.0.0
    with:
      name: sops
      url: https://github.com/getsops/sops/releases/download/v3.13.3/sops-v3.13.3.linux.amd64
      sha256: e5bec3346a873ae91d871550f3e698c1aad962aff462a080e40f25fde17fef6b
```

Reusable workflow (job level):

```yaml
name: Shared workflow lint
on:
  pull_request:
    paths: [.github/workflows/**, .github/actions/**]
  push:
    branches: [main]
    paths: [.github/workflows/**, .github/actions/**]
permissions:
  contents: read
jobs:
  lint:
    uses: wooto/actions/.github/workflows/workflow-lint.yml@<sha> # v1.0.0
    with:
      runner: wooto-arc-linux-dind
```

The caller must declare `permissions: contents: read`. Do not use
`secrets: inherit`; the workflow needs no secrets. It reads
`.github/actionlint.yaml` when present; declare custom runner labels there:

```yaml
self-hosted-runner:
  labels:
    - wooto-*
```

Keep callers current with Dependabot:

```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: github-actions
    directory: /
    schedule:
      interval: weekly
    cooldown:
      default-days: 7
    groups:
      wooto-actions:
        patterns: ["wooto/actions*"]
```

## Versioning

One semantic version tag covers the whole repository (`v1.0.0`, `v1.1.0`, ...).
A change that breaks an input or behaviour bumps the major version. See
[CONTRIBUTING.md](CONTRIBUTING.md) for how to add or change an action.
