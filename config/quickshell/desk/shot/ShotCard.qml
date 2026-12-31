import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

// The small preview at the bottom right after a screenshot.
PanelWindow {
    id: win
    property bool active
    property string file: ""

    WlrLayershell.namespace: "desk-shot-card"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors { bottom: true; right: true }
    implicitWidth: 278
    implicitHeight: card.height + 32
    visible: file !== ""
    color: "transparent"

    Connections {
        target: Shots
        function onTaken() {
            win.file = win.active ? Shots.file : "";
            if (win.file) { slide.restart(); away.restart() }
        }
        function onFileChanged() { if (!Shots.file) win.file = "" }
    }
    Timer { id: away; interval: 5000; running: false; onTriggered: win.file = "" }

    function url(path) { return "file://" + path.split("/").map(encodeURIComponent).join("/").replace(/'/g, "%27") }
    function done(command) { Quickshell.execDetached(command); file = "" }
    function open() { done(["xdg-open", file]) }
    function reveal() {
        done(["sh", "-c", 'gdbus call --session --dest org.freedesktop.FileManager1 --object-path /org/freedesktop/FileManager1 --method org.freedesktop.FileManager1.ShowItems "[\'$1\']" "" || xdg-open "$2"',
            "sh", url(file), file.slice(0, file.lastIndexOf("/"))]);
    }
    function remove() { done(["gio", "trash", "--", file]) }

    Rectangle {
        id: card
        x: 4
        y: 12
        width: 260
        height: column.height + 16
        radius: 14
        color: Theme.pane
        border { width: 1; color: Theme.edge }

        NumberAnimation { id: slide; target: card; property: "x"; from: 278; to: 4; duration: Theme.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }
        // Resting the pointer on the card keeps it.
        HoverHandler { onHoveredChanged: if (hovered) away.stop(); else if (win.file) away.restart() }

        Column {
            id: column
            x: 8
            y: 8
            width: parent.width - 16
            spacing: 8

            Rectangle {
                width: parent.width
                height: 146
                radius: 8
                color: Theme.fill
                Image {
                    anchors { fill: parent; margins: 3 }
                    source: win.file ? win.url(win.file) : ""
                    sourceSize.width: 520
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    cache: false
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.open() }
            }
            Label { x: 4; text: "Saved and copied"; weight: 600 }
            Row {
                spacing: 6
                Repeater {
                    model: [{ text: "Show in Files", run: () => win.reveal() }, { text: "Delete", run: () => win.remove() }]
                    Rectangle {
                        required property var modelData
                        width: (column.width - 6) / 2
                        height: 32
                        radius: 8
                        color: area.containsMouse ? Theme.hover : Theme.fill
                        Label { anchors.centerIn: parent; text: modelData.text; font.pixelSize: 14; weight: 600 }
                        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: modelData.run() }
                    }
                }
            }
        }
    }
}
