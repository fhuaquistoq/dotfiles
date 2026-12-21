-- Look and feel configuration
-- Border and group colors are NOT set here: they come from the active Noctalia
-- palette through the generated ~/.config/hypr/noctalia.lua, applied by
-- require("noctalia").apply_theme() at the end of hyprland.lua.

hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        extend_border_grab_area = 10,
        resize_on_border = true,
    },
    decoration = {
        dim_special = 0.3,
        rounding = 8,
        rounding_power = 2,
        active_opacity = 0.95,
        inactive_opacity = 0.85,
        fullscreen_opacity = 1,
        blur = {
            size = 5,
            passes = 4,
            special = true,
        },
    },
})
