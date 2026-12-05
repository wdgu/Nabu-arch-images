#!/usr/bin/env bash
# Rename upstream's 'user' account to wdgu and keep a /home/user compatibility
# layer so upstream overlays (hyprland/plasma hardcode /home/user + user:user)
# and their verification tests keep working unchanged.
set -euo pipefail

if ! id -u "$WDGU_USERNAME" >/dev/null 2>&1; then
  groupmod -n "$WDGU_USERNAME" user
  usermod -l "$WDGU_USERNAME" -d "/home/${WDGU_USERNAME}" -m user
fi

# Compatibility symlink: overlay writes to /home/user land in the real home.
ln -sfn "/home/${WDGU_USERNAME}" /home/user

# Compatibility alias account: same uid/gid as wdgu, so `chown user:user`
# inside upstream overlay scripts resolves to the real user. Locked + nologin
# + SystemAccount so it does not show up as a login entry.
if ! id -u user >/dev/null 2>&1; then
  useradd -o -M -u "$(id -u "$WDGU_USERNAME")" -g "$(id -g "$WDGU_USERNAME")" \
    -d /home/user -s /usr/sbin/nologin -c 'compat alias' user
  passwd -l user >/dev/null 2>&1 || true
fi
mkdir -p /var/lib/AccountsService/users
printf '[User]\nSystemAccount=yes\n' > /var/lib/AccountsService/users/user

# English XDG user directories — configured AND actually created.
install -d -o "$WDGU_USERNAME" -g "$WDGU_USERNAME" -m 0755 "/home/${WDGU_USERNAME}/.config"
cat > "/home/${WDGU_USERNAME}/.config/user-dirs.dirs" <<'EOL'
XDG_DESKTOP_DIR="$HOME/Desktop"
XDG_DOWNLOAD_DIR="$HOME/Downloads"
XDG_TEMPLATES_DIR="$HOME/Templates"
XDG_PUBLICSHARE_DIR="$HOME/Public"
XDG_DOCUMENTS_DIR="$HOME/Documents"
XDG_MUSIC_DIR="$HOME/Music"
XDG_PICTURES_DIR="$HOME/Pictures"
XDG_VIDEOS_DIR="$HOME/Videos"
XDG_PROJECTS_DIR="$HOME/Projects"
EOL
printf '%s\n' "$WDGU_LOCALE" > "/home/${WDGU_USERNAME}/.config/user-dirs.locale"
mkdir -p "/home/${WDGU_USERNAME}"/{Desktop,Downloads,Templates,Public,Documents,Music,Pictures,Videos,Projects}
chmod 755 "/home/${WDGU_USERNAME}"/{Desktop,Downloads,Templates,Public,Documents,Music,Pictures,Videos,Projects}
chown -R "${WDGU_USERNAME}:${WDGU_USERNAME}" "/home/${WDGU_USERNAME}"
