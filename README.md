# Arch

My personal Arch Linux dotfiles and install script(s), used to replicate my setup.

> [!WARNING]
> This is built for **my system**. You're welcome to use it, but you do so at your own risk. If something breaks, that's on you.

## Requirements

- Arch Linux
- An Internet connection
- `git`, installed before cloning:

```bash
sudo pacman -S git
```

## Installation

```bash
git clone https://github.com/brightmoth/Arch
cd Arch
./install.sh
```

Run the installer as your normal user, not as root. It will:

- Update the system and install `base-devel`, `cmake`, and `git`.
- Install `yay` if it is not already available.
- Install the applications and dependencies listed in [`installed.txt`](installed.txt) using `yay`.
- Copy the included application configurations to `~/.config`.
- Copy wallpapers to `~/Pictures/Wallpapers`.
- Install the sudo prompt configuration from `Defaults pwfeedback`.
- Enable Ly and start the PipeWire/WirePlumber user services.

Read through [`install.sh`](install.sh) before running it, so you know what it will change. Existing configuration files in `~/.config` will be overwritten by the included copies.

To change the installed applications or dependencies, edit [`installed.txt`](installed.txt) before running the installer.

## Backing up dotfiles

[`dotfiles.sh`](dotfiles.sh) copies selected configuration directories from the current system into `~/dotfiles`. It uses `rsync`, so install it first if it is not already available:

```bash
sudo pacman -S rsync
```

Run it from any directory:

```bash
cd Arch
./dotfiles.sh
```

The script currently backs up:

- `~/.config/i3`
- `~/.config/kitty`
- `~/.config/dunst`
- `~/.config/fastfetch`
- `~/.config/i3status`
- `~/.config/polybar`
- `~/.config/rofi`
- `~/Pictures/Wallpapers`

Each source is copied into a matching directory under `~/dotfiles`, for example `~/.config/i3` becomes `~/dotfiles/i3`. Existing backup directories are replaced; missing sources are skipped and reported.

To customize the backup, edit the `sources` array near the top of [`dotfiles.sh`](dotfiles.sh). Add or remove absolute paths, using `$HOME` for paths relative to your home directory, for example:

```bash
sources=(
    "$config/i3"
    "$config/kitty"
    "$HOME/Pictures/Wallpapers"
)
```

The `config` variable is set to `$HOME/.config`, and `destination` is set to `$HOME/dotfiles`. Change either variable if you want the backup to read from or write to a different location. After editing, make sure the script remains executable:

```bash
chmod +x dotfiles.sh
./dotfiles.sh
```

The script creates temporary directories while copying and replaces the previous backup only after a source has been copied successfully. Files are copied recursively, including hidden files, and source timestamps and permissions are preserved where supported by `rsync`.
