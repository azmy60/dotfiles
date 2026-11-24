#!/usr/bin/env bash
set -euo pipefail

hyprctl activewindow -j | jq -r '.title // ""'
socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r event; do
  case $event in
    "activewindow>>"*)
      echo "${event#*,}"
      ;;
  esac
done
