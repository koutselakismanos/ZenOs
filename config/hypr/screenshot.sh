#!/bin/sh
# Saves to Pictures/Screenshots and copies to the clipboard. Usage: screenshot.sh area|screen|keep FILE.png
# "keep" is for the shell's screenshot tool, which has already cut its picture.
# The preview card of the last screenshot should not be in the next one.
[ "$1" = keep ] || { qs -c desk ipc call shot hide >/dev/null 2>&1 && sleep .1; }
dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/Screenshots"
mkdir -p "$dir"
name="$dir/$(date '+%Y-%m-%d %H.%M.%S')"
file="$name.png"
n=2
while [ -e "$file" ]; do file="$name ($n).png"; n=$((n + 1)); done
case "$1" in
    area)
        area=$(slurp -b 04081266 -c ffffffff -w 1) || exit 0
        grim -g "$area" "$file" || exit 1 ;;
    keep) mv -- "$2" "$file" || exit 1 ;;
    *) grim "$file" || exit 1 ;;
esac
wl-copy --type image/png < "$file"
# The shell shows a preview card. Without the shell, a notification says so.
qs -c desk ipc call shot saved "$file" >/dev/null 2>&1 ||
    notify-send -a Screenshot -i "$file" "Screenshot saved" "Copied, and saved in Pictures"
