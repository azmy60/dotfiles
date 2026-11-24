#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

mkdir -p data
if [[ ! -e data/archlinux.iso ]]; then
  (cd data && quickget archlinux latest)
  rm -f data/archlinux-latest.conf
  iso=$(cd data && ls archlinux-latest/archlinux-*.iso | tail -1)
  ln -sfn "$iso" data/archlinux.iso
fi

mkdir -p pacoloco/cache
PACOLOCO_UID=$(id -u) PACOLOCO_GID=$(id -g) docker compose up -d

if [[ -e data/disk.qcow2 ]]; then
  quickemu --vm quickemu.conf --delete-disk
fi
# The live ISO's cloud-init reads this at boot and mounts the repo share and links install.dev.sh into /root.
mkdir -p data/cidata
echo "instance-id: dotfiles-dev" >data/cidata/meta-data
cat >data/cidata/user-data <<EOF
#cloud-config
runcmd:
  - [mount, -m, -t, 9p, Public-${USER,,}, /s]
  - [ln, -s, /s/install.dev.sh, /root/install.dev.sh]
EOF
genisoimage -quiet -output data/cidata.iso -volid cidata -joliet -rock data/cidata/user-data data/cidata/meta-data

# The installed system clones the dotfiles from here, at git://10.0.2.2/dotfiles.git.
rm -rf data/git
git clone --quiet --bare . data/git/dotfiles.git
git daemon --export-all --reuseaddr --base-path="$PWD/data/git" "$PWD/data/git/dotfiles.git" &
git_daemon=$!

trap 'quickemu --vm quickemu.conf --kill >/dev/null 2>&1 || true; kill $git_daemon 2>/dev/null || true' EXIT
quickemu --vm quickemu.conf --public-dir "$PWD"

cat <<EOF

In the live ISO, run:

  ./install.dev.sh

EOF

while kill -0 "$(cat data/quickemu.pid 2>/dev/null)" 2>/dev/null; do
  sleep 1
done
