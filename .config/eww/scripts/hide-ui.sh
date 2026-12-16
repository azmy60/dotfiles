#!/usr/bin/env bash
# Hides or shows the bar, home screen and shortcuts on the active workspace only.
set -euo pipefail

dir=$XDG_RUNTIME_DIR/eww-hidden
mkdir -p "$dir"
id=$(hyprctl activeworkspace -j | jq .id)
case $1 in
  hide) touch "$dir/$id" ;;
  show) rm -f "$dir/$id" ;;
esac
exec ~/.config/eww/scripts/ui-sync.sh
