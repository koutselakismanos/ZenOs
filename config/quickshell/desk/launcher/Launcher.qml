import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

PanelWindow {
    id: win
    WlrLayershell.namespace: "desk-launcher"
    visible: false
    color: "transparent"
}
