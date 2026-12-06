#!/usr/bin/env bash
# SUPER+P: one menu with two choices (Up/Down + Enter, Esc cancels).
# Always immediate, always copied to the clipboard (no file saved).

sel="Capture Selection"
full="Capture Full Screen"

choice=$(printf '%s\n%s\n' "$sel" "$full" | rofi -dmenu -replace \
    -config ~/.config/rofi/config-screenshot.rasi \
    -i -no-show-icons -no-custom -l 2 -p "Screenshot" -selected-row 0 \
    -theme-str 'element selected.normal { background-color: @primary; text-color: @on-primary; }')

# let the rofi window close so it is not in the shot
sleep 0.2

case "$choice" in
    "$sel")  grimblast --notify --freeze copy area ;;
    "$full") grimblast --notify copy screen ;;
esac
