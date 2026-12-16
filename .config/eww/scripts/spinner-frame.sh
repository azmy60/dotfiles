#!/usr/bin/env bash
frames=(. .. ...)
echo "${frames[$(( $(date +%s%N) / 400000000 % ${#frames[@]} ))]}"
