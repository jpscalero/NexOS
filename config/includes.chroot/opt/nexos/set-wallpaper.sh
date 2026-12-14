#!/bin/bash
# ============================================================
#  NexOS — XFCE wallpaper setter
#  XFCE stores one property per monitor, so the name of the
#  property cannot be guessed at build time. This script finds
#  every monitor property and points it to the NexOS wallpaper.
# ============================================================
set -u

WALLPAPER="/usr/share/wallpapers/nexos/wallpaper.png"
[ -f "${WALLPAPER}" ] || exit 0

command -v xfconf-query >/dev/null 2>&1 || exit 0

# Properties look like /backdrop/screen0/monitorXXX/workspace0/last-image
for prop in $(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep 'last-image'); do
    xfconf-query -c xfce4-desktop -p "${prop}" -s "${WALLPAPER}" 2>/dev/null || true
done

# If the desktop is still empty, create the property for the default screen
if ! xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -q 'last-image'; then
    xfconf-query -c xfce4-desktop \
        -p /backdrop/screen0/monitor0/workspace0/last-image \
        -n -t string -s "${WALLPAPER}" 2>/dev/null || true
fi

# Style: zoomed (scaled with aspect ratio)
for prop in $(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep 'image-style'); do
    xfconf-query -c xfce4-desktop -p "${prop}" -s 5 2>/dev/null || true
done

exit 0
