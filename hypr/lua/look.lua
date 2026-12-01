-- Look and feel, from the ML4W variations that were selected:
--   conf/windows/default.conf, conf/decorations/blur.conf,
--   conf/animations/disabled.conf, conf/layouts/laptop.conf, conf/misc.conf

local colors = require("lua.colors")

hl.config({
    -- windows/default.conf
    general = {
        gaps_in     = 4,
        gaps_out    = 4,
        border_size = 1,
        -- Hacker theme (2026-12-01): flat 1px borders, green on the focused
        -- window, dark grey elsewhere. Was a primary->on_primary gradient.
        col = {
            active_border   = colors.primary,
            inactive_border = colors.outline_variant,
        },
        layout           = "dwindle",
        resize_on_border = true,
    },

    -- decorations/blur.conf
    decoration = {
        rounding           = 0,   -- hacker theme: square corners (was 10)
        active_opacity     = 1.0,
        inactive_opacity   = 0.9,
        fullscreen_opacity = 1.0,
        blur = {
            enabled           = true,
            size              = 3,
            passes            = 4,
            new_optimizations = true,
            ignore_opacity    = true,
            xray              = true,
        },
        shadow = {
            enabled      = false, -- hacker theme: flat, no drop shadow
            range        = 32,
            render_power = 2,
            color        = "rgba(00000050)",
        },
    },

    -- animations/disabled.conf
    animations = {
        enabled = false,
    },

    -- layouts/laptop.conf
    dwindle = {
        preserve_split = true,
    },
    binds = {
        workspace_back_and_forth = false,
        allow_workspace_cycles   = true,
        pass_mouse_when_bound    = false,
    },

    -- misc.conf
    misc = {
        disable_hyprland_logo      = true,
        disable_splash_rendering   = true,
        initial_workspace_tracking = 1,
        on_focus_under_fullscreen  = 1,
        allow_session_lock_restore = true,
    },
})

-- decorations/blur.conf
hl.layer_rule({ name = "waybar-blur", match = { namespace = "waybar" }, blur = true })
