# action-setup-cli

Installs the Sentry CLI for use in GitHub Actions workflows.

| Action version | Installs | Binary | Releases from |
| --- | --- | --- | --- |
| `v2` | Sentry CLI v4 | `sentry` | [`getsentry/toolkit`](https://github.com/getsentry/toolkit/releases) (`cli@` tags) |
| `v1` | Sentry CLI v3 | `sentry-cli` | [`getsentry/sentry-cli`](https://github.com/getsentry/sentry-cli/releases) |

`v1` stays on Sentry CLI v3. Moving to `v2` is a CLI upgrade: v4 renamed the
command to `sentry` and changed some commands and flags. See
[Migrating from v3](https://cli.sentry.dev/migrating-from-v3/).

## Usage

### `v2`: Sentry CLI v4

```yaml
- uses: getsentry/action-setup-cli@<pinned-sha> # v2
  with:
    version: '4.6.0'   # or omit for latest
- run: sentry --version
```

`version` also accepts the tag forms `v4.6.0` and `cli@4.6.0`. The `version`
output is the version that was installed.

From 4.2.0, the action also adds a `sentry-cli` command next to `sentry`
unless the runner already has one. It runs no v4 commands: it prints that
`sentry-cli` is now `sentry`, links the migration guide, and exits 1, so a
v3 script fails with a clear message instead of `command not found`.

### `v1`: Sentry CLI v3

```yaml
- uses: getsentry/action-setup-cli@<pinned-sha> # v1
  with:
    version: '3.6.2'   # or omit for latest
- run: sentry-cli --version
```

## Integrity

`v2` resolves the version through Sentry's release registry (`app:sentry`),
the same source as `https://cli.sentry.dev/install`. It downloads the gzipped
build for the runner and verifies its SHA-256 against the registry before
adding it to `PATH`. It runs no installer script.

`v1` verifies the release asset's sha256 against the `digest` GitHub
recorded for it via the Releases API.

## Platform support

`v2`: Linux (x64, arm64, glibc), macOS (x64, arm64), and Windows (x64,
arm64) through Git Bash. It needs `curl`, `jq`, and `gzip`, which
GitHub-hosted runners have. musl (Alpine) is not supported.

`v1`: Linux (x86_64, aarch64, armv7, i686) and macOS (universal).
