import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

PanelWindow {
    id: win
    WlrLayershell.namespace: "desk-bar"
    anchors { left: true; top: true; bottom: true }
    implicitWidth: Theme.barWidth
    color: Theme.shell
    Label { text: Desk.current + "/" + Desk.count; anchors.centerIn: parent }
    Glyph { path: Icons.bell; anchors.horizontalCenter: parent.horizontalCenter; y: 20 }
}
