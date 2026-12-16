#!/usr/bin/env bash
# Starts an app from a card, showing a loader on that card until its window closes the home screen.
set -euo pipefail

eww update launching="$1"
hyprctl dispatch "hl.dsp.exec_cmd(\"$2\")" >/dev/null
# Give up on the loader if the app never opens a window.
(sleep 30 && eww update launching=) &
