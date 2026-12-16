#!/usr/bin/env bash
# Sets the next wallpaper from the dotfiles' backgrounds and ~/Pictures/Wallpapers, or with "restore" the last one picked.
set -euo pipefail

dotfiles=$(dirname "$(dirname "$(dirname "$(realpath "$0")")")")
state=~/.local/state/wallpaper
mkdir -p "$(dirname "$state")"

# Quick presses take turns, or a slow image could leave its accent on the next wallpaper.
exec 9>"$state.lock"
flock 9

mapfile -t images < <(find "$dotfiles/assets/backgrounds" ~/Pictures/Wallpapers -maxdepth 1 -type f \
  \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | sort)
if (( ${#images[@]} == 0 )); then
  exit 0
fi

current=$(cat "$state" 2>/dev/null || true)
index=0
for i in "${!images[@]}"; do
  if [[ ${images[i]} == "$current" ]]; then
    index=$i
    if [[ ${1-} != restore ]]; then
      index=$(( (i + 1) % ${#images[@]} ))
    fi
  fi
done

echo "${images[index]}" >"$state"
awww img "${images[index]}" --transition-type fade --transition-duration 0.5

# Replaced in one step so the cards never read a half-written color.
accent=$("$dotfiles/.config/hypr/accent.sh" "${images[index]}")
echo "$accent" >"$state-accent.new"
mv "$state-accent.new" "$state-accent"

echo "border-color=$accent" >~/.local/state/mako-accent
makoctl reload || true
echo "\$accent = rgb(${accent#\#})" >~/.local/state/hyprlock-accent.conf
hyprctl eval "hl.config({ general = { col = { active_border = \"rgb(${accent#\#})\" } } })" >/dev/null
