#!/usr/bin/env bash
# Opens, closes or toggles the shortcut overlay, along with the submap that pages it.
set -euo pipefail

is_open() {
  grep -qw shortcuts <<<"$(eww active-windows)"
}

case $1 in
  toggle)
    if is_open; then
      set -- close
    else
      set -- open
    fi
    ;;
esac

case $1 in
  open)
    ~/.config/eww/scripts/shortcuts-page.sh 0
    eww open shortcuts
    hyprctl dispatch 'hl.dsp.submap("shortcuts")'
    ;;
  close)
    eww close shortcuts
    hyprctl dispatch 'hl.dsp.submap("reset")'
    ;;
esac
