import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.launcher
import qs.switcher

PanelWindow {
    id: win

    // Always in the dock when installed. The first id that exists is used.
    readonly property var pinned: [
        { key: "O", ids: ["org.gnome.Nautilus"] },
        { key: "B", ids: ["org.mozilla.firefox", "firefox", "chromium", "chromium-browser"] },
        { key: "T", ids: ["com.mitchellh.ghostty", "org.gnome.Ptyxis", "foot", "kitty"] },
    ]

    readonly property var apps: {
        DesktopEntries.applications.values;
        const list = [];
        for (const pin of pinned) {
            const entry = pin.ids.map(id => DesktopEntries.byId(id)).find(e => e);
            if (entry) list.push({ id: entry.id, entry: entry, key: pin.key, windows: [] });
        }
        for (const t of Desk.toplevels) {
            const entry = Desk.entry(t), id = entry?.id || Desk.appId(t);
            let app = list.find(a => a.id === id);
            if (!app) list.push(app = { id: id, entry: entry, key: "", windows: [] });
            app.windows.push(t);
        }
        return list;
    }

    property string monitor
    Component.onCompleted: monitor = screen.name
    readonly property bool keys: Desk.hints && monitor === Desk.monitorName
    property bool near: false
    readonly property bool shown: near || keys

    function activate(app) {
        const list = app.windows.slice().sort((a, b) => a.address.localeCompare(b.address));
        if (!list.length) return Desk.launch(app.entry);
        const i = list.indexOf(Desk.focused);
        Desk.focusWindow(i >= 0 ? list[(i + 1) % list.length] : Recent.sort(list)[0]);
    }
    function openNew(app) {
        const action = app.entry?.actions.find(a => a.id === "new-window");
        if (action) action.execute(); else if (app.entry) Desk.launch(app.entry);
    }

    WlrLayershell.namespace: "desk-dock"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Ignore
    anchors { bottom: true; left: true; right: true }
    margins.left: Theme.barWidth
    implicitHeight: 140
    color: "transparent"
    // Everything but the dock and the strip that calls it stays clickable underneath.
    mask: Region { item: zone }

    Timer { id: leave; interval: 350; onTriggered: win.near = false }

    Rectangle {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 4 }
        width: 84
        height: 4
        radius: 2
        color: Qt.rgba(1, 1, 1, .4)
        visible: dock.slide < 1 && !Desk.pane
        opacity: 1 - dock.slide
    }

    Item {
        id: zone
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
        width: dock.width
        height: win.shown ? dock.height + 10 : 6

        HoverHandler {
            onHoveredChanged: if (hovered) { leave.stop(); win.near = true } else leave.restart()
        }

        Rectangle {
            id: dock
            property real slide: win.shown ? 1 : 0
            Behavior on slide { NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve } }

            y: zone.height - slide * (height + 10)
            visible: slide > 0
            width: row.width + 18
            height: row.height + 14
            radius: 19
            color: Theme.shell
            border { width: 1; color: Theme.edge }

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 5

                DockButton {
                    name: "Search"
                    key: "Space"
                    showKey: win.keys
                    onClicked: Desk.toggleView("launcher")
                    Glyph { anchors.centerIn: parent; path: Icons.search; size: 20 }
                }
                Repeater {
                    model: ScriptModel { values: win.apps.map(a => a.id) }
                    DockButton {
                        id: button
                        required property string modelData
                        readonly property var app: win.apps.find(a => a.id === modelData) ?? { entry: null, key: "", windows: [] }
                        readonly property int open: app.windows.length
                        readonly property bool current: app.windows.includes(Desk.focused)

                        name: app.entry?.name || Desk.appName(app.windows[0])
                        key: app.key
                        showKey: win.keys
                        onClicked: b => b === Qt.MiddleButton ? win.openNew(app) : win.activate(app)

                        AppIcon { size: 42; source: button.app.entry ? Desk.iconPath(button.app.entry.icon) : Desk.appIcon(button.app.windows[0]) }
                        Rectangle {
                            visible: button.open > 0
                            anchors { top: parent.bottom; topMargin: 1; horizontalCenter: parent.horizontalCenter }
                            width: button.current ? 16 : 4
                            height: 4
                            radius: 2
                            color: button.current ? Theme.accent : Theme.dim
                        }
                        Rectangle {
                            visible: button.open > 1
                            anchors { right: parent.right; top: parent.top; margins: -3 }
                            width: Math.max(16, count.implicitWidth + 8)
                            height: 16
                            radius: 8
                            color: Theme.text
                            Label { id: count; anchors.centerIn: parent; text: button.open; color: Theme.night; font.pixelSize: 11; weight: 700 }
                        }
                    }
                }
            }
        }
    }
}
