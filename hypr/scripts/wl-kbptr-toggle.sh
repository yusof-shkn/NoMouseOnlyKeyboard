#!/bin/bash
# Keyboard pointer toggle (SUPER+M / Alt+M).
# Press once: hints appear on clickable spots. Press again: close it.
# 2026-12-01: toggle by process name instead of a saved PID (a stale PID could
# kill an unrelated program), and show a notification if wl-kbptr fails to
# start (e.g. after an OpenCV update: rebuild it, see README).

if pkill -x wl-kbptr; then
    exit 0
fi

err=$(mktemp)
wl-kbptr -o modes=floating,click -o mode_floating.source=detect 2>"$err"
status=$?
# Only report real failures. wl-kbptr always prints "info:" lines, exits 0 on a
# click or Escape, and gets killed (exit >= 128) when the key is pressed again
# to close it, so: non-zero, not killed, and an actual error line.
if [ $status -ne 0 ] && [ $status -lt 128 ]; then
    msg=$(sed 's/\x1b\[[0-9;]*m//g' "$err" | grep -iE '^err:|error' | tail -n 2)
    [ -n "$msg" ] && notify-send -u normal "Keyboard pointer failed" "$msg"
fi
rm -f "$err"
