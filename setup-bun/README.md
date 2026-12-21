# setup-bun

Pin `bun` and `node` in the caller's `mise.toml`. Run after checkout.

```yaml
- uses: wooto/actions/setup-bun@v2
  with:
    cache: true
- run: bun install --frozen-lockfile
```

CI can cache mise tools and the default Bun download directory. The download
cache needs a root `bun.lock` or `bun.lockb`. Leave `cache` off (the default)
in jobs that sign, publish or deploy.
