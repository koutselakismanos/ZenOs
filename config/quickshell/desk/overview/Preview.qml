import QtQuick
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core
import qs.launcher

// One window inside a card, where it really is on the screen.
Item {
    id: view
    property var card
    property var toplevel
    readonly property var board: card.board
    readonly property var box: Desk.box(toplevel)
    readonly property real k: card.width / board.areaWidth
    property real dx: 0
    property real dy: 0
    property bool dragged: false

    x: (box.x - board.screen.x - Theme.barWidth) * k + dx
    y: (box.y - board.screen.y) * k + dy
    width: box.w * k
    height: box.h * k
    z: dragged ? 3 : box.floating ? 2 : 1

    ClippingRectangle {
        anchors.fill: parent
        radius: 7
        color: Theme.pane
        border { width: 1; color: Theme.edge }
        opacity: view.dragged ? .9 : 1

        AppIcon {
            anchors.centerIn: parent
            size: Math.min(40, parent.height * .6)
            source: Desk.appIcon(view.toplevel)
            visible: !copy.hasContent
        }
        ScreencopyView {
            id: copy
            anchors.fill: parent
            captureSource: view.toplevel.wayland
            live: false   // one picture when it opens keeps it light
        }
    }

    HoverHandler { id: hover }

    MouseArea {
        property point from
        anchors.fill: parent
        preventStealing: true
        cursorShape: view.dragged ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        onPressed: e => from = mapToItem(view.board, e.x, e.y)
        onPositionChanged: e => {
            const p = mapToItem(view.board, e.x, e.y);
            if (!view.dragged && Math.hypot(p.x - from.x, p.y - from.y) < 8) return;
            view.dragged = view.card.dragging = true;
            view.dx += p.x - from.x;
            view.dy += p.y - from.y;
            from = p;
            view.board.dropTarget = view.board.cardAt(p.x, p.y);
        }
        onReleased: {
            if (!view.dragged) return view.board.pick(view.toplevel);
            const n = view.board.dropTarget;
            view.board.dropTarget = 0;
            view.card.dragging = false;
            view.dragged = false;
            // Left where it was dropped until it shows up in its new card.
            if (n && n !== view.card.ws) Desk.send(view.toplevel, n);
            else view.dx = view.dy = 0;
        }
    }

    Rectangle {
        anchors { right: parent.right; top: parent.top; margins: 4 }
        width: 22
        height: 22
        radius: 11
        visible: hover.hovered && !view.dragged
        color: shut.containsMouse ? Theme.text : Theme.shell
        border { width: 1; color: Theme.edge }
        Glyph { anchors.centerIn: parent; path: Icons.close; size: 12; stroke: 2.4; color: shut.containsMouse ? Theme.night : Theme.text }
        MouseArea { id: shut; anchors.fill: parent; hoverEnabled: true; onClicked: Desk.closeWindow(view.toplevel) }
    }
}
