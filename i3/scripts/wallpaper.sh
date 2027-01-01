#!/bin/bash

WALLPAPER_DIR="/home/ally/Pictures/Wallpapers"

# Find all supported images (safe with spaces in names)
mapfile -d '' WALLPAPERS < <(find "$WALLPAPER_DIR" -maxdepth 1 -type f \
    \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -print0)

if [ ${#WALLPAPERS[@]} -eq 0 ]; then
    echo "No wallpapeDrs found!"
    exit 1
fi

# Let rofi display thumbnails and the available wallpapers.
choice=$(
    for wallpaper in "${WALLPAPERS[@]}"; do
        printf '%s\0icon\x1fthumbnail://%s\n' "$wallpaper" "$wallpaper"
    done |
        rofi -dmenu -i -p "Wallpaper" -show-icons \
            -theme-str '
                window { width: 70%; }
                listview { columns: 4; lines: 3; }
                element-icon { size: 128px; }
                element-text { enabled: false; }
            '
)

[ -n "$choice" ] || exit 0

# feh saves the choice to ~/.fehbg
feh --bg-fill "$choice"