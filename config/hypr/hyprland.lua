-- Hyprland 0.55 or newer. Start with prefs.lua; the rest is split by subject.
local prefs = require("prefs")

hl.env("XCURSOR_SIZE", "24")
hl.env("DESK_MOD", prefs.mod)   -- so the shell shows the right key
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")   -- so Qt apps take the desktop's colours
hl.env("DESK_CORNERS", prefs.corner_line)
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
    -- The portal only starts once the session target is up, and the shell asks for the portal right away.
    hl.exec_cmd("systemctl --user start hyprland-session.target; exec qs -c desk")
    -- Asks for your password when an app needs administrator rights.
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

if prefs.problem then
    hl.exec_cmd("notify-send 'Your settings were not used' '" .. prefs.problem:gsub("'", "") .. "'")
end
