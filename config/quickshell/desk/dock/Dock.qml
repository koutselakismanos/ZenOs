import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.core
import qs.launcher
import qs.switcher
import qs.services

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
    Component.onCompleted: { monitor = screen.name; Files.refresh() }
    readonly property bool keys: Desk.hints && monitor === Desk.monitorName
    readonly property bool open: DockState.stack !== "" && DockState.monitor === monitor
    property bool near: false
    readonly property bool shown: near || keys || open
    onShownChanged: if (shown) Files.refresh()
    onOpenChanged: if (open) { Files.refresh(); popup.confirm = false }

    function activate(app) {
        DockState.stack = "";
        const list = app.windows.slice().sort((a, b) => a.address.localeCompare(b.address));
        if (!list.length) return Desk.launch(app.entry);
        const i = list.indexOf(Desk.focused);
        Desk.focusWindow(i >= 0 ? list[(i + 1) % list.length] : Recent.sort(list)[0]);
    }
    function openNew(app) {
        DockState.stack = "";
        const action = app.entry?.actions.find(a => a.id === "new-window");
        if (action) action.execute(); else if (app.entry) Desk.launch(app.entry);
    }

    // The swelling under the pointer. Places are counted as if nothing were swollen, so the icons never chase it.
    readonly property int pitch: 47
    readonly property int split: 12     // the thin line and the space after it
    readonly property real restWidth: (apps.length + 3) * pitch - 5 + split
    readonly property real restLeft: (width - restWidth) / 2
    property real pointer: 0
    property real swell: pointed.hovered && shown && !open ? 1 : 0
    Behavior on swell {
        NumberAnimation {
            duration: win.swell < .5 ? Theme.slow : Theme.quick
            easing.type: Easing.BezierSpline
            easing.bezierCurve: win.swell < .5 ? Theme.spring : Theme.curve
        }
    }
    // Index 0 is search, then the apps, then recent files and the trash.
    function zoom(index) {
        const centre = restLeft + 21 + index * pitch + (index > apps.length ? split : 0);
        const near = Math.cos(Math.min(1, Math.abs(pointer - centre) / 110) * Math.PI / 2);
        return 1 + .35 * swell * near * near;
    }

    // A file dragged from the pop-up, and whether it is over the trash.
    property var carried: null
    property point carriedAt
    function overBin(x, y) {
        const p = binButton.mapFromItem(null, x, y);
        return p.x > -8 && p.x < binButton.width + 8 && p.y > -16 && p.y < binButton.height + 12;
    }
    readonly property bool binTargeted: binDrop.containsDrag || (!!carried && overBin(carriedAt.x, carriedAt.y))

    WlrLayershell.namespace: "desk-dock"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { bottom: true; left: true; right: true }
    margins.left: Theme.barWidth
    implicitHeight: 620
    color: "transparent"
    // Everything but the dock, its pop-up and the strip that calls it stays clickable underneath.
    mask: Region {
        item: zone
        Region { item: hole }
    }
    HyprlandFocusGrab {
        active: win.open
        windows: [win]
        onCleared: DockState.stack = ""
    }

    Timer { id: leave; interval: 350; onTriggered: win.near = false }
    function come() { leave.stop(); near = true }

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
        height: win.shown ? dock.height + 10 + (win.swell > 0 ? 16 : 0) : 6

        HoverHandler {
            id: pointed
            onPointChanged: if (hovered) win.pointer = point.scenePosition.x
            onHoveredChanged: if (hovered) win.come(); else leave.restart()
        }
        // Dragging a file from another app calls the dock too.
        DropArea {
            anchors.fill: parent
            keys: ["text/uri-list"]
            onEntered: win.come()
            onExited: leave.restart()
            onDropped: leave.restart()
        }

        Item {
            id: dock
            property real slide: win.shown ? 1 : 0
            Behavior on slide { NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve } }

            y: zone.height - slide * (height + 10)
            visible: slide > 0
            width: row.width + 18
            height: row.height + 15

            Rectangle {
                anchors.fill: parent
                radius: 21
                color: Theme.shell
                border { width: 1; color: Theme.edge }
            }
            // The lit top edge.
            Rectangle {
                anchors { top: parent.top; topMargin: 1; left: parent.left; right: parent.right; leftMargin: 18; rightMargin: 18 }
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: .12; color: Theme.lip }
                    GradientStop { position: .88; color: Theme.lip }
                    GradientStop { position: 1; color: "transparent" }
                }
            }

            Row {
                id: row
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
                height: 42
                spacing: 5

                DockButton {
                    name: "Search"
                    key: "Space"
                    showKey: win.keys
                    zoom: win.zoom(0)
                    onClicked: { DockState.stack = ""; Desk.toggleView("launcher") }
                    Glyph { anchors.centerIn: parent; path: Icons.search; size: 20 }
                }
                Repeater {
                    model: ScriptModel { values: win.apps.map(a => a.id) }
                    DockButton {
                        id: button
                        required property string modelData
                        required property int index
                        readonly property var app: win.apps.find(a => a.id === modelData) ?? { entry: null, key: "", windows: [] }
                        readonly property int open: app.windows.length
                        readonly property bool current: app.windows.includes(Desk.focused)

                        name: app.entry?.name || Desk.appName(app.windows[0])
                        key: app.key
                        showKey: win.keys
                        zoom: win.zoom(index + 1)
                        onClicked: b => b === Qt.MiddleButton ? win.openNew(app) : win.activate(app)

                        AppIcon { size: 42; source: button.app.entry ? Desk.iconPath(button.app.entry.icon) : Desk.appIcon(button.app.windows[0]) }
                        Rectangle {
                            visible: button.open > 1
                            anchors { right: parent.right; top: parent.top; margins: -3 }
                            width: Math.max(16, count.implicitWidth + 8)
                            height: 16
                            radius: 8
                            color: Theme.accent
                            Label { id: count; anchors.centerIn: parent; text: button.open; color: "#ffffff"; font.pixelSize: 11; weight: 700 }
                        }
                        // The running mark stays put on the dock while the icon swells.
                        Rectangle {
                            parent: button
                            visible: button.open > 0
                            anchors { top: parent.bottom; topMargin: 1; horizontalCenter: parent.horizontalCenter }
                            width: button.current ? 16 : 4
                            height: 4
                            radius: 2
                            color: button.current ? Theme.accent : Theme.dim
                        }
                    }
                }
                Item {
                    width: win.split - 5
                    height: 42
                    Rectangle { anchors.centerIn: parent; width: 1; height: 30; color: Theme.edge }
                }
                DockButton {
                    id: filesButton
                    name: "Recent files"
                    tip: !win.open
                    zoom: win.zoom(win.apps.length + 1)
                    onClicked: DockState.toggle("files", win.monitor)
                    DockTile { tint: "#4a8fd6"; path: DockIcons.download }
                }
                DockButton {
                    id: binButton
                    name: "Trash"
                    tip: !win.open && !win.carried
                    zoom: win.binTargeted ? 1.35 : win.zoom(win.apps.length + 2)
                    Behavior on zoom { enabled: win.swell === 0; NumberAnimation { duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                    onClicked: DockState.toggle("trash", win.monitor)
                    DockTile {
                        tint: win.binTargeted ? Theme.danger : "#7b8290"
                        path: Files.trashCount > 0 ? DockIcons.full : DockIcons.bin
                    }
                    DropArea {
                        id: binDrop
                        parent: binButton
                        anchors { fill: parent; margins: -6 }
                        keys: ["text/uri-list"]
                        onEntered: win.come()
                        onExited: leave.restart()
                        onDropped: drop => {
                            const paths = [];
                            for (const u of drop.urls) {
                                const m = String(u).match(/^file:\/\/(localhost)?(\/.*)$/);
                                if (m) paths.push(decodeURIComponent(m[2]));
                            }
                            if (paths.length) { Files.moveToTrash(paths); drop.accept(Qt.MoveAction === drop.proposedAction ? Qt.CopyAction : drop.proposedAction) }
                            leave.restart();
                        }
                    }
                }
            }
        }
    }

    // Where the pop-up takes clicks.
    Item {
        id: hole
        x: popup.x
        y: popup.y
        width: win.open ? popup.width : 0
        height: win.open ? popup.height : 0
    }
    Stack {
        id: popup
        property real grown: win.open ? 1 : 0
        Behavior on grown { NumberAnimation { duration: Theme.slow * .8; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve } }

        // Kept while it fades out.
        Binding on kind { when: win.open; value: DockState.stack; restoreMode: Binding.RestoreNone }

        x: win.restLeft + win.restWidth + 9 - width
        y: win.height - 10 - dock.height - 10 - height
        visible: grown > 0
        opacity: Math.min(1, grown)
        transform: Scale {
            origin.x: popup.width - (popup.files ? 68 : 21)
            origin.y: popup.height + 30
            xScale: .9 + .1 * popup.grown
            yScale: .9 + .1 * popup.grown
        }
        onDone: DockState.stack = ""
        onDragged: (file, x, y) => { win.carried = file; win.carriedAt = Qt.point(x, y) }
        onDropped: (file, x, y) => {
            if (file && win.overBin(x, y)) Files.moveToTrash([file.path]);
            win.carried = null;
        }
        focus: true
        Keys.onEscapePressed: DockState.stack = ""
    }

    // What is being dragged, beside the pointer.
    Rectangle {
        visible: !!win.carried
        x: win.carriedAt.x + 12
        y: win.carriedAt.y - height - 4
        width: Math.min(220, ghost.implicitWidth) + 24
        height: 34
        radius: 10
        color: Theme.solid
        border { width: 1; color: Theme.edge }
        Label { id: ghost; x: 12; width: parent.width - 24; height: parent.height; text: win.carried ? popup.oneLine(win.carried.name) : ""; elide: Text.ElideMiddle; font.pixelSize: 14; weight: 600 }
    }
}
