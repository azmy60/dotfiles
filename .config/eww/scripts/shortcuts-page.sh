#!/usr/bin/env bash
# Shows the shortcut page given as a number, or "next"/"previous", wrapping around at either end.
set -euo pipefail

pages=$(jq -R -s -c '
  split("\n") | map(select(. != "") | split("\t") | {keys: .[0], name: .[1]})
  | [range(0; length; 7) as $i | .[$i:$i + 7]]
' "$XDG_RUNTIME_DIR/hypr-shortcuts.tsv")
count=$(jq length <<<"$pages")
if (( count == 0 )); then
  exit 0
fi
case $1 in
  next) page=$(( $(eww get shortcuts_page) + 1 )) ;;
  previous) page=$(( $(eww get shortcuts_page) - 1 )) ;;
  *) page=$1 ;;
esac
page=$(( (page % count + count) % count ))
eww update \
  shortcuts_page="$page" \
  shortcuts_heading="Shortcuts $(( page + 1 ))/$count" \
  shortcuts_shown="$(jq -c ".[$page]" <<<"$pages")"
