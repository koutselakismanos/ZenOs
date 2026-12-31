import QtQuick
import qs.core
import qs.bar
import qs.hints

// One result, with the group's name above the first of its group.
Item {
    id: root
    property var row
    property bool heading
    property bool selected
    property bool armed
    signal hovered(point at)
    signal chosen()

    height: (heading ? 30 : 0) + 46

    Label {
        visible: root.heading
        x: 12
        y: 8
        text: root.row.group
        quiet: true
        font.pixelSize: 14
        weight: 600
    }

    Rectangle {
        y: parent.height - 46
        width: parent.width
        height: 46
        radius: 12
        color: root.selected ? Theme.fill : "transparent"

        Item {
            id: tile
            x: 12
            width: 32
            height: 32
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                anchors.fill: parent
                visible: root.row.image === undefined && !root.row.wall
                radius: 9
                color: Theme.line
                Label { anchors.centerIn: parent; visible: !!root.row.number; text: root.row.number ?? ""; weight: 700; font.pixelSize: 16 }
                Glyph { anchors.centerIn: parent; visible: !!root.row.icon; path: root.row.icon ?? ""; size: 19 }
            }
            Swatch { visible: !!root.row.wall; wall: root.row.wall ?? "aegean" }
            AppIcon { visible: root.row.image !== undefined; source: root.row.image ?? "" }
        }
        Label {
            id: title
            anchors { left: tile.right; leftMargin: 13; verticalCenter: parent.verticalCenter }
            width: Math.min(implicitWidth, hint.x - x - 12)
            text: root.armed ? "Press Enter again to " + root.row.confirm : root.row.title
            font.pixelSize: 16
            weight: 600
        }
        Label {
            anchors { left: title.right; leftMargin: 10; baseline: title.baseline }
            width: Math.max(0, hint.x - x - 12)
            text: root.armed ? "" : root.row.sub ?? ""
            quiet: true
        }
        Keycap {
            id: hint
            quiet: true
            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
            visible: !!root.row.hint
            text: root.row.hint ?? ""
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onPositionChanged: mouse => root.hovered(mapToItem(null, mouse.x, mouse.y))
            onClicked: root.chosen()
        }
    }
}
