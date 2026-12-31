pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history, through zen-clips.
Singleton {
    id: root

    // Newest first: { id, kind: "text" | "link" | "color" | "image", text or thumb, width, height }
    property var items: []
    property bool loaded: false
    signal copied(bool ok)

    readonly property string tool: Quickshell.env("HOME") + "/.local/bin/zen"

    // Safe to call again: only one watcher runs.
    function start() { Quickshell.execDetached([tool, "clips", "watch"]) }
    function load() { list.running = true }
    function copy(id) { copier.command = [tool, "clips", "copy", id]; copier.running = true }
    function remove(id) { items = items.filter(i => i.id !== id); Quickshell.execDetached([tool, "clips", "delete", id]) }
    function clear() { items = []; Quickshell.execDetached([tool, "clips", "clear"]) }

    Process {
        id: list
        command: [root.tool, "clips", "list"]
        stdout: StdioCollector {
            onStreamFinished: { try { root.items = JSON.parse(text) } catch (e) { root.items = [] } root.loaded = true }
        }
    }
    Process { id: copier; onExited: code => root.copied(code === 0) }
}
