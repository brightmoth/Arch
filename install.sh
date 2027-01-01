#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID} -eq 0 ]]; then
    echo "Do not run this installer as root." >&2
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALLED_FILE="$SCRIPT_DIR/installed.txt"

if [[ ! -f "$INSTALLED_FILE" ]]; then
    echo "Missing package list: $INSTALLED_FILE" >&2
    exit 1
fi

echo "Installing base build tools..."
sudo pacman -Syu --needed --noconfirm base-devel cmake git

if ! command -v yay >/dev/null 2>&1; then
    echo "Installing yay..."
    yay_dir="$(mktemp -d)"
    trap 'rm -rf -- "$yay_dir"' EXIT
    git clone https://aur.archlinux.org/yay.git "$yay_dir"
    (
        cd "$yay_dir"
        makepkg -si --noconfirm
    )
fi

packages=()
while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%#*}"
    line="${line%% ->*}"
    line="${line%%(*}"
    line="$(xargs <<<"$line")"
    [[ -n "$line" ]] || continue

    read -r -a words <<<"$line"
    packages+=("${words[@]}")
done <"$INSTALLED_FILE"

echo "Installing applications and dependencies from $INSTALLED_FILE..."
yay -S --needed --noconfirm "${packages[@]}"

echo "Installing configuration files..."
config_dirs=(i3 i3status polybar dunst fastfetch kitty rofi)
mkdir -p "$HOME/.config"
for name in "${config_dirs[@]}"; do
    if [[ -d "$SCRIPT_DIR/$name" ]]; then
        mkdir -p "$HOME/.config/$name"
        cp -a "$SCRIPT_DIR/$name/." "$HOME/.config/$name/"
    fi
done

mkdir -p "$HOME/Pictures/Wallpapers"
cp -a "$SCRIPT_DIR/Wallpapers/." "$HOME/Pictures/Wallpapers/"

if [[ -f "$SCRIPT_DIR/Defaults pwfeedback" ]]; then
    sudo install -Dm0440 "$SCRIPT_DIR/Defaults pwfeedback" /etc/sudoers.d/pwfeedback
fi

echo "Enabling services..."
sudo systemctl enable ly@tty2
systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service

echo "Installation complete."
