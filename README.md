# wooto/actions

Shared GitHub Actions building blocks for wooto repositories: composite actions
at the top level and reusable workflows in `.github/workflows`.

| Name | Kind | Purpose | Safe in release/deploy jobs |
| --- | --- | --- | --- |
| [`slack-notify`](slack-notify) | action | Send a workflow result to Slack | Yes |
| [`setup-bun`](setup-bun) | action | Install Bun and Node with mise | Yes with cache off (default) |
| [`setup-android`](setup-android) | action | Install Java and Android SDK tools | Yes with Gradle cache off (default) |
| [`setup-xcode`](setup-xcode) | action | Select Xcode and check the iOS SDKs | Yes |
| [`setup-mise`](setup-mise) | action | Install mise tools with the mise cache on | No |
| [`setup-sops`](setup-sops) | action | Install sops | Yes |
| [`setup-actionlint`](setup-actionlint) | action | Install actionlint | Yes |
| [`setup-go-cache`](setup-go-cache) | action | Cache Go modules and build outputs | No |
| [`workflow-lint`](.github/workflows/workflow-lint.yml) | reusable workflow | actionlint, zizmor and the workflow contract for the caller repository | Yes |
| [`workflow-contract`](workflow-contract) | action | Used by `workflow-lint` | Yes |

"Safe in release/deploy jobs" means a poisoned cache entry cannot change what
runs. `setup-sops` and `setup-actionlint` check a pinned sha256 after every
restore; the other caching
actions restore content as is, so keep them out of jobs that publish or deploy.
On wooto ARC runners `actions/cache` is served by an in-cluster cache server, so
restoring is faster than downloading.

## Usage

Reference the major tag. It moves to every release, so callers always run the
latest compatible version without editing their workflows.

```yaml
steps:
  - uses: wooto/actions/setup-mise@v2
    with:
      install_args: go node
  - uses: wooto/actions/setup-go-cache@v2
    with:
      go-sum: server/go.sum
  - uses: wooto/actions/setup-sops@v2
```

Other actions stay pinned to a full commit SHA. The workflow contract accepts a
tag only for `wooto/actions/...@vN`.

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
    uses: wooto/actions/.github/workflows/workflow-lint.yml@v2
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

Dependabot keeps the other actions current and proposes the next major
version of wooto/actions:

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

Each release is a semantic version (`v2.0.0`, `v2.1.0`, ...). The release script
moves the major tag (`v2`) to that commit; only admins can move it. A change
that removes or renames an input or breaks behaviour starts a new major tag,
which callers adopt through a Dependabot pull request.
See [CONTRIBUTING.md](CONTRIBUTING.md).
