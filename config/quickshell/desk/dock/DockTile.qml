import QtQuick
import qs.core

// A coloured dock tile, lit from above.
Rectangle {
    id: root
    property color tint
    property alias path: glyph.path

    width: 42
    height: 42
    radius: 12
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.lighter(root.tint, 1.22) }
        GradientStop { position: 1; color: Qt.darker(root.tint, 1.08) }
    }
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "transparent"
        border { width: 1; color: Qt.rgba(1, 1, 1, .22) }
    }
    Glyph { id: glyph; anchors.centerIn: parent; color: "#ffffff"; size: 25; stroke: 1.8 }
}
