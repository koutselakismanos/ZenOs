import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core

// Screenshots. The screen is grabbed first and shown still, so open menus stay in the picture.
Scope {
    id: root
    property var screen
    // Read once: showing a window re-announces its screen, which would loop the binding.
    property string monitor
    Component.onCompleted: { monitor = screen.name; }
    readonly property bool wanted: Desk.view === "shot" && monitor === Desk.monitorName

    property string grabbing: ""    // the file grim is writing
    property string frozen: ""      // the finished still picture

    onWantedChanged: {
        if (wanted) {
            Shots.hide();
            grabbing = `${Quickshell.env("XDG_RUNTIME_DIR")}/zen-shot-${monitor}-${Date.now()}.ppm`;
            wait.restart();
        } else {
            wait.stop();
            drop(frozen);
            frozen = "";
        }
    }
    function drop(path) { if (path) Quickshell.execDetached(["rm", "-f", path]) }

    // A moment for the preview card or the launcher to leave the screen.
    Timer { id: wait; interval: 80; onTriggered: grim.running = true }
    Process {
        id: grim
        command: ["grim", "-t", "ppm", "-o", root.monitor, root.grabbing]
        onExited: code => {
            if (!root.wanted) root.drop(root.grabbing);
            else if (code === 0) root.frozen = root.grabbing;
            else { console.warn("grim could not grab the screen:", code); Desk.dismiss() }
        }
    }

    // r is in the window's own units; the picture has the screen's real pixels.
    function take(r) {
        const k = still.sourceSize.width / area.width;
        const px = v => String(Math.round(v * k));
        const x = px(r.x), y = px(r.y);
        const w = String(Math.round((r.x + r.width) * k) - x), h = String(Math.round((r.y + r.height) * k) - y);
        const from = frozen;
        frozen = "";   // now the script's to remove
        Quickshell.execDetached(["sh", "-c",
            'cut="$2.png"; python3 "$1" "$2" "$3" "$4" "$5" "$6" "$cut" && "$HOME/.config/hypr/screenshot.sh" keep "$cut"; rm -f "$2" "$cut"',
            "sh", Quickshell.shellPath("shot/crop.py"), from, x, y, w, h]);
        Desk.dismiss();
    }

    PanelWindow {
        id: win
        screen: root.screen
        WlrLayershell.namespace: "desk-shot"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        visible: root.wanted && root.frozen !== ""
        color: "transparent"
        onVisibleChanged: if (visible) area.reset()

        Image {
            id: still
            anchors.fill: parent
            source: root.frozen ? "file://" + root.frozen : ""
            cache: false
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            focus: true

            property string mode: "area"
            property bool has: false        // an area is drawn and can be adjusted
            property rect sel
            property string drag: ""        // "new", "move", or the edges being pulled: "l", "rb", ...
            property rect from
            property point start
            property real since: 0
            property var windows: []

            function reset() {
                mode = "area"; has = false; drag = "";
                forceActiveFocus();
            }
            function pick(next) {
                if (next === "screen") return root.take(Qt.rect(0, 0, width, height));
                mode = next; has = false;
                if (next !== "window") return;
                // Topmost first: floating windows lie over tiled ones, the last used on top.
                const age = t => t.lastIpcObject?.focusHistoryID ?? 0;
                windows = Desk.visibleWindows().sort((a, b) => Desk.box(b).floating - Desk.box(a).floating || age(a) - age(b)).map(t => {
                    const b = Desk.box(t), x = Math.max(0, b.x - root.screen.x), y = Math.max(0, b.y - root.screen.y);
                    return Qt.rect(x, y, Math.min(width, b.x - root.screen.x + b.w) - x, Math.min(height, b.y - root.screen.y + b.h) - y);
                }).filter(r => r.width > 0 && r.height > 0);
            }
            readonly property var under: mode === "window" && containsMouse
                ? windows.find(r => mouseX >= r.x && mouseY >= r.y && mouseX < r.x + r.width && mouseY < r.y + r.height) ?? null : null
            // What is bright: the drawn area, or the window under the pointer.
            readonly property var lit: mode === "window" ? under : has ? sel : null

            // Which part of the drawn area is at this point.
            function part(x, y) {
                if (!has) return "new";
                const m = 9, r = sel;
                if (x < r.x - m || y < r.y - m || x > r.x + r.width + m || y > r.y + r.height + m) return "new";
                const edges = (Math.abs(x - r.x) <= m ? "l" : Math.abs(x - r.x - r.width) <= m ? "r" : "")
                    + (Math.abs(y - r.y) <= m ? "t" : Math.abs(y - r.y - r.height) <= m ? "b" : "");
                return edges || "move";
            }
            cursorShape: {
                if (mode !== "area") return Qt.ArrowCursor;
                const p = drag || part(mouseX, mouseY);
                return p === "new" ? Qt.CrossCursor : p === "move" ? Qt.SizeAllCursor : p === "l" || p === "r" ? Qt.SizeHorCursor
                    : p === "t" || p === "b" ? Qt.SizeVerCursor : p === "lt" || p === "rb" ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor;
            }

            onPressed: e => {
                if (mode !== "area") return;
                drag = part(e.x, e.y);
                start = Qt.point(e.x, e.y);
                from = sel;
                since = Date.now();
                if (drag === "new") has = false;
            }
            onPositionChanged: e => {
                if (!drag) return;
                const x = Math.max(0, Math.min(width, e.x)), y = Math.max(0, Math.min(height, e.y));
                const dx = x - start.x, dy = y - start.y, f = from;
                if (drag === "new") {
                    if (!has && Math.abs(dx) < 6 && Math.abs(dy) < 6) return;
                    sel = Qt.rect(Math.min(x, start.x), Math.min(y, start.y), Math.abs(dx), Math.abs(dy));
                    has = true;
                } else if (drag === "move") {
                    sel = Qt.rect(Math.max(0, Math.min(width - f.width, f.x + dx)), Math.max(0, Math.min(height - f.height, f.y + dy)), f.width, f.height);
                } else {
                    const l = f.x + (drag.includes("l") ? dx : 0), r = f.x + f.width + (drag.includes("r") ? dx : 0);
                    const t = f.y + (drag.includes("t") ? dy : 0), b = f.y + f.height + (drag.includes("b") ? dy : 0);
                    const x0 = Math.max(0, Math.min(l, r)), y0 = Math.max(0, Math.min(t, b));
                    sel = Qt.rect(x0, y0, Math.max(1, Math.min(width, Math.max(l, r)) - x0), Math.max(1, Math.min(height, Math.max(t, b)) - y0));
                }
            }
            // One quick drag takes the picture. A slower one stays, to be moved or resized first.
            onReleased: {
                const quick = drag === "new" && has && Date.now() - since < 600;
                drag = "";
                if (quick) root.take(sel);
            }
            onClicked: if (under) root.take(under)

            Keys.onEscapePressed: Desk.dismiss()
            Keys.onReturnPressed: if (lit) root.take(lit)
            Keys.onEnterPressed: if (lit) root.take(lit)

            // Everything but the lit part is dimmed.
            component Dim: Rectangle { color: Qt.rgba(0, 0, 0, area.lit ? .34 : .28) }
            Dim { width: area.width; height: area.lit?.y ?? area.height }
            Dim { visible: !!area.lit; y: (area.lit?.y ?? 0) + (area.lit?.height ?? 0); width: area.width; height: area.height - y }
            Dim { visible: !!area.lit; y: area.lit?.y ?? 0; width: area.lit?.x ?? 0; height: area.lit?.height ?? 0 }
            Dim { visible: !!area.lit; x: (area.lit?.x ?? 0) + (area.lit?.width ?? 0); y: area.lit?.y ?? 0; width: area.width - x; height: area.lit?.height ?? 0 }

            Rectangle {
                readonly property int out: area.mode === "window" ? 2 : 1
                visible: !!area.lit
                x: (area.lit?.x ?? 0) - out
                y: (area.lit?.y ?? 0) - out
                width: (area.lit?.width ?? 0) + 2 * out
                height: (area.lit?.height ?? 0) + 2 * out
                radius: 2
                color: "transparent"
                border { width: out; color: area.mode === "window" ? Theme.accent : "white" }
            }
            Rectangle {
                visible: !!area.lit
                x: Math.max(4, Math.min(area.width - width - 4, area.lit?.x ?? 0))
                // Below the area, or inside it when there is no room.
                y: {
                    const below = (area.lit?.y ?? 0) + (area.lit?.height ?? 0) + 8;
                    return below + height < area.height - 4 ? below : below - height - 16;
                }
                width: size.implicitWidth + 16
                height: 24
                radius: 6
                color: "#1b1c1f"
                Label {
                    id: size
                    anchors.centerIn: parent
                    text: `${Math.round(area.lit?.width ?? 0)} × ${Math.round(area.lit?.height ?? 0)}`
                    color: "white"
                    font.pixelSize: 13
                    font.features: ({ tnum: 1 })
                    weight: 600
                }
            }

            Rectangle {
                id: tools
                visible: !area.drag
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 26 }
                width: buttons.width + 14
                height: 56
                radius: 16
                color: Theme.sheet
                border { width: 1; color: Theme.edge }
                Rectangle { x: 16; y: 1; width: parent.width - 32; height: 1; color: Theme.lip }
                // A click on the toolbar is not a click on the picture.
                MouseArea { anchors.fill: parent; hoverEnabled: true }

                Row {
                    id: buttons
                    x: 7
                    y: 7
                    spacing: 4
                    Repeater {
                        model: [["area", "Area"], ["window", "Window"], ["screen", "Screen"]]
                        ToolButton {
                            required property var modelData
                            text: modelData[1]
                            on: area.mode === modelData[0]
                            onClicked: area.pick(modelData[0])
                        }
                    }
                    ToolButton { visible: area.has; text: "Take"; on: true; onClicked: root.take(area.sel) }
                    ToolButton { icon: Icons.close; onClicked: Desk.dismiss() }
                }
            }
        }
    }

    ShotCard { screen: root.screen; active: root.monitor === Desk.monitorName }
}
