# wooto shared workflows

This repository provides reusable GitHub Actions checks for wooto repositories.

## Workflow lint

Add this caller workflow as `.github/workflows/workflow-lint.yml`:

```yaml
name: Shared workflow lint
on:
  pull_request:
    paths:
      - .github/workflows/**
      - .github/actions/**
  push:
    branches: [main]
    paths:
      - .github/workflows/**
      - .github/actions/**
permissions:
  contents: read
jobs:
  lint:
    uses: wooto/shared-workflows/.github/workflows/workflow-lint.yml@58879bbcc2f6c692ef799b03f40dd32ab987c0ad
```

The caller must declare `permissions: contents: read`. Do not use
`secrets: inherit`; this reusable workflow does not accept or need caller
secrets.

The reusable workflow checks the caller repository with actionlint, zizmor,
and the shared workflow contract. It automatically reads
`.github/actionlint.yaml` when that file exists. Repositories with custom
self-hosted runner labels should declare them as actionlint glob patterns:

```yaml
self-hosted-runner:
  labels:
    - wooto-*
```

Pin the reusable workflow and every direct external action reference to a
40-character commit SHA. Do not use branches or tags as action references.
Update the caller pin deliberately when adopting a newer shared workflow
commit.

## Set up mise

`.github/actions/setup-mise` installs mise tools with the mise cache on. wooto
ARC runners serve `actions/cache` from an in-cluster cache server, so restoring
Go, Node and other tools is faster than downloading them on every run.

```yaml
- uses: wooto/shared-workflows/.github/actions/setup-mise@<40-character commit SHA>
  with:
    install_args: go node
```

Set `cache: "false"` for tools whose installs live outside the mise data
directory (for example a uv-managed Python used by a pipx tool), because a
cache hit would restore them incomplete.

## Install binary

`.github/actions/install-binary` downloads a release binary, or a `.tar.gz`
holding one, checks its sha256, caches it under that checksum and puts it on
`PATH`. The checksum is checked after every cache restore too, so a cache entry
cannot change what runs; it is safe in deploy workflows.

```yaml
- uses: wooto/shared-workflows/.github/actions/install-binary@<40-character commit SHA>
  with:
    name: sops
    url: https://github.com/getsops/sops/releases/download/v3.13.3/sops-v3.13.3.linux.amd64
    sha256: e5bec3346a873ae91d871550f3e698c1aad962aff462a080e40f25fde17fef6b
```

Add `archive-path: <path in the archive>` for a `.tar.gz` download.

## Cache Go

`.github/actions/cache-go` restores and saves the Go module cache (keyed by
`go.sum`) and the build cache (also keyed by Go version, architecture and
`key-suffix`). Run it after Go is installed.

```yaml
- uses: wooto/shared-workflows/.github/actions/cache-go@<40-character commit SHA>
  with:
    go-sum: server/go.sum
```

Do not use it in release or deploy workflows: unlike `install-binary`, restored
build outputs are not verified.
