#!/usr/bin/env bash
set -euo pipefail

# Cloned over HTTPS since there's no SSH key yet; later pulls and pushes use SSH.
git clone "$DOTFILES_REPO" /etc/dotfiles
git -C /etc/dotfiles remote set-url origin git@github.com:azmy60/dotfiles.git

ln -sf /etc/dotfiles/bin/dotfiles /usr/local/bin/dotfiles

mkdir -p /etc/skel/.config
ln -sf /etc/dotfiles/.zshrc /etc/skel/.zshrc
for app in ghostty hypr tmux git; do
  ln -sfn "/etc/dotfiles/.config/$app" "/etc/skel/.config/$app"
done

# The docker group only exists once docker is installed
for user in $(getent group wheel | cut -d: -f4 | tr , ' '); do
  usermod -aG docker "$user"
done

# zsh isn't installed yet when archinstall creates the users, so they start on bash.
for user in $(getent passwd | awk -F: '$3 >= 1000 && $3 < 60000 {print $1}'); do
  usermod -s /usr/bin/zsh "$user"
  # /etc/skel was copied when the user was created, before these files existed.
  home=$(getent passwd "$user" | cut -d: -f6)
  cp -rn /etc/skel/. "$home/"
  chown -R "$user:$(id -gn "$user")" "$home"
done
useradd -D -s /usr/bin/zsh

# nvim comes from nix, so use its full path for tools like sudo that don't load nix's PATH.
cat >>/etc/environment <<'ENV'
EDITOR=/nix/var/nix/profiles/default/bin/nvim
VISUAL=/nix/var/nix/profiles/default/bin/nvim
ENV

# TPM isn't in the official repos.
git clone --depth 1 --branch v3.1.0 https://github.com/tmux-plugins/tpm /usr/share/tmux-plugin-manager

# Firewall: ufw can't change rules until it's running, so allow SSH on first boot.
systemctl enable /etc/dotfiles/services/ufw-allow-ssh.service

systemctl enable /etc/dotfiles/services/nix-setup.service
systemctl enable /etc/dotfiles/services/llama-setup.service
