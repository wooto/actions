# setup-go-cache

Restores and saves the Go module cache (keyed by `go-sum`) and the build cache
(also keyed by Go version, architecture and `key-suffix`). Run it after Go is
installed.

| Input | Default | Description |
| --- | --- | --- |
| `go-sum` | `go.sum` | File or newline-separated patterns that key both caches. |
| `key-suffix` | `""` | Extra build cache key part, for example a hash of native libraries cgo links. |

Outputs `modules-hit` and `build-hit`. Not for release or deploy jobs: restored
build outputs are not verified.
