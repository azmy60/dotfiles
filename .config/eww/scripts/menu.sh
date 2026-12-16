#!/usr/bin/env bash
# Opens a menu from menus.json over the home screen, or closes it.
set -euo pipefail

case $1 in
  open)
    eww update menu_cards="$(jq -c --arg name "$2" '.[$name]' ~/.config/eww/menus.json)"
    eww open menu
    hyprctl dispatch 'hl.dsp.submap("menu")' >/dev/null
    ;;
  close)
    # Clicking a card also clicks the backdrop, which may have closed the menu already.
    eww close menu || true
    # Win + ← → keep paging the shortcuts if the home screen is still showing.
    if grep -qw home <<<"$(eww active-windows)"; then
      hyprctl dispatch 'hl.dsp.submap("shortcuts")' >/dev/null
    else
      hyprctl dispatch 'hl.dsp.submap("reset")' >/dev/null
    fi
    ;;
esac
