#!/usr/bin/env bash
set -euo pipefail

shown=
update() {
  if [[ $(hyprctl activeworkspace -j | jq .windows) == 0 ]]; then
    if [[ -z $shown ]]; then
      ~/.config/eww/scripts/shortcuts-overlay.sh open
      shown=1
    fi
  elif [[ -n $shown ]]; then
    ~/.config/eww/scripts/shortcuts-overlay.sh close
    shown=
  fi
}

update
socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r event; do
  case $event in
    openwindow*|closewindow*|movewindow*|workspace*|focusedmon*)
      update
      ;;
  esac
done
