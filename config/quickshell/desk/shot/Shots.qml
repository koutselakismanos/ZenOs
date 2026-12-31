pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The newest screenshot, for the preview card. screenshot.sh reports it here.
Singleton {
    id: root

    property string file: ""
    signal taken()
    function show(path) { file = path; taken() }
    function hide() { file = "" }

    // For screenshot.sh: qs -c desk ipc call shot saved /path/to.png
    IpcHandler {
        target: "shot"
        function saved(path: string): void { root.show(path) }
        function hide(): void { root.hide() }
    }
}
