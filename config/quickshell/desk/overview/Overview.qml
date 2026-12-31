import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

PanelWindow {
    id: win
    // Read once: showing a window re-announces its screen, which would loop the binding.
    property string monitor
    Component.onCompleted: monitor = screen.name
    readonly property bool open: Desk.view === "overview" && monitor === Desk.monitorName

    WlrLayershell.namespace: "desk-overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    margins.left: Theme.barWidth
    visible: open
    color: "transparent"

    // Focus only sticks once this window is gone, so what follows waits a moment.
    function leave(action) { Desk.dismiss(); after.action = action; after.restart() }
    Timer { id: after; property var action; interval: 50; onTriggered: action() }

    Loader {
        anchors.fill: parent
        active: win.open
        focus: true
        sourceComponent: Board { window: win }
    }
}
