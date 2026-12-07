# Reads the installer pin in installer.properties. Sourced by install.sh and
# scripts/pin-installer.sh.

# Usage: pin_value <pin-file> <key>. Prints the value of <key>.
pin_value() {
  value=$(sed -n "s/^$2=\([^[:space:]]*\).*/\1/p" "$1") || return 1
  if [ -z "$value" ]; then
    printf '::error::%s has no %s\n' "$1" "$2" >&2
    return 1
  fi
  printf '%s\n' "$value"
}

# Usage: installer_url <pin-file> <install|install.ps1>. Prints the URL of
# that script at the pinned tag.
installer_url() {
  repo=$(pin_value "$1" repo) || return 1
  tag=$(pin_value "$1" version) || return 1
  printf 'https://raw.githubusercontent.com/%s/%s/packages/cli/%s\n' "${repo#https://github.com/}" "$tag" "$2"
}

# Usage: sha256_of <file>. Prints the file's SHA-256 in hex. Reads stdin, so
# Windows paths do not end up in the output.
sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sum=$(sha256sum < "$1") || return 1
  else
    sum=$(shasum -a 256 < "$1") || return 1
  fi
  printf '%s\n' "${sum%% *}"
}
