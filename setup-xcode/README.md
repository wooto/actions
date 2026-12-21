# setup-xcode

Select an installed Xcode on macOS using the job's `DEVELOPER_DIR`.
The runner's system selection is unchanged. The action checks both iOS SDKs.

```yaml
- uses: wooto/actions/setup-xcode@v2
  with:
    version: "26.6"
- run: xcodebuild -version
```

Omit `version` for the runner default. An exact version selects
`/Applications/Xcode_<version>.app` or a matching default installation.
