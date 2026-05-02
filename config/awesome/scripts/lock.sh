#!/bin/bash

WALLPAPER="$HOME/.config/awesome/theme/assets/mountain-custom.jpg"
TMPIMG="$HOME/.config/awesome/scripts/lockscreen_cache.png"

# Only regenerate if cache doesn't exist or wallpaper is newer
if [ ! -f "$TMPIMG" ] || [ "$WALLPAPER" -nt "$TMPIMG" ]; then
    convert "$WALLPAPER" \
        -filter Gaussian \
        -blur 0x18 \
        -colorize 10,15,25 \
        "$TMPIMG"
fi

ACCENT="4a6fa5ff"
ACCENT_DIM="2a3a5aff"
FG="c0c8e0ff"
TRANSPARENT="00000000"

i3lock \
    --image="$TMPIMG" \
    --clock \
    --time-str="%H:%M" \
    --date-str="%A, %B %d" \
    --time-font="JetBrainsMono Nerd Font" \
    --date-font="JetBrainsMono Nerd Font" \
    --time-size=52 \
    --date-size=16 \
    --time-color="$FG" \
    --date-color="$ACCENT" \
    --ring-color="$ACCENT_DIM" \
    --ringver-color="$ACCENT" \
    --ringwrong-color="c0392bff" \
    --keyhl-color="$ACCENT" \
    --bshl-color="e67e22ff" \
    --inside-color="$TRANSPARENT" \
    --insidever-color="$TRANSPARENT" \
    --insidewrong-color="$TRANSPARENT" \
    --line-color="$TRANSPARENT" \
    --separator-color="$TRANSPARENT" \
    --verif-text="verifying..." \
    --wrong-text="wrong password" \
    --noinput-text="" \
    --verif-color="$FG" \
    --wrong-color="c0392bff" \
    --radius=40 \
    --ring-width=3 \
    --indicator \
    --time-pos="ix:iy-60" \
    --date-pos="ix:iy-20" \
    --nofork
