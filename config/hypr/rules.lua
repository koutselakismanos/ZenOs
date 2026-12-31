local prefs = require("prefs")

-- Small utilities float instead of taking half the screen.
hl.window_rule({
    name = "small-windows-float",
    match = { class = "^(org\\.gnome\\.Calculator|org\\.gnome\\.clocks|pavucontrol|org\\.pulseaudio\\.pavucontrol|nm-connection-editor|blueman-manager|org\\.gnome\\.Characters)$" },
    float = true, center = true,
})
hl.window_rule({
    name = "picture-in-picture",
    match = { title = "^(Picture-in-Picture|Picture in picture)$" },
    float = true, pin = true,
})

if prefs.windows == "natural" then
    hl.window_rule({ name = "natural-size", match = { class = ".*" }, float = true, center = true })
end

-- Apps must not maximize themselves out of the layout.
hl.window_rule({ name = "no-self-maximize", match = { class = ".*" }, suppress_event = "maximize" })

hl.layer_rule({ name = "shell-blur", match = { namespace = "^desk-(launcher|switcher)$" }, blur = true, ignore_alpha = 0.6 })
