# desk

A desktop for Fedora: a Hyprland config written in Lua (0.55 or newer) and a shell for it written with Quickshell (0.3 or newer). The shell provides the bar, dock, launcher, workspace overview, app switcher, notifications, on-screen key hints, hot corners, a screenshot tool, a clipboard that remembers, and recent files and Trash in the dock.

Checked on Fedora 45: the installer on Intel and AMD, and the whole desktop on ARM in UTM on an M1 Mac. It has not run directly on a computer yet.

In UTM on a Mac, use QEMU with hardware OpenGL, set Renderer Backend to Apple Core OpenGL (otherwise the bar icons break), and set `mod = "ALT"` in `~/.config/zen/settings.lua`, because macOS keeps Command+Space and Command+Tab.

## Try it

On Fedora 44 or 45, as your normal user:

    ./install.sh --dry-run    # see what it would do
    ./install.sh

It installs packages (some from community COPR repositories, and dnf asks before going ahead), including F3D for CAD and 3D files, and links the two config folders into `~/.config`. dnf also asks you to accept the signing key of the community repository. Anything already there is renamed to `<name>.backup-<date>-<time>`.

Then log out, open the gear menu on the login screen and choose Hyprland. GNOME stays in the same menu as your way back. To leave Hyprland, open the launcher and choose Log out.

Keep this folder where it is, because `~/.config` points into it. Use `./install.sh --links-only` to skip the packages. `./uninstall.sh` removes the links and the colours given to other apps, and restores the newest backup. It leaves packages installed.

## Update

    zen update     # get the newest version and use it, open windows stay open
    zen back       # return to the version before the last update
    zen version

If a step fails, for example because the installer could not get your password, `zen update` says which and tries it again next time.

Your own choices live in `~/.config/zen/settings.lua`. Updates never touch that file.

## Look

Choose light or dark and one of four wallpapers in the launcher or the clock panel.
GTK, Qt and terminal apps follow, through `zen theme`, which the desktop runs for you.
It writes its own `zen` files and adds one marked line to include them, so your own settings in those files still win.
The GTK colours and the light or dark choice also apply if you log in to GNOME.
Images, documents and folders open in the same apps as in GNOME, unless you choose others.

## Keys

Mod is the Windows key.

| Key | What it does |
| --- | --- |
| Tap Mod | All workspaces (or close what is open) |
| Hold Mod | Show the key for every window and button |
| Mod + 1 to 9 | Go to workspace |
| Mod + Shift + 1 to 9 | Send window to workspace |
| Mod + scroll | Next or previous workspace |
| Three finger swipe sideways | Change workspace |
| Mod + minus | Scratchpad |
| Mod + Shift + minus | Tuck window into the scratchpad |
| Mod + arrows | Move focus |
| Mod + Shift + arrows | Swap windows |
| Mod + A, S, G, H, L, W, R, U | Focus the window showing that letter |
| Mod + Q | Close window |
| Mod + F | Fill the space |
| Mod + Shift + F | Full screen |
| Mod + V | Float or tile |
| Mod + left drag | Move window |
| Mod + right drag | Resize window |
| Mod + Space | Launcher |
| Mod + Tab, Mod + Shift + Tab | Switch app, forward or back |
| Mod + ` , Mod + Shift + ` | Switch this app's windows, forward or back |
| Mod + N | Notifications |
| Mod + M | How the computer is doing |
| Mod + D | Calendar, sound and Wi-Fi |
| Mod + Return, Mod + T | New terminal |
| Mod + O | Files |
| Mod + B | Browser |
| Mod + Shift + S | Screenshot tools: area, window or screen |
| Print | Screenshot of the screen |
| Mod + Shift + V | What you copied |
| Mod + Shift + D | Show the desktop |

## Hot corners

Hold the pointer in a corner of the screen: top left shows all workspaces, top right this app's windows, bottom left all apps, bottom right the desktop. Do it again to go back.

Volume, mute and brightness keys on a laptop work as usual.

## Changing things

Edit `~/.config/zen/settings.lua`: the Mod key, terminal, file manager, browser, tiled or free windows, gaps, corner radius, hot corners, keyboard layout and touchpad scrolling. Run `hyprctl reload` afterwards. Every choice and its default is in `config/hypr/prefs.lua`.

## Layout

    config/hypr/hyprland.lua    entry point, starts the shell
    config/hypr/prefs.lua       the defaults for your settings
    config/hypr/keys.lua        keys and gestures
    config/hypr/look.lua        gaps, shadows, blur, animation
    config/hypr/rules.lua       window rules
    config/hypr/screenshot.sh   screenshots
    config/quickshell/desk/     the shell: one folder per part, plus core, services and assets

## Checking it

    qs -c desk log                                     # what the shell printed
    hyprctl configerrors                               # problems in the Hyprland config
    qs -c desk ipc call desk run "launcher toggle"     # open the launcher without a key

## Not built yet

- Settings app
- Quick ask
- Who needs you
- Lock screen
- Quick Look (Space on a file shows a preview)
- Own title bars
