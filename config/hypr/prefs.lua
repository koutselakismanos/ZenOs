-- The few things you are most likely to change. Save the file and Hyprland reloads it.

local function installed(name)
    for dir in (os.getenv("PATH") or "/usr/bin"):gmatch("[^:]+") do
        local f = io.open(dir .. "/" .. name)
        if f then f:close() return true end
    end
end

-- The first one that is installed wins.
local function first(names)
    for _, cmd in ipairs(names) do
        if installed(cmd:match("^%S+")) then return cmd end
    end
    return names[1]
end

return {
    -- "SUPER" is the Windows key, or Command on a Mac. "ALT" (Option) is handy in a virtual machine on a Mac,
    -- where macOS keeps Command+Space and Command+Tab, but it hides Alt shortcuts inside apps.
    mod = os.getenv("DESK_MOD") or "SUPER",

    terminal = first({ "ghostty", "ptyxis --new-window", "foot", "kitty" }),
    files    = first({ "nautilus --new-window", "dolphin", "thunar" }),
    browser  = first({ "firefox", "chromium", "google-chrome" }),

    -- "tile": windows fill the screen. "natural": windows keep their own size and float.
    windows = "tile",

    gap    = 12,
    radius = 13,

    keyboard = "us",          -- "us,gr" with keyboard_options = "grp:alt_shift_toggle" adds Greek
    keyboard_options = "",
    natural_scroll = true,    -- touchpad scrolls like a Mac
}
