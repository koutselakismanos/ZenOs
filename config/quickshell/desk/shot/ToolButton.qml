import QtQuick
import qs.core

Rectangle {
    id: root
    property alias text: label.text
    property string icon
    property bool on: false
    signal clicked()

    width: icon ? height : label.implicitWidth + 30
    height: 42
    radius: 10
    color: on ? Theme.accent : area.containsMouse ? Theme.hover : "transparent"

    Label { id: label; anchors.centerIn: parent; weight: 600; color: root.on ? "white" : Theme.text }
    Glyph { anchors.centerIn: parent; visible: !!root.icon; path: root.icon; size: 16 }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: root.clicked() }
}
