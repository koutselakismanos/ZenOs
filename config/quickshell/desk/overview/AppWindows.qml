import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

// Every window of the app in use, from all workspaces.
PanelWindow {
    id: win
    // Read once: showing a window re-announces its screen, which would loop the binding.
    property string monitor
    Component.onCompleted: monitor = screen.name
    readonly property bool open: Desk.view === "appwindows" && monitor === Desk.monitorName

    WlrLayershell.namespace: "desk-appwindows"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    margins.left: Theme.barWidth
    visible: open
    color: "transparent"

    // Focus only sticks once this window is gone, so what follows waits a moment.
    function pick(t) { Desk.dismiss(); after.target = t; after.restart() }
    Timer { id: after; property var target; interval: 50; onTriggered: Desk.focusWindow(target) }

    Loader {
        anchors.fill: parent
        active: win.open
        focus: true
        sourceComponent: WindowGrid { window: win }
    }
}
