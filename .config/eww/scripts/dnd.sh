#!/usr/bin/env bash
# Toggles do-not-disturb, or just syncs the card with mako's current mode.
set -euo pipefail

if [[ ${1-} == toggle ]]; then
  makoctl mode -t do-not-disturb >/dev/null
fi
if makoctl mode | grep -qx do-not-disturb; then
  eww update dnd=true
else
  eww update dnd=false
fi
