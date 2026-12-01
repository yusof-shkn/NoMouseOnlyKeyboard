#!/usr/bin/env bash
# dpms.sh on|off|toggle — turn the screens on/off.
# Replaces "hyprctl dispatch dpms on/off", which Hyprland 0.57 (Lua config)
# no longer understands. Used by hypridle.conf.
case "$1" in
    on)     action="enable" ;;
    off)    action="disable" ;;
    toggle) action="toggle" ;;
    *) echo "usage: $(basename "$0") on|off|toggle" >&2; exit 1 ;;
esac
hyprctl dispatch "hl.dsp.dpms({ action = \"$action\" })"
