#!/bin/sh
# Installs Sentry CLI v4 (`sentry`) with the CLI's own installers, the ones
# behind https://cli.sentry.dev/install, and adds it to PATH.
#
# Inputs (env): INPUT_VERSION ("latest", or a version such as 4.6.0),
# RUNNER_TEMP, GITHUB_PATH, GITHUB_OUTPUT.
set -eu

installers="https://cli.sentry.dev"
install_dir="${RUNNER_TEMP}/sentry-bin"
installer="${RUNNER_TEMP}/sentry-installer-$$"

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

# Leave the runner's shell config and user PATH alone; GITHUB_PATH below
# covers later steps.
kernel=$(uname -s)
case "$kernel" in
  MINGW* | MSYS* | CYGWIN*)
    installer="${installer}.ps1"
    curl -fsSL --retry 3 --max-time 60 -o "$installer" "${installers}/install.ps1"
    SENTRY_NO_MODIFY_PATH=1 pwsh -NoProfile -NonInteractive -File "$installer"
    ;;
  *)
    curl -fsSL --retry 3 --max-time 60 -o "$installer" "${installers}/install"
    bash "$installer" --no-modify-path --no-completions --no-agent-skills
    ;;
esac

installed=$("${install_dir}/sentry" --version)
printf '%s\n' "$install_dir" >> "$GITHUB_PATH"
printf 'version=%s\n' "$installed" >> "$GITHUB_OUTPUT"
