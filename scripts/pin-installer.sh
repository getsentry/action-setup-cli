#!/bin/sh
# Updates both installer hashes in installer.properties for its `version`
# tag. The Update Dependencies workflow runs this after it bumps `version`.
# It passes the old and new tag, which this does not need. After editing
# `version` by hand, run: sh scripts/pin-installer.sh
set -eu

here=$(dirname "$0")
# shellcheck source=installer-pin.sh
. "${here}/../installer-pin.sh"
pin_file="${here}/../installer.properties"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'rm -rf "$tmp"; exit 1' INT TERM

for script in install install.ps1; do
  url=$(installer_url "$pin_file" "$script")
  curl -fsSL --retry 3 --max-time 60 -o "${tmp}/${script}" "$url"
done
install_sha=$(sha256_of "${tmp}/install")
install_ps1_sha=$(sha256_of "${tmp}/install.ps1")

sed -e "s/^install_sha256=.*/install_sha256=${install_sha}/" \
  -e "s/^install_ps1_sha256=.*/install_ps1_sha256=${install_ps1_sha}/" \
  "$pin_file" > "${tmp}/pins"
cp "${tmp}/pins" "$pin_file"
tag=$(pin_value "$pin_file" version)
printf 'Pinned the installers at %s\n' "$tag"
