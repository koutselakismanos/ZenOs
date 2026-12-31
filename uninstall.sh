#!/usr/bin/env bash
# Removes the links made by install.sh and restores the newest backups. Packages stay installed.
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
echo "Packages and your settings in $CONFIG/zen were not removed."
