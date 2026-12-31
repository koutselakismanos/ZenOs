pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland

// Shared state: what is open, workspaces and their titles, windows, and everything Hyprland is asked to do.
Singleton {
    id: root

    // The panel growing out of the bar: "", "clock", "inbox" or "system".
    property string pane: ""
    // The full-screen view: "", "overview", "launcher", "switcher", "appwindows", "shot" or "clipboard".
    property string view: ""
    // True while Mod is held.
    property bool hints: false

    signal switchRequested(string kind, int step)
    signal modReleased()

    readonly property string mod: (Quickshell.env("DESK_MOD") || "SUPER") === "ALT" ? "Alt" : "Super"
    // What each corner of a screen does: top left, top right, bottom left, bottom right. "" is off.
    property var corners: {
        const usual = ["workspaces", "windows", "apps", "desktop"];
        const set = (Quickshell.env("DESK_CORNERS") || "").split(",");
        return set.length === 4 ? set.map((a, i) => a === "" || usual.includes(a) ? a : usual[i]) : usual;
    }
    // Same order as the letters in config/hypr/keys.lua.
    readonly property var letters: ["A", "S", "G", "H", "L", "W", "R", "U"]

    // Right after login Hyprland may not have said which monitor is focused, so use the first until it does.
    readonly property string monitorName: Hyprland.focusedMonitor?.name || Quickshell.screens[0]?.name || ""
    readonly property int current: Hyprland.focusedWorkspace?.id ?? 1
    readonly property var toplevels: Hyprland.toplevels.values
    readonly property var focused: Hyprland.activeToplevel

    // Workspaces the bar shows: 1 up to the last one that is open, holds windows or has a title.
    readonly property int count: {
        let n = Math.min(9, Math.max(1, current));
        for (const t of toplevels) if ((t.workspace?.id ?? 0) > n && t.workspace.id <= 9) n = t.workspace.id;
        for (const k in titles) if (titles[k] && +k > n) n = +k;
        return n;
    }

    property var titles: ({})
    function title(n) { return titles[n] ?? "" }
    function setTitle(n, text) {
        const t = Object.assign({}, titles);
        if (text.trim()) t[n] = text.trim(); else delete t[n];
        titles = t;
        store.setText(JSON.stringify(t));
    }

    function windowsOn(n) { return toplevels.filter(t => t.workspace?.id === n) }
    function box(t) {
        const o = t?.lastIpcObject;
        return o?.at ? { x: o.at[0], y: o.at[1], w: o.size[0], h: o.size[1], floating: !!o.floating } : { x: 0, y: 0, w: 0, h: 0, floating: false };
    }
    // Windows in view, left to right then top to bottom: the order of the letters.
    function visibleWindows() {
        const special = Hyprland.focusedMonitor?.lastIpcObject?.specialWorkspace?.id ?? 0;
        const n = special || current;
        return toplevels.filter(t => t.workspace?.id === n).sort((a, b) => box(a).x - box(b).x || box(a).y - box(b).y);
    }

    function appId(t) { return t?.wayland?.appId || t?.lastIpcObject?.class || "" }
    function entry(t) { return DesktopEntries.heuristicLookup(appId(t)) }
    function appName(t) { return entry(t)?.name || appId(t).split(".").pop() || "Window" }
    // "" when the icon theme has nothing; draw Icons.app instead.
    function appIcon(t) { return iconPath(entry(t)?.icon || appId(t)) }
    function iconPath(name) { return name ? Quickshell.iconPath(name, true) : "" }

    function lua(call) { Hyprland.dispatch(call) }
    function where(t) { return `window = "address:0x${t.address.replace(/^0x/, "")}"` }
    function go(n) { lua(`hl.dsp.focus({ workspace = ${n} })`) }
    function send(t, n) { lua(`hl.dsp.window.move({ ${where(t)}, workspace = ${n}, follow = false })`); refresh.restart() }
    function focusWindow(t) { if (t) lua(`hl.dsp.focus({ ${where(t)} })`) }
    function closeWindow(t) { if (t) lua(`hl.dsp.window.close({ ${where(t)} })`) }
    function togglePad() { lua(`hl.dsp.workspace.toggle_special("pad")`) }
    function launch(entry) { entry.execute() }
    function screenshot(kind) { Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/screenshot.sh", kind]) }

    // A panel on its way out must not be in the picture.
    function takeShot() { if (pane || (view && view !== "shot")) { dismiss(); shotSoon.restart() } else toggleView("shot") }
    Timer { id: shotSoon; interval: Theme.slow + 100; onTriggered: root.view = "shot" }

    // The desktop is a workspace of its own. Where each screen came from is remembered.
    property var cameFrom: ({})
    function toggleDesktop() {
        const here = Hyprland.focusedWorkspace;
        if (here?.name === "desktop") return go(cameFrom[monitorName] ?? 1);
        cameFrom[monitorName] = current > 0 ? current : `"name:${here.name}"`;
        // An open scratchpad would stay in front of it.
        if (Hyprland.focusedMonitor?.lastIpcObject?.specialWorkspace?.name) togglePad();
        lua(`hl.dsp.focus({ workspace = "name:desktop", on_current_monitor = true })`);
    }

    function togglePane(name) { view = ""; pane = pane === name ? "" : name }
    function toggleView(name) { pane = ""; view = view === name ? "" : name }
    function dismiss() { pane = ""; view = "" }

    function run(cmd) {
        const [what, a, b] = cmd.split(" ");
        if (what === "overview" || what === "launcher") {
            // Tapping Mod closes whatever is open before it opens anything.
            if (what === "overview" && a === "toggle" && (view || pane)) dismiss(); else toggleView(what);
        } else if (what === "appwindows" || what === "clipboard") toggleView(what);
        else if (what === "shot") takeShot();
        else if (what === "desktop") { dismiss(); toggleDesktop() }
        else if (what === "pane") togglePane(a);
        else if (what === "hints") { hints = a === "on"; if (hints) Hyprland.refreshToplevels() }
        else if (what === "window") focusWindow(visibleWindows()[+a - 1]);
        else if (what === "switch") switchRequested(a, +b);
        else if (what === "released") modReleased();
        else console.warn("unknown command:", cmd);
    }

    onViewChanged: if (view) Hyprland.refreshToplevels()

    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (e.name === "custom" && e.data.startsWith("desk ")) root.run(e.data.slice(5));
            else if (/^(openwindow|closewindow|movewindow|changefloatingmode|fullscreen|activespecial|configreloaded)$/.test(e.name)) refresh.restart();
        }
    }
    // Sizes settle after Hyprland's own animation starts, so ask a moment later.
    Timer { id: refresh; interval: 60; onTriggered: { Hyprland.refreshToplevels(); Hyprland.refreshMonitors() } }
    Component.onCompleted: { Hyprland.refreshToplevels(); Hyprland.refreshMonitors() }
    Timer { interval: 1000; repeat: true; running: !Hyprland.focusedMonitor; onTriggered: Hyprland.refreshMonitors() }

    FileView {
        id: store
        path: Quickshell.statePath("titles.json")
        blockLoading: true
        printErrors: false
        onLoaded: { try { root.titles = JSON.parse(text()) } catch (e) { root.titles = {} } }
    }

    // For scripts and tests: qs -c desk ipc call desk run "launcher toggle"
    IpcHandler {
        target: "desk"
        function run(cmd: string): void { root.run(cmd) }
        function state(): string {
            return JSON.stringify({ monitor: root.monitorName, pane: root.pane, view: root.view, hints: root.hints, current: root.current, count: root.count, titles: root.titles, focused: root.appId(root.focused), windows: root.toplevels.map(t => ({ app: root.appId(t), ws: t.workspace?.id ?? 0, title: t.title })) });
        }
        function title(n: int, text: string): void { root.setTitle(n, text) }
    }
}
