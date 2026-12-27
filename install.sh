# user needs base-devel and cmake
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si

# update all
sudo pacman -Syu && yay
sudo pacman -S --needed i3 ly nemo pavucontrol obs-studio gimp kitty vim mpv  pipewire pipewire-audio wireplumber pipewire-pulse feh dunst rofi yazi
yay -S vscodium-bin google-chrome discord prism-launcher


# enable services
systemctl enable ly@tty2
systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service

# reboot the system
sudo reboot