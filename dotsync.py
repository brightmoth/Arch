#!/usr/bin/env bash
set -euo pipefail

# ==========================================
# Dotfiles Backup Script
# ==========================================

config="$HOME/.config"
destination="$HOME/dotfiles"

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

    if [[ ! -d "$source" ]]; then
        echo "  Skipping $name (not found: $source)" >&2
        skipped=$((skipped + 1))
        continue
    fi

    rsync -a --delete "$source/" "$destination/$name/"
    echo "  Copied $name"
done

echo "Backup finished. Skipped: $skipped"
echo "Location: $destination"
