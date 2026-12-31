pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Recent files and the trash, both read by `zen files`. Read when asked and after each change, never on a timer.
Singleton {
    id: root

    property var recent: []      // [{ path, name, size, time, kind, thumb }]
    property var trash: []       // [{ id, name, from, time, kind, thumb }]
    property int trashCount: 0

    property var queue: []
    property bool stale: false

    function command(args) { return [Quickshell.env("HOME") + "/.local/bin/zen", "files", ...args] }
    function refresh() {
        if (lister.running || bin.running) stale = true;
        else { lister.running = true; bin.running = true }
    }
    function again() { if (stale && !lister.running && !bin.running) { stale = false; refresh() } }

    // Changes run one after another.
    function act(args) { queue.push(args); next() }
    function next() {
        if (worker.running || !queue.length) return;
        worker.command = command(queue.shift());
        worker.running = true;
    }

    function open(path) { Quickshell.execDetached(["gio", "open", path]) }
    // The folder a file is in, or the Downloads folder.
    function reveal(path) { Quickshell.execDetached(command(path ? ["reveal", path] : ["reveal"])) }
    function moveToTrash(paths) { if (paths.length) act(["trash", ...paths]) }
    function restore(id) { act(["restore", id]) }
    function empty() { act(["empty"]) }

    function parse(text, then) { try { then(JSON.parse(text)) } catch (e) { console.warn("zen files:", e) } }

    Process {
        id: lister
        command: root.command(["recent"])
        stdout: StdioCollector { onStreamFinished: root.parse(text, o => root.recent = o) }
        onRunningChanged: if (!running) Qt.callLater(root.again)
    }
    Process {
        id: bin
        command: root.command(["trash-list"])
        stdout: StdioCollector { onStreamFinished: root.parse(text, o => { root.trash = o.items; root.trashCount = o.count }) }
        onRunningChanged: if (!running) Qt.callLater(root.again)
    }
    Process {
        id: worker
        stderr: StdioCollector { onStreamFinished: if (text.trim()) console.warn("zen files:", text.trim()) }
        onRunningChanged: if (!running) Qt.callLater(() => { root.next(); root.refresh() })
    }
}
