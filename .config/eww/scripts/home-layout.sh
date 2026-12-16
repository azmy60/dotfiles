#!/usr/bin/env bash
# Splits the cards into rows that fit the screen width, since eww has no wrapping box.
# "toggle" switches between the pinned cards and all of them; "collapse" goes back to pinned only.
set -euo pipefail

state=$XDG_RUNTIME_DIR/eww-home-expanded
case ${1-} in
  toggle)
    if [[ -e $state ]]; then
      rm "$state"
    else
      touch "$state"
    fi
    ;;
  collapse)
    rm -f "$state"
    ;;
esac

if [[ -e $state ]]; then
  expanded=true
  # Pinned cards keep their spots so expanding only adds cards after them.
  filter='map(select(.pinned)) + map(select(.pinned | not))'
else
  expanded=false
  filter='map(select(.pinned))'
fi

card=228 # card width plus the spacing between cards, matching eww.scss and eww.yuck
padding=48
width=$(hyprctl monitors -j | jq '.[0].width / .[0].scale | floor')
per_row=$(( (width - padding + 24) / card ))
if (( per_row < 1 )); then
  per_row=1
fi
# The null holds the spot of the "Show more" card, which always ends the last row.
rows=$(jq -c --argjson n "$per_row" \
  "$filter + [null] | [range(0; length; \$n) as \$i | .[\$i:\$i + \$n]]" ~/.config/eww/cards.json)
eww update home_expanded="$expanded" home_rows="$(jq -c '.[:-1]' <<<"$rows")" home_last_row="$(jq -c '.[-1][:-1]' <<<"$rows")"
