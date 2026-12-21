# setup-android

Pin `java` in the caller's `mise.toml`. Run after checkout on Linux.
The Android setup step accepts SDK licenses and installs platform tools.
Override `cmdline-tools-version` to change the default build (12266719).

```yaml
- uses: wooto/actions/setup-android@v2
  with:
    gradle-cache: true
- run: ./gradlew assembleDebug
```

Only default branch pushes can write the Gradle cache. Leave `gradle-cache`
off (the default) in jobs that sign, publish or deploy.
