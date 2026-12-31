-- Hyprland 0.55 or newer. Start with prefs.lua; the rest is split by subject.
local prefs = require("prefs")

hl.env("XCURSOR_SIZE", "24")
hl.env("DESK_MOD", prefs.mod)   -- so the shell shows the right key
hl.config({
    input = {
        kb_layout = prefs.keyboard,
        kb_options = prefs.keyboard_options,
        follow_mouse = 1,
        touchpad = { natural_scroll = prefs.natural_scroll },
    },
})

require("look")
require("rules")
require("keys")

hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c desk")
    -- Asks for your password when an app needs administrator rights.
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)
