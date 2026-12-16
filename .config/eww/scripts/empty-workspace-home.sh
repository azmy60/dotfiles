#!/usr/bin/env bash
# Keeps the bar and home screen in step with the active workspace as windows and workspaces change.
set -euo pipefail

~/.config/eww/scripts/ui-sync.sh
socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r event; do
  case $event in
    openwindow*|closewindow*|movewindow*|workspace*|focusedmon*)
      ~/.config/eww/scripts/ui-sync.sh || true
      ;;
  esac
done
