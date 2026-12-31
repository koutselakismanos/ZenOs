-- The defaults. Put your own choices in ~/.config/zen/settings.lua, which updates never touch.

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

local prefs = {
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

    -- Push the pointer into a corner of the screen. "workspaces", "windows" (of this app), "apps",
    -- "desktop", or "" for nothing. corners = false turns all four off.
    corners = { top_left = "workspaces", top_right = "windows", bottom_left = "apps", bottom_right = "desktop" },
}

-- Your own settings win. A mistake in that file must not cost you your keys, so it is reported instead.
local path = (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/zen/settings.lua"
local file = io.open(path)
if file then
    local chunk, problem = load(file:read("a"), "@settings.lua")
    file:close()
    local ok, mine = pcall(chunk or function() error(problem, 0) end)
    if ok and type(mine) == "table" then
        for name, value in pairs(mine) do prefs[name] = value end
    else
        prefs.problem = ok and "settings.lua must return a table" or tostring(mine)
    end
end

-- The corners as one line for the shell, which uses its own defaults if this is empty.
local c = prefs.corners == false and {} or prefs.corners
local function word(v) return type(v) == "string" and v or "" end
prefs.corner_line = type(c) ~= "table" and "" or table.concat({ word(c.top_left), word(c.top_right), word(c.bottom_left), word(c.bottom_right) }, ",")

return prefs
