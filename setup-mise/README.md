# setup-mise

Installs mise tools through [jdx/mise-action](https://github.com/jdx/mise-action)
with its cache on.

| Input | Default | Description |
| --- | --- | --- |
| `install_args` | `""` | Tools to install, for example `go node`. Empty installs every tool in the mise config. |
| `cache` | `"true"` | Restore and save the mise data directory. |

Set `cache: "false"` when a tool keeps files outside the mise data directory
(for example a uv-managed Python behind a pipx tool): a cache hit would restore
it incomplete. Not for release or deploy jobs.
