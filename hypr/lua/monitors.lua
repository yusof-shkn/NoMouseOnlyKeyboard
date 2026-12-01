-- Monitor setup with a crash guard.
--
-- nwg-displays writes ~/.config/hypr/monitors.lua. On 2026-09-03 it saved
-- "eDP-1 disabled + HDMI-A-1 mirrors eDP-1", and mirroring a disabled
-- monitor crashed Hyprland. This module loads that file, but any monitor
-- that another monitor mirrors is kept enabled (same fix as monitors.conf).

-- Catch-all so Hyprland always has at least one valid output, even for a
-- monitor not covered below (prevents the "no outputs" crash on hotplug).
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

local specs = {}
local real_monitor = hl.monitor
hl.monitor = function(spec) specs[#specs + 1] = spec end
local ok, err = pcall(require, "monitors")
hl.monitor = real_monitor
if not ok then
    print("monitors.lua could not be loaded: " .. tostring(err))
end

local mirrored = {}
for _, spec in ipairs(specs) do
    if spec.mirror then mirrored[spec.mirror] = true end
end

for _, spec in ipairs(specs) do
    if spec.disabled and mirrored[spec.output] then
        spec.disabled = nil
        spec.mode     = spec.mode or "preferred"
        spec.position = spec.position or "auto"
        spec.scale    = spec.scale or 1
    end
    real_monitor(spec)
end
