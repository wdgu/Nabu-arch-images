# wdgu custom layer

This directory holds **all** personalizations so that upstream syncs stay small.

## How it works

`build-installers.yml` (kept as close to upstream as possible) contains four
small hook blocks, each marked with comments:

| Marker | Job | When it runs |
|---|---|---|
| `wdgu-custom-base` | build-base-image | after user creation, before cache clean |
| `wdgu-custom-gnome` | build-gnome-image | after GDM autologin step |
| `wdgu-custom-plasma` | build-plasma-image | after SDDM autologin step |
| `wdgu-custom-hyprland` | build-hyprland-image | after SDDM autologin step |

Each hook copies this directory into the image and runs `apply.sh <stage>`.

## Files

| File | Purpose |
|---|---|
| `config.env` | username, locale, timezone, package lists |
| `apply.sh` | entry point, dispatches by stage |
| `10-locale.sh` | zh_CN locale, Asia/Shanghai, fcitx5 env |
| `20-base-packages.sh` | extra packages, JACK pre-resolve, enable sshd |
| `30-user.sh` | rename `user`→`wdgu`, `/home/user` compat layer, English XDG dirs |
| `40-aur-packages.sh` | paru + flclash-bin / wiliwili / vboard / workbuddy-agent / losslesscut-bin |
| `50-no-autologin.sh` | disable GDM/SDDM autologin (all desktops) |
| `60-desktop-extras.sh` | GNOME: gnome-tweaks, extension-manager |
| `sync-check.sh` | post-sync sanity check |

## Syncing with upstream (long-term workflow)

Upstream lives at `Kumar-Jy/Nabu-arch-images`, default branch `non-atomic-7.3.y`.
**Never push anything to that repository.**

```bash
# 1. add upstream once
git remote add upstream https://github.com/Kumar-Jy/Nabu-arch-images.git

# 2. update the working branch (wdgu-custom)
git checkout wdgu-custom
git fetch upstream
git merge upstream/non-atomic-7.3.y   # or: git rebase upstream/non-atomic-7.3.y

# 3. if build-installers.yml conflicts, resolve by taking upstream's file
#    and re-inserting ONLY the four hook blocks (see markers above).
#    create-release.yml: take upstream, re-apply the wdgu credentials tweak.

# 4. verify
bash custom/sync-check.sh

# 5. push to YOUR repo only
git push origin wdgu-custom
```

What should conflict on a typical sync:

- `build-installers.yml` — only if upstream reorders steps around the hook points
- `create-release.yml` — only the credentials block

What should NOT conflict (always take upstream wholesale):
`base/ gnome/ plasma/ hyprland/ installer/ bin/ DBKP/ META-INF/ scripts/` and all docs.

## Design notes

- **Username compat**: upstream `hyprland/` and `plasma/` overlay scripts hardcode
  `/home/user` and `chown user:user`. `30-user.sh` keeps a symlink
  `/home/user -> /home/wdgu` plus a locked alias account `user` (same uid/gid),
  so upstream code works unmodified and only `wdgu` is a real login entry.
- **JACK conflict**: `20-base-packages.sh` pre-installs `pipewire-jack` with
  `--ask=4` so upstream's desktop install commands never hit the provider prompt.
- **Kernel**: upstream's `kernel_version` input default is kept (no pin). Override
  at workflow-dispatch time if a specific version is needed.
- **SSH**: upstream disables sshd; `20-base-packages.sh` re-enables it.
