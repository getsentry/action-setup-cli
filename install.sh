#!/bin/sh
# Installs Sentry CLI v4 (`sentry`) for this runner and adds it to PATH.
#
# Sentry's release registry (app:sentry) resolves the version and gives the
# download URL and SHA-256 of each build. https://cli.sentry.dev/install uses
# the same registry. It lists only CLI releases, so "latest" never picks
# another getsentry/toolkit release, such as wizard@.
#
# Inputs (env): INPUT_VERSION ("latest", or a version such as 4.6.0),
# RUNNER_TEMP, GITHUB_PATH, GITHUB_OUTPUT.
set -eu

registry="https://release-registry.services.sentry.io/apps/sentry"
install_dir="${RUNNER_TEMP}/sentry-bin"
download="${RUNNER_TEMP}/sentry-download-$$.gz"

die() {
  printf '::error::%s\n' "$1"
  exit 1
}

cleanup() {
  rm -f "$download"
}
trap cleanup EXIT
trap 'cleanup; exit 1' INT TERM

# Accept the tag forms too: v4.6.0 and cli@4.6.0.
version="${INPUT_VERSION#cli@}"
version="${version#v}"
case "$version" in
  "" | *[!0-9A-Za-z.-]*) die "Invalid version: ${INPUT_VERSION}" ;;
esac

kernel=$(uname -s)
case "$kernel" in
  Linux) os="linux" suffix="" ;;
  Darwin) os="darwin" suffix="" ;;
  MINGW* | MSYS* | CYGWIN*) os="windows" suffix=".exe" ;;
  *) die "Unsupported OS: ${kernel}" ;;
esac

machine=$(uname -m)
case "$machine" in
  x86_64 | amd64) arch="x64" ;;
  aarch64 | arm64) arch="arm64" ;;
  *) die "Unsupported architecture: ${machine}" ;;
esac

asset="sentry-${os}-${arch}${suffix}.gz"

metadata=$(curl -fsSL --retry 3 --max-time 30 "${registry}/${version}") \
  || die "Could not resolve Sentry CLI ${version} from ${registry}. For sentry-cli v3, use getsentry/action-setup-cli@v1."
resolved=$(printf '%s' "$metadata" | jq -er '.version') \
  || die "The release registry returned no version for ${version}"
if [ "$version" != "latest" ] && [ "$resolved" != "$version" ]; then
  die "The release registry returned ${resolved} for ${version}"
fi
url=$(printf '%s' "$metadata" | jq -er --arg f "$asset" '.files[$f].url') \
  || die "Sentry CLI ${resolved} has no ${asset} build"
expected_sha=$(printf '%s' "$metadata" | jq -er --arg f "$asset" '.files[$f].checksums["sha256-hex"]') \
  || die "The release registry has no checksum for ${asset} ${resolved}"

printf 'Downloading %s\n' "$url"
curl -fsSL --retry 3 --max-time 600 -o "$download" "$url" \
  || die "Failed to download ${url}"

# Hash from stdin: Windows paths in RUNNER_TEMP confuse sha256sum's output.
if command -v sha256sum >/dev/null 2>&1; then
  actual_sha=$(sha256sum < "$download")
else
  actual_sha=$(shasum -a 256 < "$download")
fi
actual_sha="${actual_sha%% *}"
[ "$actual_sha" = "$expected_sha" ] \
  || die "Checksum mismatch for ${asset} ${resolved}: expected ${expected_sha}, got ${actual_sha}"

mkdir -p "$install_dir"
binary="${install_dir}/sentry${suffix}"
gzip -dc "$download" > "$binary"
chmod +x "$binary"
"$binary" --version

# v4 renamed sentry-cli to sentry. Since 4.2.0 (getsentry/toolkit#2929), the
# binary prints the rename message and exits 1 when it runs as sentry-cli, so
# v3 workflows that call sentry-cli fail with a pointer to the migration
# guide instead of "command not found". Older binaries would run v4 commands
# as sentry-cli, so they get no shim, and neither does a runner that already
# has a real sentry-cli on PATH.
shim="${install_dir}/sentry-cli${suffix}"
rm -f "$shim"
major="${resolved%%.*}"
minor="${resolved#*.}"
minor="${minor%%.*}"
if { [ "$major" -gt 4 ] || { [ "$major" -eq 4 ] && [ "$minor" -ge 2 ]; }; } \
  && ! command -v sentry-cli >/dev/null 2>&1; then
  ln "$binary" "$shim"
fi

printf '%s\n' "$install_dir" >> "$GITHUB_PATH"
printf 'version=%s\n' "$resolved" >> "$GITHUB_OUTPUT"
printf 'Installed Sentry CLI %s to %s\n' "$resolved" "$binary"
