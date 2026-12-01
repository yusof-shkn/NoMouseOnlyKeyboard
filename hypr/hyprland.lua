--  _   _                  _                 _
-- | | | |_   _ _ __  _ __| | __ _ _ __   __| |
-- | |_| | | | | '_ \| '__| |/ _` | '_ \ / _` |
-- |  _  | |_| | |_) | |  | | (_| | | | | (_| |
-- |_| |_|\__, | .__/|_|  |_|\__,_|_| |_|\__,_|
--        |___/|_|
--
-- Hyprland 0.57 dropped the hyprlang (hyprland.conf) format and only reads
-- this Lua file. Everything below is a 1:1 port of the ML4W 2.11 setup that
-- lived in hyprland.conf + conf/*.conf (ported 2026-11-24).
--
-- The old .conf files are kept untouched as a reference / for a downgrade.
-- NOTE: the ML4W Settings app still edits the old .conf variation files, so
-- its Hyprland variation switches no longer apply. Edit the files in lua/.
--
-- Backup of the pre-port state: ~/.config/hypr-backup-2026-11-24

-- MONITORS (nwg-displays writes monitors.lua / workspaces.lua)
require("lua.monitors")
require("workspaces")

-- ENVIRONMENT
require("lua.environment")

-- INPUT
require("lua.input")

-- AUTOSTART
require("lua.autostart")

-- LOOK AND FEEL (window, decoration, layout, animation, misc)
require("lua.look")

-- KEYBINDINGS (ML4W "fr" variation)
require("lua.keybindings")

-- WINDOW / LAYER RULES (ML4W)
require("lua.rules")

-- CUSTOM (your own binds/settings; loaded last so it overrides everything)
require("lua.custom")
