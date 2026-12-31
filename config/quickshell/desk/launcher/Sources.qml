import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import "search.js" as Search
import "calc.js" as Calc

// What the launcher can find. A row is { group, title, sub, run } and how to draw it.
// "stay" keeps the launcher open; "confirm" asks for a second Enter.
Item {
    id: root

    property var counts: ({})
    FileView {
        id: store
        path: Quickshell.statePath("launches.json")
        blockLoading: true
        printErrors: false
        onLoaded: { try { root.counts = JSON.parse(text()) } catch (e) { root.counts = {} } }
    }

    function start(entry) {
        const c = Object.assign({}, counts);
        c[entry.id] = (c[entry.id] ?? 0) + 1;
        counts = c;
        store.setText(JSON.stringify(c));
        Desk.launch(entry);
    }

    function workspaces() {
        const rows = [];
        for (let n = 1; n <= Desk.count; n++) {
            const windows = Desk.windowsOn(n), name = Desk.title(n);
            if (n === Desk.current || (!windows.length && !name)) continue;
            const apps = [...new Set(windows.map(t => Desk.appName(t)))].join(", ");
            rows.push({ group: "Workspaces", title: name || "Workspace " + n, sub: apps, words: apps + " workspace " + n,
                        number: n, hint: Desk.mod + " " + n, run: () => Desk.go(n) });
        }
        return rows;
    }

    function windows() {
        const list = Desk.toplevels.filter(t => t !== Desk.focused);
        if (Desk.focused) list.push(Desk.focused);
        return list.map(t => {
            const n = t.workspace?.id ?? 0, app = Desk.appName(t);
            const place = n > 0 ? "on " + n + (Desk.title(n) ? " " + Desk.title(n) : "") : "in the scratchpad";
            const sub = (t.title && t.title !== app ? t.title + ", " : "") + place;
            return { group: "Open windows", title: app, sub: sub, image: Desk.appIcon(t), run: () => Desk.focusWindow(t) };
        });
    }

    function apps() {
        return DesktopEntries.applications.values.filter(e => !e.noDisplay)
            .sort((a, b) => (counts[b.id] ?? 0) - (counts[a.id] ?? 0) || a.name.localeCompare(b.name))
            .map(e => ({ group: "Apps", title: e.name, sub: e.genericName, words: e.genericName + " " + e.keywords.join(" "),
                         image: Desk.iconPath(e.icon), run: () => root.start(e) }));
    }

    function commands(query) {
        const named = /^name\s+(.*\S)/i.exec(query);
        const list = [
            { title: "All workspaces", words: "overview", icon: Icons.grid, run: () => Desk.toggleView("overview") },
            { title: "Take a screenshot", words: "area window capture", icon: Icons.shot, later: true, run: () => Desk.takeShot() },
            { title: "Take a screenshot of the screen", icon: Icons.shot, later: true, run: () => Desk.screenshot("screen") },
            { title: "What you copied", words: "clipboard history paste", icon: Icons.clip, run: () => Desk.toggleView("clipboard") },
            { title: "Show the desktop", icon: Icons.grid, run: () => Desk.toggleDesktop() },
            { title: "Notifications", icon: Icons.bell, run: () => Desk.togglePane("inbox") },
            { title: "Calendar and settings", words: "clock sound volume wifi bluetooth", icon: Icons.calendar, run: () => Desk.togglePane("clock") },
            { title: "How the computer is doing", words: "memory processor battery", icon: Icons.pulse, run: () => Desk.togglePane("system") },
            { title: "Scratchpad", icon: Icons.pad, run: () => Desk.togglePad() },
            { title: Theme.light ? "Dark look" : "Light look", words: "theme mode light dark look", icon: Theme.light ? Icons.moon : Icons.sun, stay: true, run: () => Theme.setLook(Theme.wall, !Theme.light) },
            ...Object.keys(Theme.walls).map(key => ({ title: "Wallpaper: " + Theme.walls[key].name, words: "wallpaper background colour", wall: key, stay: true,
                                                    run: () => Theme.setLook(key, Theme.light) })),
            { title: "Name this workspace", words: "title rename", icon: Icons.pencil, stay: true, run: view => view.type("name ") },
            { title: "Log out", confirm: "log out", icon: Icons.logout, run: () => Desk.lua("hl.dsp.exit()") },
            { title: "Restart", words: "reboot", confirm: "restart", icon: Icons.restart, run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
            { title: "Shut down", words: "power off", confirm: "shut down", icon: Icons.power, run: () => Quickshell.execDetached(["systemctl", "poweroff"]) },
        ];
        let found = Search.filter(query, list);
        if (named) found = [{ title: "Name this workspace " + named[1], icon: Icons.pencil, run: () => Desk.setTitle(Desk.current, named[1]) }];
        return found.map(c => Object.assign(c, { group: "Commands" }));
    }

    function rows(query) {
        const q = query.trim();
        if (!q) return workspaces().concat(windows(), apps().slice(0, 6));
        const answer = Calc.solve(q);
        const sum = answer ? [{ group: "Calculator", title: answer, sub: "Enter copies it", icon: Icons.equals,
                                run: () => Quickshell.clipboardText = answer }] : [];
        return sum.concat(Search.filter(q, workspaces()), Search.filter(q, windows()), Search.filter(q, apps()), commands(q));
    }
}
