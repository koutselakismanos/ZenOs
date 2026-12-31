local prefs = require("prefs")
local mod = prefs.mod

-- The shell listens for these messages. Nothing has to be started, so keys feel instant.
local function shell(cmd) return hl.dsp.event("desk " .. cmd) end
local function tell(cmd) hl.dispatch(shell(cmd)) end

---- Tap Mod: all workspaces. Hold Mod: every window and button shows its key. ----

local HOLD_MS = 380
local mod_codes = prefs.mod == "ALT" and { [64] = true } or { [133] = true, [134] = true }
local held, used, hinting, timer = false, false, false, nil

local function hide_hints()
    if hinting then hinting = false tell("hints off") end
end

hl.on("input.keyboard.key", function(code, _, state)
    if mod_codes[code] then
        if state == 1 then
            held, used = true, false
            if timer then timer:set_enabled(false) end
            timer = hl.timer(function()
                if held and not used then hinting = true tell("hints on") end
            end, { timeout = HOLD_MS, type = "oneshot" })
        elseif state == 0 and held then
            held = false
            if timer then timer:set_enabled(false) timer = nil end
            if hinting then hide_hints() elseif not used then tell("overview toggle") end
            tell("released")
        end
    elseif held and state == 1 then
        used = true
        hide_hints()
    end
end)

local function key(keys, what, description, flags)
    flags = flags or {}
    flags.description = description
    hl.bind(mod .. " + " .. keys, what, flags)
end

---- Workspaces ----

for n = 1, 9 do
    key(n, hl.dsp.focus({ workspace = n }), "Go to workspace " .. n)
    key("SHIFT + " .. n, hl.dsp.window.move({ workspace = n, follow = false }), "Send window to workspace " .. n)
end
key("mouse_down", function() used = true hl.dispatch(hl.dsp.focus({ workspace = "e+1" })) end, "Next workspace")
key("mouse_up", function() used = true hl.dispatch(hl.dsp.focus({ workspace = "e-1" })) end, "Previous workspace")
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

key("minus", hl.dsp.workspace.toggle_special("pad"), "Scratchpad")
key("SHIFT + minus", hl.dsp.window.move({ workspace = "special:pad", follow = false }), "Tuck window into the scratchpad")

---- Windows ----

for _, d in ipairs({ "left", "right", "up", "down" }) do
    key(d, hl.dsp.focus({ direction = d }), "Focus " .. d)
    key("SHIFT + " .. d, hl.dsp.window.swap({ direction = d }), "Swap " .. d)
end
key("Q", hl.dsp.window.close(), "Close window")
key("F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), "Fill the space")
key("SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), "Full screen")
key("V", hl.dsp.window.float({ action = "toggle" }), "Float or tile")

-- The letters shown on windows while Mod is held, in the shell's order.
for i, letter in ipairs({ "A", "S", "G", "H", "L", "W", "R", "U" }) do
    key(letter, shell("window " .. i), "Focus window " .. letter)
end

-- Hold Mod and drag anywhere on a window.
key("mouse:272", hl.dsp.window.drag(), "Move window", { mouse = true })
key("mouse:273", hl.dsp.window.resize(), "Resize window", { mouse = true })

---- The shell ----

key("Space", shell("launcher toggle"), "Launcher")
key("Tab", shell("switch app 1"), "Switch app", { repeating = true })
key("SHIFT + Tab", shell("switch app -1"), "Switch app back", { repeating = true })
key("grave", shell("switch window 1"), "Switch this app's windows", { repeating = true })
key("SHIFT + grave", shell("switch window -1"), "Switch this app's windows back", { repeating = true })
key("N", shell("pane inbox"), "Notifications")
key("M", shell("pane system"), "How the computer is doing")
key("D", shell("pane clock"), "Calendar, sound and Wi-Fi")
key("SHIFT + D", shell("desktop"), "Show the desktop")
key("SHIFT + V", shell("clipboard"), "What you copied")

---- Apps ----

key("Return", hl.dsp.exec_cmd(prefs.terminal), "New terminal")
key("T", hl.dsp.exec_cmd(prefs.terminal), "New terminal")
key("O", hl.dsp.exec_cmd(prefs.files), "Files")
key("B", hl.dsp.exec_cmd(prefs.browser), "Browser")

local shot = os.getenv("HOME") .. "/.config/hypr/screenshot.sh"
key("SHIFT + S", shell("shot"), "Screenshot")
hl.bind("Print", hl.dsp.exec_cmd(shot .. " screen"), { description = "Screenshot of the screen" })

---- Laptop keys ----

local media = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), media)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), media)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), media)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), media)
