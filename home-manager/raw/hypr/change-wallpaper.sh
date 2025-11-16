#!/usr/bin/env bash

WALLPAPER_DIR="$HOME/wallpapers/"

CURRENT_WALL=$(hyprctl hyprpaper listloaded | awk '{print $NF}' | xargs basename)

WALLPAPER=$(find "$WALLPAPER_DIR" -type f \
    \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \
    -o -iname "*.bmp" \) ! -name "$CURRENT_WALL" | shuf -n 1)

hyprctl hyprpaper reload ,"$WALLPAPER"
