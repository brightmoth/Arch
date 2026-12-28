```bash
#!/usr/bin/env bash

# ==========================================
# Dotfiles Backup Script
# ==========================================

# Declare locations of files that we need to copy
main="$HOME/.config"

i3="$main/i3"
kitty="$main/kitty"
dunst="$main/dunst"
fastfetch="$main/fastfetch"
i3status="$main/i3status"
polybar="$main/polybar"
rofi="$main/rofi"

# Wallpaper directory
wallpapers="$HOME/Pictures/Wallpapers"

# Declare where we want to copy to
destination="$HOME/dotfiles"

# ==========================================
# Create destination directory
# ==========================================

mkdir -p "$destination"

# ==========================================
# Copy dotfiles
# ==========================================

echo "Backing up dotfiles..."

cp -a "$i3" "$destination/"
cp -a "$kitty" "$destination/"
cp -a "$dunst" "$destination/"
cp -a "$fastfetch" "$destination/"
cp -a "$i3status" "$destination/"
cp -a "$polybar" "$destination/"
cp -a "$rofi" "$destination/"

# Copy wallpapers
cp -a "$wallpapers" "$destination/"

# ==========================================
# Finished
# ==========================================

echo "Dotfiles backup completed!"
echo "Location: $destination"
```