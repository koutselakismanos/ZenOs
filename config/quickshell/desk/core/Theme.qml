pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Every colour comes from the wallpaper: its hue, how colourful it is, and one accent.
// The choice is kept in ~/.local/state/zen/look.json, together with the finished colours for `zen theme`,
// which gives the same colours to the other apps.
Singleton {
    id: root

    // Hue, chroma and accent of each wallpaper that comes with ZenOs.
    readonly property var walls: ({
        aegean: { name: "Aegean", h: 242, c: .04, accent: "#1b74c9" },
        dawn: { name: "Dawn", h: 345, c: .03, accent: "#c4506a" },
        olive: { name: "Olive", h: 150, c: .025, accent: "#3d7d4c" },
        slate: { name: "Slate", h: 262, c: .012, accent: "#5a6b8c" }
    })
    property bool light: false
    property string wall: "aegean"

    readonly property var p: palette(wall, light)
    readonly property color shell: p.shell      // bar and dock, over live blur
    readonly property color sheet: p.sheet      // launcher and switcher, over live blur
    readonly property color pane: p.pane        // panels that hold text
    readonly property color solid: p.solid      // pop-ups with nothing blurred behind them
    readonly property color night: p.night      // text on a light chip, and backgrounds behind everything
    readonly property color text: p.text
    readonly property color dim: p.dim
    readonly property color fill: p.fill
    readonly property color hover: p.hover
    readonly property color line: p.line
    readonly property color edge: p.edge
    readonly property color shade: p.shade
    readonly property color accent: p.accent
    readonly property color accentText: p.accentText
    readonly property color ok: p.ok
    readonly property color lip: Qt.rgba(1, 1, 1, light ? .55 : .16)  // the lit top edge of glass
    readonly property color danger: "#c93434"

    readonly property int barWidth: 40
    readonly property int gap: 12
    readonly property int slow: 300
    readonly property int quick: 150
    // Use both with easing.type: Easing.BezierSpline. spring goes a little too far and comes back.
    readonly property var curve: [.2, .9, .2, 1, 1, 1]
    readonly property var spring: [.3, 1.4, .45, 1, 1, 1]
    readonly property string font: face.name || "sans-serif"

    function ink(a) { return light ? oklch(.35, .05, p.h, a) : oklch(.92, .03, p.h, a) }

    function oklch(l, c, h, a) {
        const r = h * Math.PI / 180, x = c * Math.cos(r), y = c * Math.sin(r);
        const L = (l + .3963377774 * x + .2158037573 * y) ** 3, M = (l - .1055613458 * x - .0638541728 * y) ** 3, S = (l - .0894841775 * x - 1.291485548 * y) ** 3;
        const g = v => Math.min(1, Math.max(0, v <= .0031308 ? 12.92 * v : 1.055 * v ** (1 / 2.4) - .055));
        return Qt.rgba(g(4.0767416621 * L - 3.3077115913 * M + .2309699292 * S), g(-1.2684380046 * L + 2.6097574011 * M - .3413193965 * S), g(-.0041960863 * L - .7034186147 * M + 1.707614701 * S), a ?? 1);
    }

    function palette(name, light) {
        const w = walls[name] ?? walls.aegean, h = w.h, c = w.c;
        return light ? {
            h: h, shell: oklch(.965, c * .5, h, .8), sheet: oklch(.97, c * .5, h, .8), pane: oklch(.995, .002, h, .97), solid: oklch(.98, .006, h),
            night: oklch(.99, .004, h), text: oklch(.24, .02, h), dim: oklch(.47, .025, h), fill: oklch(.35, .05, h, .065), hover: oklch(.35, .05, h, .12),
            line: oklch(.35, .05, h, .1), edge: oklch(.35, .05, h, .16), shade: oklch(.3, c, h, .28), accent: Qt.color(w.accent), accentText: oklch(.48, .13, h), ok: Qt.color("#1c7a43")
        } : {
            h: h, shell: oklch(.205, c, h, .8), sheet: oklch(.23, c, h, .72), pane: oklch(.205, c * .62, h, .96), solid: oklch(.24, c, h),
            night: oklch(.2, c, h), text: oklch(.965, .006, h), dim: oklch(.775, .018, h), fill: oklch(.92, .03, h, .075), hover: oklch(.92, .03, h, .14),
            line: oklch(.92, .03, h, .085), edge: oklch(.95, .03, h, .15), shade: oklch(.12, c, h, .4), accent: Qt.color(w.accent), accentText: oklch(.8, .09, h), ok: Qt.color("#7fd6a0")
        };
    }

    function setLook(name, isLight) { wall = walls[name] ? name : "aegean"; light = isLight; save() }
    function save() {
        const plain = q => { const o = {}; for (const k in q) o[k] = k === "h" ? q.h : { hex: "#" + [q[k].r, q[k].g, q[k].b].map(v => Math.round(v * 255).toString(16).padStart(2, "0")).join(""), alpha: +q[k].a.toFixed(3) }; return o; };
        const text = JSON.stringify({ wall: wall, light: light, colors: { dark: plain(palette(wall, false)), light: plain(palette(wall, true)) } }, null, 1);
        if (text === store.text()) return;
        store.setText(text);
        apply.restart();
    }

    Timer { id: apply; interval: 200; onTriggered: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/zen", "theme"]) }
    FileView {
        id: store
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/zen/look.json"
        blockLoading: true
        printErrors: false
        onLoaded: { try { const o = JSON.parse(text()); root.wall = root.walls[o.wall] ? o.wall : "aegean"; root.light = !!o.light } catch (e) {} }
    }
    // Also refreshes the other apps' colours when an update changed them.
    Component.onCompleted: { store.waitForJob(); save() }

    FontLoader { id: face; source: Quickshell.shellPath("assets/fonts/Commissioner.ttf") }
}
