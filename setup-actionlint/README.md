# setup-actionlint

Installs [actionlint](https://github.com/rhysd/actionlint) v1.7.12 (linux amd64) on `PATH`. No inputs: the version and its
sha256 live in this action, and a new release of wooto/actions moves them.

```yaml
- uses: wooto/actions/setup-actionlint@v2
```

The download is cached by its checksum and checked again after every restore,
so it is safe in release and deploy jobs.
