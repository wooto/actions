# setup-binary

Downloads a release binary, or a `.tar.gz` holding one, checks its sha256,
caches the download under that checksum and puts the binary on `PATH`. The
checksum is checked after every cache restore too, so it is safe in release and
deploy jobs.

| Input | Required | Description |
| --- | --- | --- |
| `name` | yes | Command name to install. |
| `url` | yes | Download URL of the binary or archive. |
| `sha256` | yes | sha256 of the downloaded file. |
| `archive-path` | no | Path of the binary inside a `.tar.gz`. |

The binary goes to `$RUNNER_TEMP/wooto-bin`, which is added to `PATH` for the
following steps.
