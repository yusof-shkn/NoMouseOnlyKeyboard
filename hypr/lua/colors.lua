-- Material colors for Hyprland.
--
-- matugen still writes ~/.config/hypr/colors.conf ("$primary = rgba(...)")
-- when the wallpaper changes and then runs `hyprctl reload`, so this module
-- simply reads that file. Wallpaper-based colors keep working unchanged.

local colors = {
    -- Fallbacks in case colors.conf is missing or unreadable
    -- (hacker theme palette, see ~/.config/matugen/templates-hacker)
    primary         = "rgba(3ddc84ff)",
    on_primary      = "rgba(04140bff)",
    on_surface      = "rgba(c9d4ceff)",
    outline_variant = "rgba(26302cff)",
}

local f = io.open(os.getenv("HOME") .. "/.config/hypr/colors.conf", "r")
if f then
    for line in f:lines() do
        local name, value = line:match("^%s*%$([%w_]+)%s*=%s*(.-)%s*$")
        if name and value ~= "" and not value:find("%$") then
            colors[name] = value
        end
    end
    f:close()
end

return colors
