#!/usr/bin/env bash
set -euo pipefail

# ==========================================
# Dotfiles Backup Script
# ==========================================

config="$HOME/.config"
destination="$HOME/Projects/Arch"

sources=(
    "$config/i3"
    "$config/kitty"
    "$config/dunst"
    "$config/fastfetch"
    "$config/i3status"
    "$config/polybar"
    "$config/rofi"
    "$HOME/Pictures/Wallpapers"
)

if ! command -v rsync >/dev/null; then
    echo "rsync is not installed. Run: sudo pacman -S rsync" >&2
    exit 1
fi

mkdir -p "$destination"
echo "Backing up dotfiles..."

skipped=0
for source in "${sources[@]}"; do
    name="$(basename "$source")"
    target="$destination/$name"
    temp="$destination/.$name.tmp"

    if [[ ! -d "$source" ]]; then
        echo "  Skipping $name (not found: $source)" >&2
        skipped=$((skipped + 1))
        continue
    fi

    # Remove leftovers from an interrupted run
    rm -rf -- "$temp"

    # Make the new copy first
    rsync -a "$source/" "$temp/"

    if [[ -e "$target" ]]; then
        action="Replaced"
    else
        action="Copied"
    fi

    # Delete the previous copy and move the new one into place
    rm -rf -- "$target"
    mv -- "$temp" "$target"
    echo "  $action $name"
done

echo "Backup finished. Skipped: $skipped"
echo "Location: $destination"