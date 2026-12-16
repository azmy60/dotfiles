#!/usr/bin/env bash
# Opens and closes the bar, home screen and show-UI button to match the active workspace.
set -euo pipefail

open=$(eww active-windows)
is_open() {
  grep -q "^$1:" <<<"$open"
}
submap() {
  hyprctl dispatch "hl.dsp.submap(\"$1\")" >/dev/null
}

ws=$(hyprctl activeworkspace -j)

if [[ -e $XDG_RUNTIME_DIR/eww-hidden/$(jq .id <<<"$ws") ]]; then
  for window in home menu bar; do
    if is_open "$window"; then
      eww close "$window"
    fi
  done
  if ! is_open show-ui; then
    eww open show-ui
  fi
  submap reset
  exit 0
fi

if is_open show-ui; then
  eww close show-ui
fi
if ! is_open bar; then
  eww open bar
fi

if [[ $(jq .windows <<<"$ws") == 0 ]]; then
  if ! is_open home; then
    ~/.config/eww/scripts/shortcuts-page.sh 0
    ~/.config/eww/scripts/home-layout.sh collapse
    ~/.config/eww/scripts/dnd.sh || true
    eww open home
    # Win + ← → pages the shortcuts shown under the cards.
    submap shortcuts
  fi
elif is_open home; then
  eww close home
  eww update launching=
  submap reset
fi
