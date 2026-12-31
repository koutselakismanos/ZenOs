#!/usr/bin/env bash
# Removes what install.sh and `zen theme` added, and restores the newest backups. Packages stay installed.
set -euo pipefail

REPO="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
if [ "$(id -u)" -eq 0 ]; then echo "Run this as your normal user, not root." >&2; exit 1; fi
shopt -s nullglob

for dest in "$CONFIG/hypr" "$CONFIG/quickshell/desk" "$HOME/.local/bin/zen"; do
    if ! { [ -L "$dest" ] && [[ $(readlink "$dest") == "$REPO"/* ]]; }; then
        echo "Left alone (not a link into this repo): $dest"
        continue
    fi
    rm "$dest"
    echo "Removed link $dest"
    backups=("$dest".backup-*)   # sorted by name, so the last is the newest
    if [ ${#backups[@]} -gt 0 ]; then
        mv -T "${backups[-1]}" "$dest"
        echo "Restored ${backups[-1]}"
    fi
done
if command -v python3 >/dev/null 2>&1; then
    "$REPO/bin/zen-theme" --remove
    echo "Removed the colours given to other apps"
fi
hypr_apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications/hyprland-mimeapps.list"
if [ -L "$hypr_apps" ] && [ "$(readlink "$hypr_apps")" = /usr/share/applications/gnome-mimeapps.list ]; then
    rm "$hypr_apps"
    echo "Removed link $hypr_apps"
fi
echo "Packages and your settings in $CONFIG/zen were not removed."
