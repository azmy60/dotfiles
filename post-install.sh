#!/usr/bin/env bash
set -euo pipefail

if [[ -n $SHARED_DOTFILES ]]; then
  # The dev VM uses the host's working tree directly, so edits show up live
  mkdir -p /etc/dotfiles
  mount -t 9p -o trans=virtio,version=9p2000.L "$SHARED_DOTFILES" /etc/dotfiles
  echo "$SHARED_DOTFILES /etc/dotfiles 9p trans=virtio,version=9p2000.L,nofail 0 0" >>/etc/fstab
  install -m644 /etc/dotfiles/services/vm-log.service /etc/systemd/system/
  systemctl enable vm-log.service
else
  # Cloned over HTTPS since there's no SSH key yet; later pulls and pushes use SSH.
  git clone https://github.com/azmy60/dotfiles.git /etc/dotfiles
  git -C /etc/dotfiles remote set-url origin git@github.com:azmy60/dotfiles.git
fi

ln -sf /etc/dotfiles/bin/dotfiles /usr/local/bin/dotfiles

mkdir -p /etc/skel/.config
ln -sf /etc/dotfiles/.zshrc /etc/skel/.zshrc
for app in ghostty hypr tmux git eww mako; do
  ln -sfn "/etc/dotfiles/.config/$app" "/etc/skel/.config/$app"
done

# The docker group only exists once docker is installed
for user in $(getent group wheel | cut -d: -f4 | tr , ' '); do
  usermod -aG docker "$user"
done

# zsh isn't installed yet when archinstall creates the users, so they start on bash.
for user in root $(getent passwd | awk -F: '$3 >= 1000 && $3 < 60000 {print $1}'); do
  usermod -s /usr/bin/zsh "$user"
  # /etc/skel was copied when the user was created, before these files existed.
  home=$(getent passwd "$user" | cut -d: -f6)
  cp -rn /etc/skel/. "$home/"
  chown -R "$user:$(id -gn "$user")" "$home"
done
useradd -D -s /usr/bin/zsh

if [[ -n $NIX_CACHE ]]; then
  mkdir -p /etc/nix
  echo "substituters = $NIX_CACHE https://cache.nixos.org" >>/etc/nix/nix.conf
  nixpkgs=$(grep -o 'https://releases.nixos.org/[^"]*' /etc/dotfiles/nix/flake.nix)
  echo "NIX_FLAGS=--override-input nixpkgs $NIX_CACHE/releases/${nixpkgs#https://releases.nixos.org/}" >/etc/nix/dotfiles-setup.env
fi

# nvim comes from nix, so use its full path for tools like sudo that don't load nix's PATH.
cat >>/etc/environment <<'ENV'
EDITOR=/nix/var/nix/profiles/default/bin/nvim
VISUAL=/nix/var/nix/profiles/default/bin/nvim
ENV

# Sunshine sends the remote keyboard and mouse through a virtual input device.
cat >/etc/udev/rules.d/60-sunshine.rules <<'RULES'
KERNEL=="uinput", SUBSYSTEM=="misc", OPTIONS+="static_node=uinput", TAG+="uaccess"
RULES
echo uinput >/etc/modules-load.d/uinput.conf

# Boot splash: the spinner theme with our logo in the middle on black.
theme=/usr/share/plymouth/themes/dotfiles
cp -r /usr/share/plymouth/themes/spinner "$theme"
mv "$theme/spinner.plymouth" "$theme/dotfiles.plymouth"
install -m644 /etc/dotfiles/assets/splash.png "$theme/watermark.png"
sed -i \
  -e 's/^Name=.*/Name=dotfiles/' \
  -e "s|^ImageDir=.*|ImageDir=$theme|" \
  -e 's/^WatermarkVerticalAlignment=.*/WatermarkVerticalAlignment=.45/' \
  -e 's/^Background\(Start\|End\)Color=.*/Background\1Color=0x000000/' \
  "$theme/dotfiles.plymouth"
plymouth-set-default-theme dotfiles
sed -i -E '/^HOOKS=/ s/\b(systemd|udev)\b/& plymouth/' /etc/mkinitcpio.conf
if [[ -f /etc/kernel/cmdline ]]; then
  sed -i '1 s/$/ quiet splash/' /etc/kernel/cmdline
fi
# The boot image shows its own splash right after the firmware, before Plymouth starts.
magick /etc/dotfiles/assets/splash.png -background black -flatten BMP3:/usr/local/share/splash.bmp
sed -i 's|--splash [^"]*|--splash /usr/local/share/splash.bmp|' /etc/mkinitcpio.d/*.preset
mkinitcpio -P

# TPM isn't in the official repos.
git clone --depth 1 --branch v3.1.0 https://github.com/tmux-plugins/tpm /usr/share/tmux-plugin-manager

# Copied, not linked: in the dev VM /etc/dotfiles is mounted too late in boot for systemd to find them.
# Firewall: ufw can't change rules until it's running, so allow SSH and Sunshine on first boot.
install -m644 /etc/dotfiles/services/ufw-allow-ssh.service /etc/systemd/system/
systemctl enable ufw-allow-ssh.service

install -m644 /etc/dotfiles/services/nix-setup.service /etc/systemd/system/
systemctl enable nix-setup.service
install -m644 /etc/dotfiles/services/llama-setup.service /etc/systemd/system/
systemctl enable llama-setup.service
