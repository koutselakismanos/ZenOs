import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

PanelWindow {
    id: win
    WlrLayershell.namespace: "desk-switcher"
    visible: false
    color: "transparent"
}
