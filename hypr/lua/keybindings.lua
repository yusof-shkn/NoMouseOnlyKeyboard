-- Keybindings: 1:1 port of conf/keybindings/fr.conf (ML4W "fr" variation,
-- including your KVM/VNC additions). Your own binds are in lua/custom.lua.
--
-- Like hyprlang, binding the same key twice runs both actions.

local mainMod     = "SUPER"
local HYPRSCRIPTS = "~/.config/hypr/scripts"
local SCRIPTS     = "~/.config/ml4w/scripts"

local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

-- A failing hl.bind raises a Lua error that would abort the rest of the
-- config, so one bad key only skips that bind (and is printed to the log).
local function bind(keys, action, opts)
    local ok, err = pcall(hl.bind, keys, action, opts)
    if not ok then print("keybindings.lua: skipped bind '" .. keys .. "': " .. tostring(err)) end
end

-- Toggle all windows of the active workspace between floating and tiling.
-- Replaces the "workspaceopt allfloat" dispatcher (removed in Hyprland 0.57).
-- Global so scripts can call it: hyprctl eval 'toggle_allfloat()'
function toggle_allfloat()
    local ws = hl.get_active_workspace()
    if not ws then return end
    local windows = hl.get_workspace_windows(ws)
    local any_tiled = false
    for _, w in ipairs(windows) do
        if not w.floating then any_tiled = true break end
    end
    for _, w in ipairs(windows) do
        if w.floating ~= any_tiled then
            hl.dispatch(hl.dsp.window.float({
                window = "address:" .. w.address,
                action = any_tiled and "enable" or "disable",
            }))
        end
    end
end

-- Display zoom (replaces the "hyprctl keyword cursor:zoom_factor" binds)
local function zoom_by(delta)
    return function()
        local z = tonumber(hl.get_config("cursor.zoom_factor")) or 1
        hl.config({ cursor = { zoom_factor = math.max(1, z + delta) } })
    end
end

-- Applications
bind(mainMod .. " + RETURN",     exec("~/.config/ml4w/settings/terminal.sh"),    { description = "Open the terminal" })
bind(mainMod .. " + B",          exec("~/.config/ml4w/settings/browser.sh"),     { description = "Open the browser" })
-- File manager moved to SUPER+U (custom.lua, 2026-12-04); SUPER+E is free.
-- bind(mainMod .. " + E",          exec("~/.config/ml4w/settings/filemanager.sh"), { description = "Open the filemanager" })
bind(mainMod .. " + CTRL + E",   exec("~/.config/ml4w/settings/emojipicker.sh"), { description = "Open the emoji picker" })
bind(mainMod .. " + CTRL + C",   exec("~/.config/ml4w/settings/calculator.sh"),  { description = "Open the calculator" })
bind(mainMod .. " + SHIFT + mouse_down", zoom_by(0.5),  { description = "Increase display zoom" })
bind(mainMod .. " + SHIFT + mouse_up",   zoom_by(-0.5), { description = "Decrease display zoom" })
bind(mainMod .. " + SHIFT + Z", function() hl.config({ cursor = { zoom_factor = 1 } }) end, { description = "Reset display zoom" })

-- Windows
bind(mainMod .. " + Q",         hl.dsp.window.close(), { description = "Kill active window" })
bind(mainMod .. " + SHIFT + Q", exec("hyprctl activewindow | grep pid | tr -d 'pid:' | xargs kill"), { description = "Quit active window and all open instances" })
bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen" }), { description = "Set active window to fullscreen" })
-- SUPER+M is the keyboard pointer now (custom.lua, 2026-12-01). SUPER+F still does fullscreen.
-- bind(mainMod .. " + M",         hl.dsp.window.fullscreen({ mode = "maximized" }),  { description = "Maximize Window" })
bind(mainMod .. " + T",         hl.dsp.window.float({ action = "toggle" }),       { description = "Toggle active window into floating mode" })
bind(mainMod .. " + SHIFT + T", toggle_allfloat,                                  { description = "Toggle all windows into floating mode" })
-- togglesplit / swapsplit (SUPER+J / SUPER+K) stay removed, as in fr.conf
bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }),  { description = "Move focus left" })
bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "Move focus right" })
bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }),    { description = "Move focus up" })
bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }),  { description = "Move focus down" })
bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Move window with the mouse" })
bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window with the mouse" })
bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 100,  y = 0,    relative = true }), { description = "Increase window width with keyboard" })
bind(mainMod .. " + SHIFT + left",  hl.dsp.window.resize({ x = -100, y = 0,    relative = true }), { description = "Reduce window width with keyboard" })
bind(mainMod .. " + SHIFT + down",  hl.dsp.window.resize({ x = 0,    y = 100,  relative = true }), { description = "Increase window height with keyboard" })
bind(mainMod .. " + SHIFT + up",    hl.dsp.window.resize({ x = 0,    y = -100, relative = true }), { description = "Reduce window height with keyboard" })
bind(mainMod .. " + G", hl.dsp.group.toggle(), { description = "Toggle window group" })
-- 2026-12-06 off: clashed with custom.lua -- bind(mainMod .. " + ALT + left",  hl.dsp.window.swap({ direction = "l" }), { description = "Swap tiled window left" })
-- 2026-12-06 off: clashed with custom.lua -- bind(mainMod .. " + ALT + right", hl.dsp.window.swap({ direction = "r" }), { description = "Swap tiled window right" })
bind(mainMod .. " + ALT + up",    hl.dsp.window.swap({ direction = "u" }), { description = "Swap tiled window up" })
bind(mainMod .. " + ALT + down",  hl.dsp.window.swap({ direction = "d" }), { description = "Swap tiled window down" })
bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end, { repeating = true, description = "Cycle between windows" })

-- Actions
bind(mainMod .. " + CTRL + R",      exec("hyprctl reload"),                          { description = "Reload Hyprland configuration" })
bind(mainMod .. " + SHIFT + A",     exec(HYPRSCRIPTS .. "/toggle-animations.sh"),    { description = "Toggle animations" })
bind(mainMod .. " + PRINT",         exec(HYPRSCRIPTS .. "/screenshot-quick.sh"),           { description = "Take a screenshot" })
bind(mainMod .. " + SHIFT + S",     exec(HYPRSCRIPTS .. "/screenshot-quick.sh"),           { description = "Take a screenshot" })
bind(mainMod .. " + CTRL + Q",      exec("~/.config/ml4w/scripts/ml4w-wlogout.sh"),  { description = "Start wlogout" })
bind(mainMod .. " + SHIFT + W",     exec("waypaper --random"),                       { description = "Change the wallpaper" })
bind(mainMod .. " + CTRL + W",      exec("waypaper"),                                { description = "Open wallpaper selector" })
bind(mainMod .. " + ALT + W",       exec(HYPRSCRIPTS .. "/wallpaper-automation.sh"), { description = "Start random wallpaper script" })
bind(mainMod .. " + CTRL + RETURN", exec("~/.config/hypr/scripts/launcher.sh"),      { description = "Open application launcher" })
bind(mainMod .. " + CTRL + K",      exec(HYPRSCRIPTS .. "/keybindings.sh"),          { description = "Show keybindings" })
bind(mainMod .. " + SHIFT + B",     exec("~/.config/waybar/launch.sh"),              { description = "Reload waybar" })
bind(mainMod .. " + CTRL + B",      exec("~/.config/waybar/toggle.sh"),              { description = "Toggle waybar" })
bind(mainMod .. " + SHIFT + R",     exec(HYPRSCRIPTS .. "/loadconfig.sh"),           { description = "Reload hyprland config" })
bind(mainMod .. " + V",             exec(SCRIPTS .. "/ml4w-cliphist"),               { description = "Open clipboard manager" })
bind(mainMod .. " + CTRL + T",      exec("~/.config/waybar/themeswitcher.sh"),       { description = "Open waybar theme switcher" })
bind(mainMod .. " + CTRL + S",      exec("flatpak run com.ml4w.settings"),           { description = "Open ML4W Settings app" })
bind(mainMod .. " + ALT + G",       exec(HYPRSCRIPTS .. "/gamemode.sh"),             { description = "Toggle game mode" })

-- Remote desktop / KVM
bind(mainMod .. " + SHIFT + V", exec(HYPRSCRIPTS .. "/vnc-server-toggle.sh"), { description = "Mode 1: share THIS screen (VNC server)" })
bind(mainMod .. " + SHIFT + C", exec(HYPRSCRIPTS .. "/vnc-viewer-toggle.sh"), { description = "Mode 1: view PEER screen (VNC viewer)" })
bind(mainMod .. " + SHIFT + K", exec(HYPRSCRIPTS .. "/kvm-toggle.sh"),        { description = "Mode 2: input-only KVM (lan-mouse)" })
-- Edge jump for lan-mouse switching (matches laptop 1). Laptop 1 is the LEFT neighbor.
bind("ALT + SHIFT + J", hl.dsp.cursor.move({ x = 0,    y = 540 }), { description = "Switch kbd/mouse to laptop 1 (left edge)" })
bind("ALT + SHIFT + L", hl.dsp.cursor.move({ x = 1919, y = 540 }), { description = "Right edge (no neighbor on laptop 2; kept for parity)" })

bind(mainMod .. " + CTRL + L",     exec("~/.config/hypr/scripts/power.sh lock"),          { description = "Lock screen" })
bind(mainMod .. " + SHIFT + H",    exec(HYPRSCRIPTS .. "/hyprshade.sh"),                  { description = "Launch Hyprshade" })
-- 2026-12-06 off: clashed with custom.lua -- bind(mainMod .. " + CTRL + right", exec("~/.config/ml4w/scripts/ml4w-sidepad"),           { description = "Open Sidepad" })
-- 2026-12-06 off: clashed with custom.lua -- bind(mainMod .. " + CTRL + left",  exec("~/.config/ml4w/scripts/ml4w-sidepad --hide"),    { description = "Close Sidepad" })
bind(mainMod .. " + S",            exec("~/.config/ml4w/scripts/ml4w-sidepad --init"),    { description = "Init Sidepad" })
-- 2026-12-06 off: clashed with the screenshot key -- bind(mainMod .. " + SHIFT + S",    exec("~/.config/ml4w/scripts/ml4w-sidepad --select"),  { description = "Select Sidepad" })

-- Workspaces (AZERTY number row, as in fr.conf)
-- 2026-12-07: all workspace keys act inside the current virtual desktop (lua/desktops.lua).
local desktops = require("lua.desktops")
local azerty = { "ampersand", "eacute", "quotedbl", "apostrophe", "parenleft",
                 "minus", "egrave", "underscore", "ccedilla", "agrave" }
for i = 1, 10 do
    local key = azerty[i]
    bind(mainMod .. " + " .. key,            function() desktops.focus(i) end, { description = "Open workspace " .. i })
    bind(mainMod .. " + SHIFT + " .. key,    function() desktops.move(i) end,  { description = "Move active window to workspace " .. i })
    bind(mainMod .. " + CTRL + " .. key,     function() hl.dispatch(exec(HYPRSCRIPTS .. "/moveTo.sh " .. desktops.id(i))) end,
                                                                                { description = "Move all windows to workspace " .. i })
end
-- SUPER+Tab is free (app launcher moved to SUPER+I in custom.lua, 2026-12-04). Use SUPER+scroll for next workspace.
-- bind(mainMod .. " + Tab",          hl.dsp.focus({ workspace = "m+1" }),   { description = "Open next workspace" })
bind(mainMod .. " + SHIFT + Tab",  function() desktops.cycle(-1) end, { description = "Open previous workspace" })
bind(mainMod .. " + mouse_down",   function() desktops.cycle(1) end,  { description = "Open next workspace" })
bind(mainMod .. " + mouse_up",     function() desktops.cycle(-1) end, { description = "Open previous workspace" })
bind(mainMod .. " + CTRL + down",  function() desktops.empty() end,   { description = "Open the next empty workspace" })

-- Fn keys
bind("XF86MonBrightnessUp",   exec("brightnessctl -q s +10%"),                         { description = "Increase brightness by 10%" })
bind("XF86MonBrightnessDown", exec("brightnessctl -q s 10%-"),                         { description = "Reduce brightness by 10%" })
bind("XF86AudioRaiseVolume",  exec("pactl set-sink-volume @DEFAULT_SINK@ +5%"),        { description = "Increase volume by 5%" })
bind("XF86AudioLowerVolume",  exec("pactl set-sink-volume @DEFAULT_SINK@ -5%"),        { description = "Reduce volume by 5%" })
bind("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),      { description = "Toggle mute" })
bind("XF86AudioPlay",         exec("playerctl play-pause"),                            { description = "Audio play pause" })
bind("XF86AudioPause",        exec("playerctl pause"),                                 { description = "Audio pause" })
bind("XF86AudioNext",         exec("playerctl next"),                                  { description = "Audio next" })
bind("XF86AudioPrev",         exec("playerctl previous"),                              { description = "Audio previous" })
bind("XF86AudioMicMute",      exec("pactl set-source-mute @DEFAULT_SOURCE@ toggle"),   { description = "Toggle microphone" })
bind("XF86Calculator",        exec("~/.config/ml4w/settings/calculator.sh"),           { description = "Open calculator" })
-- fr.conf's "XF86Lock" bind is dropped: no such XKB key exists, it never fired
bind("XF86Tools",             exec("alacritty --class dotfiles-floating -e ~/.config/ml4w/apps/ML4W_Dotfiles_Settings-x86_64.AppImage"), { description = "Open ML4W Settings app" })
bind("code:238",              exec("brightnessctl -d smc::kbd_backlight s +10"),       { description = "Keyboard backlight up" })
bind("code:237",              exec("brightnessctl -d smc::kbd_backlight s 10-"),       { description = "Keyboard backlight down" })
