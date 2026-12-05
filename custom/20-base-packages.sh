#!/usr/bin/env bash
# Extra base packages + JACK provider pre-resolution + keep SSH enabled.
# Runs after upstream's "Install base packages".
set -euo pipefail

# --ask=4 auto-confirms provider replacement prompts (jack2 vs pipewire-jack).
pacman -S --noconfirm --ask=4 ${WDGU_EXTRA_PACKAGES}

# Pre-resolve the JACK provider conflict inside the base stage so upstream's
# desktop-install commands (which do not pass --ask) never hit the prompt.
pacman -S --noconfirm --ask=4 pipewire pipewire-pulse pipewire-jack wireplumber

# Upstream disables sshd; requirement is SSH enabled by default.
systemctl enable sshd
