#!/usr/bin/env bash
# Install AUR packages as a temporary unprivileged user, then clean up.
set -euo pipefail

useradd -m -G wheel -s /bin/bash aurbuild
echo 'aurbuild ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/99-aurbuild
chmod 0440 /etc/sudoers.d/99-aurbuild

su - aurbuild -c 'git clone --depth=1 https://aur.archlinux.org/paru.git /tmp/paru && cd /tmp/paru && makepkg --noconfirm'
pacman -U --noconfirm /tmp/paru/paru-*.pkg.tar.*

for pkg in ${WDGU_AUR_PACKAGES}; do
  echo ">>> wdgu-custom: AUR install $pkg"
  su - aurbuild -c "paru --noconfirm --needed -S $pkg"
done

for pkg in ${WDGU_AUR_OPTIONAL}; do
  if ! su - aurbuild -c "paru --noconfirm --needed -S $pkg"; then
    echo "WARNING: $pkg could not be built/installed; continuing without it."
  fi
done

userdel -r aurbuild
rm -f /etc/sudoers.d/99-aurbuild
rm -rf /tmp/paru
