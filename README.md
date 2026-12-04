# action-setup-cli

Installs `sentry-cli` for use in GitHub Actions workflows.

## Usage

```yaml
- uses: getsentry/action-setup-cli@<pinned-sha> # vX
  with:
    version: '3.6.2'   # or omit for latest
- run: sentry-cli --version
```

## Integrity

Downloads the release asset for the runner's OS/arch and verifies its
sha256 against the `digest` GitHub recorded for that asset via the
Releases API, before adding it to `PATH`. Uses `gh` only — no `curl`.

## Platform support

Linux (x86_64, aarch64, armv7, i686), macOS (universal), and Windows
MSYS2 (x86_64, aarch64, i686).
