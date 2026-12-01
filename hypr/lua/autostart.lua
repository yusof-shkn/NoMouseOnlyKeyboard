-- Autostart (from conf/autostart.conf, conf/cursor.conf, hyprland.conf and
-- the exec-once in conf/custom.conf)

-- Runs once when Hyprland starts ("exec-once")
local startup = {
    -- Environment for xdg-desktop-portal-hyprland
    "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
    -- Cursor
    "hyprctl setcursor Qogir-Dark 14",
    -- Start listeners
    "~/.config/ml4w/listeners.sh --startall",
    -- Polkit
    "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1",
    -- Wallpaper
    "~/.config/hypr/scripts/wallpaper-restore.sh",
    -- Notification daemon
    "swaync",
    -- GTK settings
    "~/.config/hypr/scripts/gtk.sh",
    -- hypridle starts hyprlock
    "hypridle",
    -- cliphist history
    "wl-paste --watch cliphist store",
    -- ML4W autostart (waybar, dock, ...)
    "~/.config/ml4w/scripts/ml4w-autostart",
    -- Always-on input sharing (lan-mouse KVM). Toggle with SUPER+SHIFT+K.
    "lan-mouse daemon",
    -- Autostart cleanup
    "~/.config/hypr/scripts/cleanup.sh",
    -- Cursor daemon (custom.conf)
    "sleep 3 && python3 ~/.config/hypr/scripts/cursor-daemon.py",
}

-- Runs on every config load ("exec"): settings from the ML4W Hyprland Settings app
local function apply_hyprland_settings()
    hl.exec_cmd("~/.config/com.ml4w.hyprlandsettings/hyprctl.sh")
end

-- Global so it can be run by hand: hyprctl eval 'ml4w_autostart()'
function ml4w_autostart()
    for _, cmd in ipairs(startup) do
        hl.exec_cmd(cmd)
    end
    apply_hyprland_settings()
end

hl.on("hyprland.start", ml4w_autostart)
hl.on("config.reloaded", apply_hyprland_settings)
