pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.core

// Which pop-up is open above the dock, and on which monitor. One for all docks.
Singleton {
    id: root

    property string stack: ""     // "", "files" or "trash"
    property string monitor: ""

    function open(name, on) {
        if (name) { Desk.dismiss(); monitor = on }
        stack = name;
    }
    function toggle(name, on) { open(stack === name && monitor === on ? "" : name, on) }

    Connections {
        target: Desk
        function onViewChanged() { if (Desk.view) root.stack = "" }
        function onPaneChanged() { if (Desk.pane) root.stack = "" }
    }

    // For hot keys and tests: qs -c desk ipc call dock stack files
    IpcHandler {
        target: "dock"
        function stack(name: string): void { root.open(name === "files" || name === "trash" ? name : "", Desk.monitorName) }
    }
}
