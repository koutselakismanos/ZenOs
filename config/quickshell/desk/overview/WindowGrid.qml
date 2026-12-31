import QtQuick
import Quickshell
import qs.core

FocusScope {
    id: grid
    property var window
    readonly property var screen: window.screen
    readonly property real shape: (screen.width - Theme.barWidth) / screen.height

    // Which app, settled when the view opens: opening it can take the focus away.
    property string app
    readonly property var windows: {
        const all = Desk.toplevels.filter(t => t.workspace);
        const mine = all.filter(t => Desk.appId(t) === app);
        // Workspaces 1 to 9 first, then the desktop and the scratchpad.
        const place = t => t.workspace.id > 0 ? t.workspace.id : 100;
        return (mine.length ? mine : all).sort((a, b) => place(a) - place(b) || Desk.box(a).x - Desk.box(b).x || Desk.box(a).y - Desk.box(b).y);
    }
    readonly property bool oneApp: windows.length > 0 && windows.every(t => Desk.appId(t) === app)

    readonly property int total: windows.length
    readonly property int spaceX: 40
    readonly property int spaceY: 28
    readonly property int labelHeight: 52
    function widthFor(c) {
        const r = Math.ceil(total / c);
        return Math.min((width - 80 - (c - 1) * spaceX) / c, ((height - 150 - (r - 1) * spaceY) / r - labelHeight) * shape, width * .46);
    }
    // As many columns as give the largest pictures.
    readonly property int columns: {
        let best = 1;
        for (let c = 2; c <= total; c++) if (widthFor(c) > widthFor(best)) best = c;
        return best;
    }
    readonly property real cellWidth: Math.max(1, Math.floor(widthFor(columns)))
    readonly property real cellHeight: Math.round(cellWidth / shape)

    property int selected: 0
    onTotalChanged: selected = Math.max(0, Math.min(selected, total - 1))

    function move(step) { const n = selected + step; if (n >= 0 && n < total) selected = n }
    function place(t) {
        const n = t.workspace.id;
        if (n > 0) return Desk.title(n) ? n + " " + Desk.title(n) : "Workspace " + n;
        return t.workspace.name === "desktop" ? "Desktop" : "Scratchpad";
    }

    focus: true
    Keys.onPressed: e => {
        if (e.key === Qt.Key_Escape) Desk.dismiss();
        else if (e.key === Qt.Key_Left) move(-1);
        else if (e.key === Qt.Key_Right) move(1);
        else if (e.key === Qt.Key_Up) move(-columns);
        else if (e.key === Qt.Key_Down) move(columns);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (total) window.pick(windows[selected]) }
        else return;
        e.accepted = true;
    }
    Component.onCompleted: {
        const f = Desk.focused, special = Desk.visibleWindows();
        // Only a window that is in view counts as the one in use.
        app = f && (f.workspace?.id === Desk.current || special.includes(f)) ? Desk.appId(f) : "";
        selected = Math.max(0, windows.indexOf(f));
        forceActiveFocus();
    }

    // The wallpaper again, darkened, so the real windows are out of sight.
    Image {
        x: -Theme.barWidth
        width: grid.screen.width
        height: grid.screen.height
        source: Quickshell.shellPath(Theme.light ? "assets/wall-day.jpg" : "assets/wall-dusk.jpg")
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle { anchors.fill: parent; color: Qt.rgba(8 / 255, 11 / 255, 17 / 255, .52) }
    MouseArea { anchors.fill: parent; onClicked: Desk.dismiss() }

    Item {
        id: all
        width: parent.width
        height: parent.height
        ParallelAnimation {
            running: true
            NumberAnimation { target: all; property: "opacity"; from: 0; to: 1; duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }
            NumberAnimation { target: all; property: "scale"; from: .97; to: 1; duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 28
            text: !grid.total ? "No windows open" : grid.oneApp ? Desk.appName(grid.windows[0]) : "All windows"
            color: "white"
            font.pixelSize: 20
            weight: 600
        }

        Grid {
            anchors { centerIn: parent; verticalCenterOffset: 16 }
            columns: grid.columns
            columnSpacing: grid.spaceX
            rowSpacing: grid.spaceY
            Repeater {
                model: ScriptModel { values: grid.windows }
                WindowShot {
                    required property var modelData
                    required property int index
                    toplevel: modelData
                    width: grid.cellWidth
                    pictureHeight: grid.cellHeight
                    place: modelData.workspace ? grid.place(modelData) : ""
                    selected: grid.selected === index
                    onPointed: grid.selected = index
                    onChosen: grid.window.pick(modelData)
                }
            }
        }
    }
}
