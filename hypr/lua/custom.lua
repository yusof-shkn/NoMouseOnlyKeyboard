-- Your custom keybindings (1:1 port of conf/custom.conf).
-- Loaded last, so anything here overrides the ML4W defaults.
-- (custom.conf's exec-once and touchpad setting live in autostart.lua / input.lua)

local mainMod = "SUPER"
local HYPRSCRIPTS = "~/.config/hypr/scripts"

local function exec(cmd) return hl.dsp.exec_cmd(cmd) end
-- A failing hl.bind would abort the rest of the config; skip just that bind.
local function bind(keys, action, opts)
    local ok, err = pcall(hl.bind, keys, action, opts)
    if not ok then print("custom.lua: skipped bind '" .. keys .. "': " .. tostring(err)) end
end

-- Apps
-- App launcher / search: SUPER+D -> SUPER+Tab (2026-12-01) -> SUPER+I (2026-12-04). SUPER+D and SUPER+Tab are free.
bind(mainMod .. " + I", exec(HYPRSCRIPTS .. "/launcher.sh"),            { description = "App launcher (search)" })
-- File manager: SUPER+E (keybindings.lua) -> SUPER+R (2026-12-01) -> SUPER+U (2026-12-04) -> SUPER+K (2026-12-07).
-- SUPER+R and SUPER+U are free.
bind(mainMod .. " + K", exec("~/.config/ml4w/settings/filemanager.sh"),   { description = "Open the filemanager" })
bind(mainMod .. " + C", exec("code"),                                     { description = "VSCode" })
bind(mainMod .. " + W", exec("~/.config/ml4w/settings/browser.sh"),       { description = "Browser" })
-- Cast / screen sharing (was SUPER+K like Win+K on Windows; SUPER+J since 2026-12-07)
-- Using Flatpak build: native pacman build crashes (abort in libpulse.so.0,
-- see journalctl) a few seconds into any WFD/Miracast session on pipewire-pulse.
bind(mainMod .. " + J", exec("flatpak run org.gnome.NetworkDisplays"),    { description = "Cast screen" })
bind(mainMod .. " + L", exec("hyprlock"),                                 { description = "Lock screen" })

-- Alt+P — focus the scrcpy/phone window
bind("ALT + p", hl.dsp.focus({ window = "title:scrcpy" }),     { description = "Focus phone window (title)" })
bind("ALT + p", hl.dsp.focus({ window = "class:^(scrcpy)$" }), { description = "Focus phone window (class)" })

-- Phone OTG: SUPER+O -> SUPER+SHIFT+O (2026-12-07, SUPER+O is now "next desktop")
bind(mainMod .. " + SHIFT + O", exec(HYPRSCRIPTS .. "/toggle-phone-otg.sh"), { description = "Toggle phone OTG" })
bind(mainMod .. " + Z", exec(HYPRSCRIPTS .. "/plover-toggle.sh"),    { description = "Plover steno toggle" })

-- Alt+Space — cycle between windows
bind("ALT + Space", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end, { description = "Cycle between windows" })

-- Window resizing: Alt+- smaller, Alt+= bigger
bind("ALT + minus", hl.dsp.window.resize({ x = -50, y = -50, relative = true }), { repeating = true, description = "Make window smaller" })
bind("ALT + equal", hl.dsp.window.resize({ x = 50,  y = 50,  relative = true }), { repeating = true, description = "Make window bigger" })

-- Cursor movement (keyboard mouse control) — hold to move, release to stop
local cursor_keys = {
    { key = "i", dir = "up" },
    { key = "k", dir = "down" },
    { key = "j", dir = "left" },
    { key = "l", dir = "right" },
    { key = "w", dir = "lclick" }, -- hold left click (hold and move to drag)
    { key = "r", dir = "rclick" }, -- hold right click
}
for _, c in ipairs(cursor_keys) do
    bind("ALT + " .. c.key, exec(HYPRSCRIPTS .. "/cursor-send.sh press:" .. c.dir),   { repeating = true, description = "Cursor " .. c.dir .. " (press)" })
    bind("ALT + " .. c.key, exec(HYPRSCRIPTS .. "/cursor-send.sh release:" .. c.dir), { release = true,   description = "Cursor " .. c.dir .. " (release)" })
end

-- Scrolling: Alt+E up, Alt+D down, Alt+F right, Alt+S left
local scroll_keys = { e = "Up", d = "Down", f = "Right", s = "Left" }
for key, arrow in pairs(scroll_keys) do
    bind("ALT + " .. key, hl.dsp.send_shortcut({ mods = "", key = arrow, window = "activewindow" }), { repeating = true, description = "Scroll " .. arrow })
end

-- Window swapping / pinning / moving
bind("ALT + h", hl.dsp.window.swap({ next = true }), { description = "Swap with next window" })
bind("ALT + y", hl.dsp.window.pin(),                 { description = "Pin window (keep on all workspaces)" })
bind(mainMod .. " + CTRL + left",  hl.dsp.window.move({ direction = "l" }), { description = "Move window left" })
bind(mainMod .. " + CTRL + right", hl.dsp.window.move({ direction = "r" }), { description = "Move window right" })

-- Virtual desktops (2026-12-07, lua/desktops.lua): every desktop has its own workspaces 1..10.
-- All workspace keys below act inside the current desktop.
local desktops = require("lua.desktops")

-- Workspace switching: Alt+U previous, Alt+O next, Super+Number jump (inside this desktop)
bind("ALT + u", function() desktops.step(-1) end, { description = "Previous workspace" })
bind("ALT + o", function() desktops.step(1) end,  { description = "Next workspace" })
for i = 1, 10 do
    bind(mainMod .. " + " .. (i % 10),           function() desktops.focus(i) end, { description = "Workspace " .. i })
    bind(mainMod .. " + SHIFT + " .. (i % 10),   function() desktops.move(i) end,  { description = "Move window to workspace " .. i })
end

-- Move window to workspace (inside this desktop)
bind("ALT + SHIFT + u",          function() desktops.step(-1, true) end, { description = "Move window to previous workspace" })
bind("ALT + SHIFT + o",          function() desktops.step(1, true) end,  { description = "Move window to next workspace" })
bind(mainMod .. " + ALT + left",  function() desktops.step(-1, true) end, { description = "Move window to previous workspace" })
bind(mainMod .. " + ALT + right", function() desktops.step(1, true) end,  { description = "Move window to next workspace" })

-- Desktops: Super+Ctrl+Number go to desktop N, Super+U / Super+O previous / next desktop,
-- Super+Ctrl+Shift+Number send the active window to desktop N (you stay here).
for d = 1, 9 do
    bind(mainMod .. " + CTRL + " .. d,         function() desktops.go(d) end,   { description = "Desktop " .. d })
    bind(mainMod .. " + CTRL + SHIFT + " .. d, function() desktops.send(d) end, { description = "Send window to desktop " .. d })
end
bind(mainMod .. " + U", function() desktops.shift(-1) end, { description = "Previous desktop" })
bind(mainMod .. " + O", function() desktops.shift(1) end,  { description = "Next desktop" })

-- Keyboard pointer (wl-kbptr): SUPER+M or Alt+M, floating mode (auto-detect targets).
-- SUPER+M added 2026-12-01; it used to be "Maximize Window" (commented out in keybindings.lua).
bind(mainMod .. " + M", exec(HYPRSCRIPTS .. "/wl-kbptr-toggle.sh"), { description = "Keyboard pointer" })
bind("ALT + M", exec(HYPRSCRIPTS .. "/wl-kbptr-toggle.sh"), { description = "Keyboard pointer" })

-- TV remote (Hisense TV, `tv` command in ~/.local/bin, service tvremote): SUPER+D opens a full-screen
-- keyboard remote: typing goes into the TV's search box, arrows/Enter/Esc move, Ctrl keys do the rest
-- (Ctrl+Q closes). Added 2026-12-05.
bind(mainMod .. " + D", exec("~/.local/bin/tv-remote-window"), { description = "TV remote" })

-- Download mode (toggle sleep/suspend inhibition)
bind(mainMod .. " + N", exec(HYPRSCRIPTS .. "/download-mode.sh"), { description = "Download mode" })
-- Screenshot
-- 2026-12-06: own 2-choice menu (Selection / Full Screen), immediate + copy only. Old ML4W menu: screenshot.sh
bind(mainMod .. " + P", exec(HYPRSCRIPTS .. "/screenshot-quick.sh"), { description = "Screenshot (copy)" })
-- 2026-12-06: OCR text, QR scan, color picker, screen recording (press again to stop recording)
bind(mainMod .. " + SHIFT + P", exec(HYPRSCRIPTS .. "/screen-tools.sh"), { description = "Screen tools" })

-- Chrome instances
for i = 1, 3 do
    bind(mainMod .. " + F" .. i,
        exec("google-chrome-stable --user-data-dir=/tmp/chrome-user" .. i .. " --new-window"),
        { description = "Chrome instance " .. i })
end
