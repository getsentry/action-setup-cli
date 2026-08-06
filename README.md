# action-setup-cli

Installs the Sentry CLI ([`getsentry/cli`](https://github.com/getsentry/cli)) for use in GitHub Actions workflows.

> This is the `v4` branch, which installs the new `getsentry/cli` tool
> (binary `sentry`). For the older `getsentry/sentry-cli` tool (binary
> `sentry-cli`), use `v1`.

## Usage

```yaml
- uses: getsentry/action-setup-cli@v4
  with:
    version: '0.41.0'   # or omit for latest
- run: sentry --version
```

## Integrity

Downloads the release asset for the runner's OS/arch and verifies its
sha256 against the `digest` GitHub recorded for that asset via the
Releases API, before adding it to `PATH`. Uses `gh` only — no `curl`.

## Platform support

Linux (x86_64, aarch64) and macOS (x64, arm64). No Windows yet.
