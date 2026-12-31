#!/bin/sh
# Saves to Pictures/Screenshots and copies to the clipboard. Usage: screenshot.sh area|screen
dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/Screenshots"
mkdir -p "$dir"
file="$dir/$(date '+%Y-%m-%d %H.%M.%S').png"
if [ "$1" = area ]; then
    area=$(slurp -b 04081266 -c ffffffff -w 1) || exit 0
    grim -g "$area" "$file" || exit 1
else
    grim "$file" || exit 1
fi
wl-copy < "$file"
notify-send -a Screenshot -i "$file" "Screenshot saved" "Copied, and saved in Pictures"
