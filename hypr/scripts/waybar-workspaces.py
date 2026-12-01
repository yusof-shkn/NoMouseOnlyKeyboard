#!/usr/bin/env python3
"""Display-only workspace list for Waybar (hacker theme, 2026-12-01).

Waybar's own hyprland/workspaces buttons always switch workspace on click and
have no option to turn that off. This prints the same numbers (1-5 always,
plus any other workspace that exists) as Pango markup, so the bar only SHOWS
workspaces; switching is keyboard-only (SUPER+1..0).

Updates on Hyprland events from socket2. Used by the "custom/workspaces"
module in ~/.config/waybar/themes/hacker/config.
"""
import json
import os
import socket
import sys

PERSISTENT = 5
COLORS = {
    "active": "#3ddc84",    # focused workspace (green)
    "visible": "#c9d4ce",   # shown on another monitor
    "occupied": "#7f8c86",  # has windows
    "empty": "#4a5651",     # no windows
}
EVENTS = {
    "workspace", "workspacev2", "focusedmon", "focusedmonv2",
    "createworkspace", "createworkspacev2", "destroyworkspace", "destroyworkspacev2",
    "moveworkspace", "moveworkspacev2", "renameworkspace",
    "openwindow", "closewindow", "movewindow", "movewindowv2",
    "monitoradded", "monitoraddedv2", "monitorremoved", "monitorremovedv2",
}

base = os.path.join(os.environ["XDG_RUNTIME_DIR"], "hypr", os.environ["HYPRLAND_INSTANCE_SIGNATURE"])


def query(cmd):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.connect(os.path.join(base, ".socket.sock"))
    s.sendall(("j/" + cmd).encode())
    data = b""
    while chunk := s.recv(65536):
        data += chunk
    s.close()
    return json.loads(data)


def render():
    try:
        workspaces = query("workspaces")
        monitors = query("monitors")
    except (OSError, ValueError):
        return
    focused = next((m["activeWorkspace"]["id"] for m in monitors if m.get("focused")), None)
    visible = {m["activeWorkspace"]["id"] for m in monitors}
    windows = {w["id"]: w.get("windows", 0) for w in workspaces if w["id"] > 0}

    parts = []
    for i in sorted(set(range(1, PERSISTENT + 1)) | set(windows)):
        if i == focused:
            state = "active"
        elif i in visible:
            state = "visible"
        elif windows.get(i, 0) > 0:
            state = "occupied"
        else:
            state = "empty"
        attrs = f"foreground='{COLORS[state]}'"
        if state == "active":
            attrs += f" weight='bold' underline='low' underline_color='{COLORS['active']}'"
        parts.append(f"<span {attrs}>{i}</span>")

    print(json.dumps({"text": "  ".join(parts), "class": "workspaces"}), flush=True)


def main():
    render()
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.connect(os.path.join(base, ".socket2.sock"))
    buf = b""
    while chunk := s.recv(4096):
        buf += chunk
        lines = buf.split(b"\n")
        buf = lines.pop()
        if any(line.split(b">>", 1)[0].decode(errors="replace") in EVENTS for line in lines):
            render()
    sys.exit(1)  # Hyprland went away; Waybar restarts us (restart-interval)


if __name__ == "__main__":
    main()
