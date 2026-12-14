-- Window geometry, shadow and blur.
local P = require("kiri.palette")

hl.config({
    general = {
        gaps_in     = P.gap_in,
        gaps_out    = P.gap_out,
        border_size = P.border,
        col = {
            active_border   = P.border_active,
            inactive_border = P.border_inactive,
        },
        layout                  = "dwindle",
        resize_on_border        = true,
        extend_border_grab_area = 10,
        hover_icon_on_border    = true,
        allow_tearing           = false,
    },

    decoration = {
        rounding       = P.radius_md,
        rounding_power = 2,
        active_opacity   = 1.0,  -- apps stay opaque; glass comes from apps that
        inactive_opacity = 1.0,  -- draw translucency themselves (kitty) and the shell
        dim_inactive     = false,

        shadow = {
            enabled        = true,
            range          = 20,
            render_power   = 3,
            color          = P.shadow,
            color_inactive = P.shadow_inactive,
            offset         = { 0, 6 },
        },

        blur = {
            enabled           = true,
            size              = 7,
            passes            = 3,
            noise             = 0.018,  -- paper grain
            contrast          = 0.92,
            brightness        = 0.82,
            vibrancy          = 0.12,
            new_optimizations = true,
            xray              = false,
            popups            = true,
            special           = false,
        },
    },

    dwindle = {
        preserve_split = true,
        force_split    = 2,  -- new windows open right / below
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = P.background,  -- shown before the wallpaper loads
        vrr                      = 0,              -- off: fullscreen VRR (2) flickered in games and Discord screen share on this LG UltraGear (48–165 Hz) + NVIDIA; fixed 165 Hz everywhere
        mouse_move_enables_dpms  = true,
        key_press_enables_dpms   = true,
        animate_manual_resizes   = false,
        focus_on_activate        = false,
        allow_session_lock_restore = true,         -- a crashed hyprlock can be relaunched
    },

    render = {
        -- don't switch the monitor into HDR / wide colour when a fullscreen app (a browser
        -- video) asks for it: the LG panel runs 8-bit sRGB, so the switch only cost a
        -- black-screen modeset on entering and leaving fullscreen, plus a warning
        cm_auto_hdr = 0,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})
