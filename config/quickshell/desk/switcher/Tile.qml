import QtQuick
import qs.core
import qs.launcher

Rectangle {
    id: root
    property var toplevel
    property string name
    property bool selected
    signal chosen()

    width: 128
    height: 134
    radius: 14
    color: selected ? Theme.hover : area.containsMouse ? Theme.fill : "transparent"
    border { width: selected ? 2 : 0; color: Theme.accent }

    AppIcon { y: 15; size: 60; anchors.horizontalCenter: parent.horizontalCenter; source: Desk.appIcon(root.toplevel) }
    Label {
        x: 8
        y: 84
        width: parent.width - 16
        horizontalAlignment: Text.AlignHCenter
        text: root.name
        weight: 600
    }
    Label {
        readonly property int n: root.toplevel.workspace?.id ?? 0
        x: 8
        y: 105
        width: parent.width - 16
        horizontalAlignment: Text.AlignHCenter
        text: root.toplevel.workspace?.name === "desktop" ? "On the desktop" : n <= 0 ? "Scratchpad" : Desk.title(n) ? n + " " + Desk.title(n) : "Workspace " + n
        quiet: true
        font.pixelSize: 14
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: root.chosen() }
}
