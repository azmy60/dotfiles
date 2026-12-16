#!/usr/bin/env bash
# Prints a light accent color matching an image's most prominent hue, or the default blue if it's mostly grey.
set -euo pipefail

magick "$1[0]" -resize 64x64! -alpha off -colorspace sRGB -depth 8 txt:- | awk -F'[(),]' '
  NR > 1 {
    r = $3 / 255; g = $4 / 255; b = $5 / 255
    max = r > g ? (r > b ? r : b) : (g > b ? g : b)
    min = r < g ? (r < b ? r : b) : (g < b ? g : b)
    d = max - min
    if (d < 0.15) {
      next
    }
    h = max == r ? (g - b) / d + 6 : max == g ? (b - r) / d + 2 : (r - g) / d + 4
    weight[int(h * 2) % 12] += d
    hue[int(h * 2) % 12] += (h >= 6 ? h - 6 : h) * d
  }
  END {
    for (i in weight) {
      if (weight[i] > best) {
        best = weight[i]
        h = hue[i] / best
      }
    }
    if (best < 20) {
      print "#8ab4f8"
      exit
    }
    split("5 3 1", offset, " ")
    printf "#"
    for (i = 1; i <= 3; i++) {
      k = (offset[i] + h) % 6
      t = k < 4 - k ? k : 4 - k
      t = t < 0 ? 0 : t > 1 ? 1 : t
      printf "%02x", 255 * (1 - 0.55 * t)
    }
    print ""
  }'
