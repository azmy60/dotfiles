#!/usr/bin/env bash
# Screenshots or records a region picked with the mouse; a second "record" stops the recording.
set -euo pipefail

case $1 in
  screenshot)
    dir=~/Pictures/Screenshots
    mkdir -p "$dir"
    file=$dir/$(date +%Y-%m-%d_%H-%M-%S).png
    # Let the menu fade out so it isn't in the shot.
    sleep 0.2
    region=$(slurp) || exit 0
    grim -g "$region" "$file"
    wl-copy <"$file"
    notify-send "Screenshot saved" "$file"
    ;;
  record)
    if pgrep -x wf-recorder >/dev/null; then
      pkill -INT -x wf-recorder
      exit 0
    fi
    dir=~/Videos/Recordings
    mkdir -p "$dir"
    file=$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4
    sleep 0.2
    region=$(slurp) || exit 0
    eww update recording=true
    notify-send "Recording" "Open Capture again to stop."
    wf-recorder -g "$region" -f "$file" >/dev/null 2>&1 || true
    eww update recording=false
    notify-send "Recording saved" "$file"
    ;;
esac
