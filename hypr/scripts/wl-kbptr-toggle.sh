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
# Failed and printed an error (a normal click or Escape prints nothing)
if [ $status -ne 0 ] && [ -s "$err" ]; then
    notify-send -u critical "Keyboard pointer failed" "$(tail -n 2 "$err")"
fi
rm -f "$err"
