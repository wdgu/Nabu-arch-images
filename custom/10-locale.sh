#!/usr/bin/env bash
# Locale zh_CN + Asia/Shanghai timezone + fcitx5 environment.
# Runs after upstream's "Set locale" step and overrides it.
set -euo pipefail

sed -i 's|#en_US.UTF-8 UTF-8|en_US.UTF-8 UTF-8|g' /etc/locale.gen
sed -i 's|#zh_CN.UTF-8 UTF-8|zh_CN.UTF-8 UTF-8|g' /etc/locale.gen
locale-gen
echo "LANG=${WDGU_LOCALE}" > /etc/locale.conf
ln -sf "/usr/share/zoneinfo/${WDGU_TIMEZONE}" /etc/localtime
systemctl enable systemd-timesyncd 2>/dev/null || true

cat > /etc/profile.d/fcitx5.sh <<'EOM'
export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx
export SDL_IM_MODULE=fcitx
EOM

grep -q 'GTK_IM_MODULE' /etc/environment 2>/dev/null || cat >> /etc/environment <<'EOM'
GTK_IM_MODULE=fcitx
QT_IM_MODULE=fcitx
XMODIFIERS=@im=fcitx
SDL_IM_MODULE=fcitx
EOM
