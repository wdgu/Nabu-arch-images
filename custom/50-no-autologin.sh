#!/usr/bin/env bash
# Disable display-manager autologin for every desktop (GNOME/Plasma/Hyprland).
# Runs AFTER upstream's "Enable *dm and configure auto-login" step, overriding it.
set -euo pipefail

mkdir -p /etc/gdm
cat > /etc/gdm/custom.conf <<'EOL'
[daemon]
AutomaticLoginEnable=False
EOL

# Upstream writes exactly this filename for Plasma and Hyprland autologin.
rm -f /etc/sddm.conf.d/autologin.conf
