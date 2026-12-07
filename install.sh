#!/bin/sh
# Installs Sentry CLI v4 (`sentry`) with the CLI's own installers, the ones
# behind https://cli.sentry.dev/install, and adds it to PATH.
#
# The installer scripts come from the getsentry/toolkit tag pinned in
# installer.properties and must match its SHA-256, so the action's commit
# pins every script it runs. INPUT_VERSION only picks the CLI build that the
# installer downloads.
#
# Inputs (env): INPUT_VERSION ("latest", or a version such as 4.6.0),
# RUNNER_TEMP, GITHUB_PATH, GITHUB_OUTPUT.
set -eu

here=$(dirname "$0")
# shellcheck source=installer-pin.sh
. "${here}/installer-pin.sh"
pin_file="${here}/installer.properties"

install_dir="${RUNNER_TEMP}/sentry-bin"
installer="${RUNNER_TEMP}/sentry-installer-$$"

die() {
  printf '::error::%s\n' "$1"
  exit 1
}

cleanup() {
  rm -f "$installer"
}
trap cleanup EXIT
trap 'cleanup; exit 1' INT TERM

# The installers read these. They pick the build, verify its checksum, and
# hand off to `sentry cli setup`.
export SENTRY_INSTALL_DIR="$install_dir"
# Clear a SENTRY_VERSION from the job's env so "latest" means latest.
if [ "$INPUT_VERSION" = "latest" ]; then
  unset SENTRY_VERSION
else
  export SENTRY_VERSION="$INPUT_VERSION"
fi

kernel=$(uname -s)
case "$kernel" in
  MINGW* | MSYS* | CYGWIN*) script="install.ps1" sha_key="install_ps1_sha256" ;;
  *) script="install" sha_key="install_sha256" ;;
esac
installer="${installer}-${script}"

url=$(installer_url "$pin_file" "$script") || die "Could not read the installer pin"
expected_sha=$(pin_value "$pin_file" "$sha_key") || die "Could not read the installer pin"
curl -fsSL --retry 3 --max-time 60 -o "$installer" "$url" \
  || die "Failed to download ${url}"
actual_sha=$(sha256_of "$installer") || die "Failed to hash ${url}"
[ "$actual_sha" = "$expected_sha" ] \
  || die "Checksum mismatch for ${url}: expected ${expected_sha}, got ${actual_sha}. Refusing to run it."

# Leave the runner's shell config and user PATH alone; GITHUB_PATH below
# covers later steps.
case "$script" in
  install.ps1) SENTRY_NO_MODIFY_PATH=1 pwsh -NoProfile -NonInteractive -File "$installer" ;;
  *) bash "$installer" --no-modify-path --no-completions --no-agent-skills ;;
esac

installed=$("${install_dir}/sentry" --version)
printf '%s\n' "$install_dir" >> "$GITHUB_PATH"
printf 'version=%s\n' "$installed" >> "$GITHUB_OUTPUT"
