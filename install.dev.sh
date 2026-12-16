#!/usr/bin/env bash
set -euo pipefail

dir=$(dirname "$(realpath "$0")")
export DEV=1
export MIRROR='http://10.0.2.2:9129/repo/archlinux/$repo/os/$arch'
export NIX_CACHE=http://10.0.2.2:9130
export SKIP_COUNTDOWN=1
export ARCHINSTALL_FLAGS='--skip-wkd --skip-ntp --skip-version-check --no-pkg-lookups'
export DEFAULT_ROOT_PASSWORD=root
export DEFAULT_USERNAME=azmy60
export DEFAULT_USER_PASSWORD=123
export ALLOW_ROOT_SSH=1
export SHARED_DOTFILES=$(findmnt -no SOURCE /s)

# Clean up after a previous failed run so the installer can start over.
swapoff -a
if mountpoint -q /mnt; then
  umount -R /mnt
fi

exec bash "$dir/install.sh" "$@"
