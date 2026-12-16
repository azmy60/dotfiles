#!/usr/bin/env bash
# Prints the wallpaper's accent color, and again each time the wallpaper changes.
# On a fresh install the file isn't there yet, which makes tail poll, slowly by default.
exec tail -n 1 -s 0.2 --max-unchanged-stats=1 -F ~/.local/state/wallpaper-accent 2>/dev/null
