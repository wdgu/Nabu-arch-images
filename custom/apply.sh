#!/usr/bin/env bash
# wdgu custom layer entry point. Called from build-installers.yml hooks.
#
#   apply.sh base      - base image stage (locale, packages, user, AUR)
#   apply.sh gnome     - GNOME desktop stage (no autologin, extras)
#   apply.sh plasma    - Plasma desktop stage
#   apply.sh hyprland  - Hyprland desktop stage
#
# Runs inside arch-chroot with this directory at /root/wdgu-custom.
set -euo pipefail

STAGE="${1:?usage: apply.sh base|gnome|plasma|hyprland}"
HERE="$(cd "$(dirname "$0")" && pwd)"

# shellcheck source=config.env
source "$HERE/config.env"
export STAGE WDGU_USERNAME WDGU_LOCALE WDGU_TIMEZONE
export WDGU_EXTRA_PACKAGES WDGU_AUR_PACKAGES WDGU_AUR_OPTIONAL

run() {
  echo ">>> wdgu-custom: $1"
  bash "$HERE/$1"
}

case "$STAGE" in
  base)
    run 10-locale.sh
    run 20-base-packages.sh
    run 30-user.sh
    run 40-aur-packages.sh
    ;;
  gnome|plasma|hyprland)
    run 50-no-autologin.sh
    run 60-desktop-extras.sh
    ;;
  *)
    echo "unknown stage: $STAGE" >&2
    exit 1
    ;;
esac

echo ">>> wdgu-custom: stage '$STAGE' done"
