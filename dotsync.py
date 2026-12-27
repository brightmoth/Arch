#!/usr/bin/env python3
"""Copy selected dotfiles from your home folder into a repo folder."""
import shutil
import sys
from pathlib import Path

HOME = Path.home()
DEST = HOME / "dotfiles"

# Paths relative to your home folder. Add or remove lines as you like.
FILES = [
    ".config/i3/config",
    ".config/dunst/dunstrc",
    ".config/fastfetch/config.jsonc",
    ".config/i3status/config",
    ".config/kitty/kitty.conf",
    ".config/rofi/config.rasi",
]


def sync(dry_run):
    for name in FILES:
        src = HOME / name
        dst = DEST / name.lstrip(".")  # no leading dot, so it is not hidden
        if not src.exists():
            print(f"skip    {name} (not found)")
            continue
        print(f"{'would copy' if dry_run else 'copy   '} {name}")
        if dry_run:
            continue
        dst.parent.mkdir(parents=True, exist_ok=True)
        if src.is_dir():
            # Replace the old copy so deleted files disappear from the repo too
            if dst.exists():
                shutil.rmtree(dst)
            shutil.copytree(src, dst, ignore_dangling_symlinks=True)
        else:
            shutil.copy2(src, dst)


if __name__ == "__main__":
    sync(dry_run="--dry-run" in sys.argv)
