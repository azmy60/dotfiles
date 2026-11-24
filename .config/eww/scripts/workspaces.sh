#!/usr/bin/env bash
set -euo pipefail

print_workspaces() {
  hyprctl workspaces -j | jq -c --argjson active "$(hyprctl activeworkspace -j | jq .id)" '
    map(select(.id > 0)) | sort_by(.id) | map({id, active: (.id == $active)})'
}

print_workspaces
socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r event; do
  case $event in
    workspace*|createworkspace*|destroyworkspace*|moveworkspace*|focusedmon*)
      print_workspaces
      ;;
  esac
done
