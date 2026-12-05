#!/usr/bin/env bash
# Per-desktop extra packages. Base extras are handled in 20-base-packages.sh.
set -euo pipefail

case "$STAGE" in
  gnome)
    pacman -S --noconfirm --ask=4 gnome-tweaks extension-manager
    ;;
  plasma|hyprland)
    : # nothing beyond base extras
    ;;
esac
