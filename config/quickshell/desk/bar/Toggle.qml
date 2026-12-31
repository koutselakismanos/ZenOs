import QtQuick
import qs.core

Tap {
    id: root
    property string icon
    property string name
    property string detail
    property bool on: false
    property bool available: true
    readonly property color ink: on ? "white" : Theme.dim

    height: 48
    radius: 15
    idle: on ? Theme.accent : Theme.fill
    over: !available ? Theme.fill : on ? Qt.lighter(Theme.accent, 1.1) : Theme.hover
    enabled: available
    opacity: available ? 1 : .8

    Glyph { x: 16; anchors.verticalCenter: parent.verticalCenter; path: root.icon; color: root.ink; size: 20 }
    Column {
        x: 46
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - 10
        Label { width: parent.width; text: root.name; color: root.ink; weight: 500 }
        Label { width: parent.width; visible: text !== ""; text: root.detail; color: root.ink; opacity: .85; font.pixelSize: 13 }
    }
}
