#!/usr/bin/env bash
# Verify the wdgu custom hooks survived an upstream sync.
# Run from the repository root after merging upstream:
#   bash custom/sync-check.sh
set -euo pipefail

WF=.github/workflows/build-installers.yml
CR=.github/workflows/create-release.yml
ok=0

for marker in wdgu-custom-base wdgu-custom-gnome wdgu-custom-plasma wdgu-custom-hyprland; do
  if ! grep -q "$marker" "$WF"; then
    echo "MISSING hook marker: $marker in $WF" >&2
    ok=1
  fi
done

if ! grep -q 'wdgu' "$CR"; then
  echo "$CR lost the wdgu credentials tweak" >&2
  ok=1
fi

if [ ! -f custom/apply.sh ] || [ ! -f custom/config.env ]; then
  echo "custom layer scripts are incomplete" >&2
  ok=1
fi

if [ "$ok" -eq 0 ]; then
  echo "sync-check: OK — all wdgu custom hooks present"
else
  echo "sync-check: FAILED — re-apply custom hooks (see custom/README.md)" >&2
fi
exit "$ok"
