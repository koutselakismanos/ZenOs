import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "desk-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "#2b3a55"
    Image {
        anchors.fill: parent
        source: Quickshell.shellPath(Theme.light ? "assets/wall-day.jpg" : "assets/wall-dusk.jpg")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}
