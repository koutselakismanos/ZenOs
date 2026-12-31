import QtQuick
import qs.core

// A month, Monday first. Arrows appear on hover or keyboard focus.
Item {
    id: root
    property date today
    property int offset: 0
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property int lead: (month.getDay() + 6) % 7
    readonly property int days: new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate()

    height: 30 + grid.height

    HoverHandler { id: hover }

    Item {
        width: parent.width
        height: 30
        opacity: hover.hovered || root.offset || previous.activeFocus || next.activeFocus ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.quick } }
        Tap {
            id: previous
            width: 24; height: 24; y: 3
            onClicked: root.offset--
            Glyph { anchors.centerIn: parent; path: Icons.left; size: 16; color: Theme.dim }
        }
        Label { anchors.horizontalCenter: parent.horizontalCenter; y: 6; text: Qt.formatDate(root.month, "MMMM yyyy"); quiet: true; font.pixelSize: 13 }
        Tap {
            id: next
            width: 24; height: 24; y: 3
            anchors.right: parent.right
            onClicked: root.offset++
            Glyph { anchors.centerIn: parent; path: Icons.right; size: 16; color: Theme.dim }
        }
    }

    Grid {
        id: grid
        y: 30
        columns: 7
        rowSpacing: 4
        readonly property real cell: root.width / 7

        Repeater {
            model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
            Label { required property string modelData; text: modelData; quiet: true; width: grid.cell; height: 26; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter }
        }
        Repeater {
            model: root.lead + root.days
            Item {
                id: day
                required property int index
                readonly property int number: index - root.lead + 1
                readonly property bool current: !root.offset && number === root.today.getDate()
                width: grid.cell
                height: 28
                Rectangle { anchors.centerIn: parent; width: 28; height: 28; radius: 14; color: Theme.accent; visible: day.current }
                Label {
                    anchors.centerIn: parent
                    text: day.number > 0 ? day.number : ""
                    color: day.current ? "white" : Theme.text
                    font.pixelSize: 14
                    font.features: ({ tnum: 1 })
                    weight: day.current ? 600 : 420
                }
            }
        }
    }
}
