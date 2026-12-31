import QtQuick
import Quickshell
import qs.core

// Every workspace as a small copy of the screen.
FocusScope {
    id: grid
    property var window
    readonly property var screen: window.screen
    readonly property real areaWidth: screen.width - Theme.barWidth
    readonly property real shape: areaWidth / screen.height

    readonly property int total: Math.min(9, Desk.count + 1)
    readonly property int columns: total === 1 ? 1 : total <= 4 ? 2 : 3
    readonly property int rows: Math.ceil(total / columns)
    readonly property int spaceX: 44
    readonly property int titleHeight: 40
    readonly property int spaceY: 28
    readonly property real cardWidth: Math.floor(Math.min(
        (width - 80 - (columns - 1) * spaceX) / columns,
        (height - 96 - rows * titleHeight - (rows - 1) * spaceY) / rows * shape,
        width * .6))
    readonly property real cardHeight: Math.round(cardWidth / shape)
    readonly property real gridX: (width - columns * cardWidth - (columns - 1) * spaceX) / 2
    readonly property real gridY: (height - rows * (cardHeight + titleHeight) - (rows - 1) * spaceY) / 2

    property int selected: Math.min(9, Math.max(1, Desk.current))
    property int dropTarget: 0

    function cardAt(x, y) {
        for (let i = 0; i < total; i++) {
            const cx = gridX + (i % columns) * (cardWidth + spaceX);
            const cy = gridY + Math.floor(i / columns) * (cardHeight + titleHeight + spaceY);
            if (x >= cx && x <= cx + cardWidth && y >= cy && y <= cy + cardHeight + titleHeight) return i + 1;
        }
        return 0;
    }
    function open(n) { window.leave(() => Desk.go(n)) }
    function pick(t) { window.leave(() => Desk.focusWindow(t)) }
    function move(step) { const n = selected + step; if (n >= 1 && n <= total) selected = n }

    focus: true
    Keys.onPressed: e => {
        // A title being edited keeps the keys it does not use.
        if (!activeFocus) return;
        if (e.key === Qt.Key_Escape) Desk.dismiss();
        else if (e.key === Qt.Key_Left) move(-1);
        else if (e.key === Qt.Key_Right) move(1);
        else if (e.key === Qt.Key_Up) move(-columns);
        else if (e.key === Qt.Key_Down) move(columns);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) open(selected);
        else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) open(e.key - Qt.Key_0);
        else return;
        e.accepted = true;
    }
    Component.onCompleted: { forceActiveFocus() }

    // The wallpaper again, darkened, so the real windows are out of sight.
    Image {
        x: -Theme.barWidth
        width: grid.screen.width
        height: grid.screen.height
        source: Quickshell.shellPath(Theme.light ? "assets/wall-day.jpg" : "assets/wall-dusk.jpg")
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle { anchors.fill: parent; color: Qt.rgba(8 / 255, 11 / 255, 17 / 255, .52) }
    MouseArea { anchors.fill: parent; onClicked: grid.forceActiveFocus() }

    Item {
        id: cards
        width: parent.width
        height: parent.height
        ParallelAnimation {
            running: true
            NumberAnimation { target: cards; property: "opacity"; from: 0; to: 1; duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }
            NumberAnimation { target: cards; property: "scale"; from: .97; to: 1; duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }
        }

        Repeater {
            model: ScriptModel { values: Array.from({ length: grid.total }, (_, i) => i + 1) }
            Card {
                required property int modelData
                required property int index
                board: grid
                ws: modelData
                x: grid.gridX + (index % grid.columns) * (grid.cardWidth + grid.spaceX)
                y: grid.gridY + Math.floor(index / grid.columns) * (grid.cardHeight + grid.titleHeight + grid.spaceY)
                width: grid.cardWidth
                height: grid.cardHeight
            }
        }
    }
}
