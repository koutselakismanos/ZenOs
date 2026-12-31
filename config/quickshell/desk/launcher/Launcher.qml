import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

PanelWindow {
    id: win
    // Read once: showing a window re-announces its screen, which would loop the binding.
    property string monitor
    Component.onCompleted: { monitor = screen.name; }
    readonly property bool open: Desk.view === "launcher" && monitor === Desk.monitorName

    WlrLayershell.namespace: "desk-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    margins.left: Theme.barWidth
    visible: open
    color: "transparent"

    // Focus only sticks once this window is gone, so the chosen action waits a moment.
    function leave(action, delay) { after.action = action; after.interval = delay; Desk.dismiss(); after.restart() }
    Timer { id: after; property var action; onTriggered: action() }

    // Lives here, not in the Finder: a chosen action runs after the Finder is gone.
    readonly property Sources sources: Sources {}

    Loader {
        anchors.fill: parent
        active: win.open
        focus: true
        sourceComponent: Finder { window: win }
    }
}
