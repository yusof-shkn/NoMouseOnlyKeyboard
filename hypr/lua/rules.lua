-- Window and layer rules (from conf/ml4w.conf;
-- conf/windowrules/default.conf is empty)

-- swaync: blur behind the notification center and popups
for _, ns in ipairs({ "swaync-control-center", "swaync-notification-window" }) do
    hl.layer_rule({
        name         = ns .. "-blur",
        match        = { namespace = ns },
        blur         = true,
        ignore_alpha = 0.5,
    })
end

local function float_rule(name, match, opts)
    local rule = { name = name, match = match, float = true }
    for k, v in pairs(opts) do rule[k] = v end
    hl.window_rule(rule)
end

-- TV remote (SUPER+D): full screen so it can show the typing box and every shortcut (2026-12-05).
hl.window_rule({ name = "tv-remote", match = { class = "(tv-remote)" }, fullscreen = true })
float_rule("pavucontrol",           { class = "(.*org.pulseaudio.pavucontrol.*)" }, { center = true, pin = true, size = "700 600" })
float_rule("waypaper",              { class = "(.*waypaper.*)" },                   { center = true, pin = true, size = "900 700" })
float_rule("newelle",               { class = "(io.github.qwersyk.Newelle)" },      { center = true, pin = true, size = "1000 700" })
float_rule("ml4w-calendar",         { class = "(com.ml4w.calendar)" },              { move = "21 76", pin = true, size = "400 400" })
float_rule("ml4w-sidebar",          { class = "(com.ml4w.sidebar)" },               { move = "monitor_w-window_w-21 76", pin = true, size = "400 660" })
float_rule("ml4w-welcome",          { class = "(com.ml4w.welcome)" },               { center = true, pin = true, size = "700 600" })
float_rule("ml4w-settings",         { class = "(com.ml4w.settings)" },              { move = "monitor_w*0.5-window_w*0.5 86", pin = true, size = "800 600" })
float_rule("blueman-manager",       { class = "(blueman-manager)" },                { center = true, size = "800 600" })
float_rule("nwg-look",              { class = "(nwg-look)" },                       { center = true, size = "700 600" })
float_rule("nwg-displays",          { class = "(nwg-displays)" },                   { center = true, size = "900 600" })
float_rule("missioncenter",         { class = "(io.missioncenter.MissionCenter)" }, { center = true, pin = true, size = "900 600" })
float_rule("gnome-calculator",      { class = "(org.gnome.Calculator)" },           { center = true, size = "700 600" })
float_rule("hyprland-share-picker", { class = "(hyprland-share-picker)" },          { pin = true, center = true, size = "600 400" })
float_rule("nm-connection-editor",  { class = "(nm-connection-editor)" },           { center = true, size = "800 700" })
float_rule("Picture-in-Picture",    { title = [[^([Pp]icture[-\s]?[Ii]n[-\s]?[Pp]icture)(.*)$]] }, { pin = true, center = true })
float_rule("dotfiles-floating",     { class = "(dotfiles-floating)" },              { center = true, size = "1000 700" })
float_rule("dotfiles-sidepad",      { class = "(dotfiles-sidepad)" },               { pin = true, center = true, size = "1000 700" })
