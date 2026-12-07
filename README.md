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

On Linux and macOS, the installer also adds a `sentry-cli` command unless
the runner already has one. It prints that `sentry-cli` is now `sentry`,
links the migration guide, and exits 1, so a v3 script fails with a clear
message instead of `command not found`.

### `v1`: Sentry CLI v3

```yaml
- uses: getsentry/action-setup-cli@<pinned-sha> # v1
  with:
    version: '3.6.2'   # or omit for latest
- run: sentry-cli --version
```

## Integrity

`v2` runs Sentry CLI's own installer, `install` (`install.ps1` on Windows),
the same scripts that `https://cli.sentry.dev/install` serves. The action
fetches them from the getsentry/toolkit tag pinned in `installer.properties`
and refuses to run a script whose SHA-256 doesn't match the pin, so a pinned
action commit pins every script it runs. The installer resolves the CLI
`version` through Sentry's release registry, downloads the zstd build (when
`zstd` is installed) or the gzip build, and verifies its SHA-256 before
installing it. The action leaves shell config and the user PATH alone and
adds the install directory to `PATH` through `GITHUB_PATH`.

The Update Dependencies workflow opens a PR when toolkit tags a new `cli@`
release. It bumps the tag in `installer.properties`, and
`scripts/pin-installer.sh` updates both hashes. To change the pin by hand,
edit `version` and run `sh scripts/pin-installer.sh`.

`v1` verifies the release asset's sha256 against the `digest` GitHub
recorded for it via the Releases API.

## Platform support

`v2`: whatever the CLI installer supports, which covers Linux, macOS, and
Windows runners. It needs `curl`, plus `pwsh` on Windows.

`v1`: Linux (x86_64, aarch64, armv7, i686) and macOS (universal).
