#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

auto_install=
if [[ ${1-} == -y ]]; then
  auto_install="  - [bash, /s/install.dev.sh, -y]"
fi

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
  - [systemctl, enable, --now, /s/services/vm-log.service]
$auto_install
EOF
genisoimage -quiet -output data/cidata.iso -volid cidata -joliet -rock data/cidata/user-data data/cidata/meta-data

trap 'quickemu --vm quickemu.conf --kill >/dev/null 2>&1 || true; kill $vm_log 2>/dev/null || true' EXIT
# The VM's vm-log.service streams its logs here; the firmware never touches the network.
socat -u TCP-LISTEN:5555,bind=127.0.0.1,reuseaddr,fork - | tee data/vm.log &
vm_log=$!
quickemu --vm quickemu.conf --public-dir "$PWD"

if [[ -n $auto_install ]]; then
  # Skips the boot menu's countdown by pressing Enter on its first entry until the countdown stops.
  # The menu redraws with escape codes instead of newlines, so split on those to see each tick.
  (
    timeout 60 socat -u UNIX-CONNECT:data/quickemu-serial.socket - |
      stdbuf -o0 tr '\033' '\n' |
      grep --line-buffered "Boot in" |
      while read -r _; do
        echo "sendkey ret" | socat - UNIX-CONNECT:data/quickemu-monitor.socket >/dev/null
      done
  ) &
fi

if [[ -z $auto_install ]]; then
  cat <<EOF

In the live ISO, run:

  ./install.dev.sh

EOF
fi

while kill -0 "$(cat data/quickemu.pid 2>/dev/null)" 2>/dev/null; do
  sleep 1
done
