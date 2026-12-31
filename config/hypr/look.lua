local prefs = require("prefs")

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.config({
    general = {
        gaps_in = prefs.gap // 2,
        gaps_out = prefs.gap,
        border_size = 1,
        col = { active_border = "rgba(eceff34d)", inactive_border = "rgba(e2ebfa1f)" },
        resize_on_border = true,
        layout = "dwindle",
    },
    dwindle = { preserve_split = true },
    decoration = {
        rounding = prefs.radius,
        -- The window you use is lifted; the others sit back.
        shadow = { enabled = true, range = 40, render_power = 3, offset = { 0, 12 }, color = "rgba(04081299)", color_inactive = "rgba(04081240)" },
        dim_inactive = true,
        dim_strength = 0.06,
        dim_special = 0.35,
        blur = { enabled = true, size = 8, passes = 3, vibrancy = 0.17 },
    },
    animations = { enabled = true },
    misc = { disable_hyprland_logo = true, force_default_wallpaper = 0, background_color = "rgb(16191f)", focus_on_activate = true },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.curve("out", { type = "bezier", points = { { 0.2, 0.9 }, { 0.2, 1 } } })
-- Windows and workspaces settle like springs: a little past, then back.
hl.curve("window",    { type = "spring", mass = 1, stiffness = 260, damping = 25 })
hl.curve("workspace", { type = "spring", mass = 1, stiffness = 210, damping = 26 })
hl.animation({ leaf = "global",     enabled = true, speed = 3, bezier = "out" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 2.5, spring = "window", style = "popin 96%" })
hl.animation({ leaf = "windows",    enabled = true, speed = 3, spring = "window" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "out", style = "popin 96%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, spring = "workspace", style = "slidefade 12%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2, bezier = "out" })
-- The shell animates itself.
hl.animation({ leaf = "layers",     enabled = false })
hl.animation({ leaf = "fadeLayers", enabled = false })
