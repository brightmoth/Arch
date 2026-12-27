# Arch

My personal Arch Linux dotfiles and install script(s), used to replicate my setup.

> [!WARNING]
> This is built for **my system**. You're welcome to use it, but you do so at your own risk. If something breaks, that's on you.

## Requirements

- Arch Linux
- `git`, installed before cloning:

```bash
sudo pacman -S git
```

## Installation

```bash
git clone https://github.com/brightmoth/Arch
cd Arch
chmod +x install.sh
./install.sh
```

Read through `install.sh` before running it, so you know what it will change.
## Using dotsync
### Use dry-run first to check if it can find the config files
```bash
cd Arch
python dotsync.py --dry-run
python dotsync.py
```
