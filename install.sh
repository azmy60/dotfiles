#!/usr/bin/env bash
set -euo pipefail

MIRROR=${MIRROR-}
QUESTIONARY_WHEEL=questionary-2.1.1-py3-none-any.whl
QUESTIONARY_URL=https://files.pythonhosted.org/packages/3c/26/1062c7ec1b053db9e499b4d2d5bc231743201b74051c973dadeac80a8f43/$QUESTIONARY_WHEEL
QUESTIONARY_SHA256=a51af13f345f1cdea62347589fbb6df3b290306ab8930713bfae4d475a7d4a59

pacman -Sy --needed --noconfirm python-prompt_toolkit git
curl -fsSLO "$QUESTIONARY_URL"
sha256sum -c <<<"$QUESTIONARY_SHA256  $QUESTIONARY_WHEEL"

# Run from a cloned repo, use it; piped from curl, clone a fresh one.
if [[ -f $0 && -f $(dirname "$0")/install.py ]]; then
  DOTFILES=$(dirname "$(realpath "$0")")
else
  DOTFILES=$PWD/dotfiles
  rm -rf "$DOTFILES"
  git clone https://github.com/azmy60/dotfiles.git "$DOTFILES"
fi

# stdin is the piped script, so prompts must read from the terminal, when there is one.
if { true </dev/tty; } 2>/dev/null; then
  exec python -I "$DOTFILES/install.py" "$DOTFILES" "$MIRROR" "$PWD/$QUESTIONARY_WHEEL" "$@" </dev/tty
fi
exec python -I "$DOTFILES/install.py" "$DOTFILES" "$MIRROR" "$PWD/$QUESTIONARY_WHEEL" "$@"
