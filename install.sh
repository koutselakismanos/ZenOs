#!/usr/bin/env bash
# Sets up this desktop on Fedora 44/45. Run as your normal user: ./install.sh [--links-only] [--dry-run]
set -euo pipefail

REPO="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
links_only=0 dry=0
for arg in "$@"; do
    case $arg in
        --links-only) links_only=1 ;;
        --dry-run) dry=1 ;;
        *) echo "Usage: ./install.sh [--links-only] [--dry-run]" >&2; exit 2 ;;
    esac
done
if [ "$(id -u)" -eq 0 ]; then echo "Run this as your normal user, not root. It uses sudo when needed." >&2; exit 1; fi

run() { if [ "$dry" = 1 ]; then echo "would run: $*"; else "$@"; fi; }
have() { command -v "$1" >/dev/null 2>&1; }
warn() { echo "WARNING: $*" >&2; }
copr() {
    echo "Enabling COPR $1. This is a community repository, not part of Fedora."
    run sudo dnf copr enable "$1"
}
available() { sudo dnf -q repoquery --available --qf '%{name}\n' "$1" | grep -qx "$1"; }
# Prints the packages among the arguments that are not installed.
missing() {
    local p
    for p in "$@"; do rpm -q --whatprovides "$p" >/dev/null 2>&1 || echo "$p"; done
}
# Succeeds if program $1 reports version $2 or newer.
at_least() {
    local v
    v=$("$1" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n1) || return 1
    [ "$(printf '%s\n' "$2" "$v" | sort -V | head -n1)" = "$2" ]
}

install_packages() {
    local pkgs=(quickshell xdg-desktop-portal-hyprland hyprpolkitagent hyprland-guiutils grim slurp wl-clipboard
        libnotify brightnessctl playerctl wireplumber
        python3 cliphist gvfs                                 # clipboard, files and Trash
        adw-gtk3-theme qt6ct xdg-desktop-portal-gtk)          # one look for other apps
    local need_quickshell=1
    if ! have Hyprland; then
        pkgs=(hyprland "${pkgs[@]}")
        if [ "$dry" = 1 ]; then
            copr lionheartp/Hyprland
            need_quickshell=0
            echo "would use COPR sdegler/hyprland instead if hyprland is not available from that one"
        elif ! { copr lionheartp/Hyprland && available hyprland; }; then
            echo "hyprland is not available from lionheartp/Hyprland, trying sdegler/hyprland."
            run sudo dnf copr disable lionheartp/Hyprland || true
            copr sdegler/hyprland
        else
            need_quickshell=0
        fi
    fi
    # Fedora's own quickshell is an older snapshot. lionheartp/Hyprland has a new one too.
    if ! at_least qs 0.3 && [ "$need_quickshell" = 1 ]; then copr errornointernet/quickshell; fi

    # Views STEP, IGES, STL, 3MF and other 3D files, and draws their thumbnails.
    pkgs+=(f3d)
    if ! { have ghostty || have ptyxis || have foot || have kitty; }; then pkgs+=(foot); fi
    # Nothing missing means no sudo at all.
    local wanted
    mapfile -t wanted < <(missing "${pkgs[@]}")
    if [ ${#wanted[@]} -gt 0 ]; then run sudo dnf install "${wanted[@]}"; fi
    # "install" leaves an older quickshell in place, so upgrade it.
    if have qs && ! at_least qs 0.3; then run sudo dnf upgrade quickshell; fi
}

link() {
    local src=$1 dest=$2 backup
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        echo "Already linked: $dest"
        return
    fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        backup="$dest.backup-$(date +%Y%m%d-%H%M%S)"
        while [ -e "$backup" ] || [ -L "$backup" ]; do sleep 1; backup="$dest.backup-$(date +%Y%m%d-%H%M%S)"; done
        [ "$dry" = 1 ] || echo "Keeping what was at $dest as $backup"
        run mv -T "$dest" "$backup"
    fi
    run mkdir -p "$(dirname "$dest")"
    run ln -s "$src" "$dest"
}

if [ "$links_only" = 0 ]; then install_packages; fi

if [ "$dry" = 0 ]; then
    at_least Hyprland 0.55 || warn "Hyprland 0.55 or newer is needed (missing or too old). The config will not load."
    at_least qs 0.3 || warn "quickshell 0.3 or newer is needed (missing or too old). The shell will not start."
fi

link "$REPO/config/hypr" "$CONFIG/hypr"
link "$REPO/config/quickshell/desk" "$CONFIG/quickshell/desk"
link "$REPO/bin/zen" "$HOME/.local/bin/zen"
if [ ! -e "$CONFIG/zen/settings.lua" ]; then
    run mkdir -p "$CONFIG/zen"
    run cp "$REPO/config/settings.example.lua" "$CONFIG/zen/settings.lua"
fi

# Open pictures, text, folders and so on with the same apps as GNOME does. Your own
# choices in ~/.config/mimeapps.list still come first.
gnome_apps=/usr/share/applications/gnome-mimeapps.list
hypr_apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications/hyprland-mimeapps.list"
if [ -e "$gnome_apps" ] && [ ! -e "$hypr_apps" ] && [ ! -L "$hypr_apps" ]; then
    run mkdir -p "$(dirname "$hypr_apps")"
    run ln -s "$gnome_apps" "$hypr_apps"
fi
# Does nothing until the desktop has run once.
if [ "$dry" = 0 ] && have python3; then "$REPO/bin/zen-theme" || warn "Other apps did not get the desktop's colours."; fi

if [ "$dry" = 1 ]; then echo "Dry run: nothing was changed."; exit 0; fi
echo "Done. Log out, then pick Hyprland from the gear menu on the login screen."
echo "GNOME stays available in the same menu."
