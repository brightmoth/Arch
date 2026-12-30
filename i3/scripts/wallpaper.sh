#!/bin/bash

WALLPAPER_DIR="/home/ally/Pictures/Wallpapers"

# Find all supported images (safe with spaces in names)
mapfile -d '' WALLPAPERS < <(find "$WALLPAPER_DIR" -maxdepth 1 -type f \
    \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -print0)

if [ ${#WALLPAPERS[@]} -eq 0 ]; then
    echo "No wallpapeDrs found!"
    exit 1
fi

# Apply a random one; feh saves the choice to ~/.fehbg
feh --bg-fill "${WALLPAPERS[RANDOM % ${#WALLPAPERS[@]}]}"