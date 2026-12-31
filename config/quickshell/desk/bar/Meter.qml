import QtQuick
import qs.core

Column {
    id: root
    property string name
    property string value
    property real fill
    property color bar: Theme.dim

    width: parent.width
    spacing: 7
    bottomPadding: 14

    Item {
        width: parent.width
        height: label.height
        Label { id: label; text: root.name }
        Label { text: root.value; anchors.right: parent.right; weight: 500; font.features: ({ tnum: 1 }) }
    }
    Rectangle {
        width: parent.width
        height: 5
        radius: 2.5
        color: Theme.fill
        Rectangle { width: parent.width * Math.max(0, Math.min(1, root.fill || 0)); height: 5; radius: 2.5; color: root.bar }
    }
}
