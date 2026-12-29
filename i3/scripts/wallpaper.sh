#!/bin/bash

WALLPAPER_DIR="/home/ally/Pictures/Wallpapers"

# Find all supported wallpaper images
WALLPAPERS=("$WALLPAPER_DIR"/*.{jpg,jpeg,png,webp})

# Remove unmatched file patterns
WALLPAPERS=($(find "$WALLPAPER_DIR" -maxdepth 1 -type f \
    \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \)))

# Check if wallpapers exist
if [ ${#WALLPAPERS[@]} -eq 0 ]; then
    echo "No wallpapers found!"
    exit 1
fi

# Select a random wallpaper
RANDOM_WALLPAPER="${WALLPAPERS[RANDOM % ${#WALLPAPERS[@]}]}"

# Apply wallpaper
feh --bg-fill "$RANDOM_WALLPAPER"