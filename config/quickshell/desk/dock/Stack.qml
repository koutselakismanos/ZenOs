import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import qs.core
import qs.services

// The pop-up above the right end of the dock: recent files, or what is in the trash.
Item {
    id: root
    property string kind: "files"
    property bool confirm: false
    readonly property bool files: kind === "files"
    readonly property var list: files ? Files.recent : Files.trash

    signal done()
    // A row being dragged; x and y are in window coordinates.
    signal dragged(var file, real x, real y)
    signal dropped(var file, real x, real y)

    onKindChanged: confirm = false

    width: 330
    height: column.height + 16

    function url(path) { return "file://" + path.split("/").map(encodeURIComponent).join("/") }
    function oneLine(text) { return text.replace(/\s+/g, " ") }
    function size(n) {
        if (n < 1000) return n + " B";
        const units = ["KB", "MB", "GB", "TB"];
        let i = -1;
        do { n /= 1000; i++ } while (n >= 999.5 && i < 3);
        return (n < 9.95 && i ? n.toFixed(1) : Math.round(n)) + " " + units[i];
    }
    function when(seconds) {
        const then = new Date(seconds * 1000), now = new Date();
        const days = Math.round((new Date(now.getFullYear(), now.getMonth(), now.getDate()) - new Date(then.getFullYear(), then.getMonth(), then.getDate())) / 86400000);
        if (days <= 0) return "today";
        if (days === 1) return "yesterday";
        if (days < 7) return Qt.formatDate(then, "dddd");
        return Qt.formatDate(then, then.getFullYear() === now.getFullYear() ? "d MMM" : "d MMM yyyy");
    }
    function detail(file) {
        if (files) return (file.kind === "Folder" ? "Folder" : size(file.size)) + ", " + when(file.time);
        const from = file.from === Quickshell.env("HOME") ? "Home" : file.from.split("/").pop() || "/";
        return "From " + oneLine(from) + ", " + when(file.time);
    }

    // A small button with words or an icon.
    component Choice: Rectangle {
        id: choice
        property string text
        property color ink: Theme.text
        property color rest: "transparent"
        signal clicked()
        height: 36
        radius: 10
        color: over.hovered && rest.a === 0 ? Theme.hover : rest
        opacity: over.hovered && rest.a > 0 ? .85 : 1
        Label { anchors.centerIn: parent; text: choice.text; color: choice.ink; weight: 600; font.pixelSize: 14 }
        HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
        TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: choice.clicked() }
    }

    RectangularShadow {
        anchors.fill: parent
        radius: 20
        blur: 36
        offset.y: 12
        spread: -4
        color: Qt.rgba(0, 0, 0, Theme.light ? .22 : .42)
    }
    Rectangle {
        anchors.fill: parent
        radius: 20
        color: Theme.solid
        border { width: 1; color: Theme.edge }
    }
    // A click on the pop-up stays in it.
    MouseArea { anchors.fill: parent }

    Column {
        id: column
        x: 8
        y: 8
        width: parent.width - 16

        Label {
            text: root.files ? "Recent files" : "Trash"
            quiet: true
            weight: 500
            font.pixelSize: 14
            leftPadding: 10
            height: 32
        }

        Repeater {
            model: root.list
            Rectangle {
                id: row
                required property var modelData
                width: column.width
                height: 52
                radius: 11
                color: over.hovered ? Theme.fill : "transparent"

                HoverHandler { id: over; cursorShape: root.files ? Qt.PointingHandCursor : Qt.ArrowCursor }
                MouseArea {
                    anchors.fill: parent
                    enabled: root.files
                    preventStealing: true
                    property point from
                    property bool moved
                    onPressed: mouse => { from = Qt.point(mouse.x, mouse.y); moved = false }
                    onPositionChanged: mouse => {
                        if (Math.hypot(mouse.x - from.x, mouse.y - from.y) > 8) moved = true;
                        if (!moved) return;
                        const p = mapToItem(null, mouse.x, mouse.y);
                        root.dragged(row.modelData, p.x, p.y);
                    }
                    onReleased: mouse => {
                        const p = mapToItem(null, mouse.x, mouse.y);
                        if (moved) root.dropped(row.modelData, p.x, p.y);
                        else if (containsMouse) { Files.open(row.modelData.path); root.done() }
                    }
                    onCanceled: root.dropped(null, 0, 0)
                }

                ClippingRectangle {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: 38
                    height: 38
                    radius: 7
                    color: Theme.fill
                    Label {
                        anchors.centerIn: parent
                        visible: picture.status !== Image.Ready
                        text: row.modelData.kind
                        quiet: true
                        weight: 700
                        font.pixelSize: row.modelData.kind.length > 4 ? 10 : 11
                    }
                    Image {
                        id: picture
                        anchors.fill: parent
                        source: row.modelData.thumb ? root.url(row.modelData.thumb) : ""
                        sourceSize.width: 96
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }
                Column {
                    x: 60
                    anchors.verticalCenter: parent.verticalCenter
                    width: row.width - x - (root.files ? 44 : 90)
                    Label { width: parent.width; text: root.oneLine(row.modelData.name); elide: Text.ElideMiddle; weight: 500 }
                    Label { width: parent.width; text: root.detail(row.modelData); quiet: true; font.pixelSize: 13 }
                }
                Choice {
                    visible: !root.files
                    anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                    width: 80
                    height: 32
                    text: "Put back"
                    ink: Theme.accentText
                    onClicked: Files.restore(row.modelData.id)
                }
                Choice {
                    visible: root.files && over.hovered
                    anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                    width: 32
                    height: 32
                    radius: 8
                    onClicked: Files.moveToTrash([row.modelData.path])
                    Glyph { anchors.centerIn: parent; path: DockIcons.bin; color: Theme.dim; size: 17 }
                }
            }
        }

        Label {
            visible: !root.list.length
            width: parent.width
            text: root.files ? "No files yet. New downloads show up here." : Files.trashCount ? "" : "The trash is empty. Drag a file here to delete it."
            quiet: true
            wrapMode: Text.Wrap
            padding: 10
        }
        Label {
            visible: !root.files && Files.trashCount > Files.trash.length
            text: "and " + (Files.trashCount - Files.trash.length) + " more"
            quiet: true
            font.pixelSize: 13
            leftPadding: 10
            height: 28
        }

        Item { width: 1; height: 4 }
        Choice {
            visible: root.files
            width: parent.width
            text: "Open the Downloads folder"
            ink: Theme.accentText
            onClicked: { Files.reveal(); root.done() }
        }
        Choice {
            visible: !root.files && Files.trashCount > 0 && !root.confirm
            width: parent.width
            text: "Empty the trash"
            ink: Theme.accentText
            onClicked: root.confirm = true
        }
        Column {
            visible: !root.files && Files.trashCount > 0 && root.confirm
            width: parent.width
            spacing: 8
            Label {
                width: parent.width
                text: Files.trashCount > 1 ? `Delete these ${Files.trashCount} files for good?` : "Delete this file for good?"
                wrapMode: Text.Wrap
                leftPadding: 10
                topPadding: 4
                weight: 500
            }
            Row {
                x: 4
                spacing: 6
                Choice { width: (column.width - 14) / 2; text: "Keep"; rest: Theme.fill; onClicked: root.confirm = false }
                Choice { width: (column.width - 14) / 2; text: "Delete"; rest: Theme.danger; ink: "#ffffff"; onClicked: { root.confirm = false; Files.empty() } }
            }
            Item { width: 1; height: 1 }
        }
        Choice {
            visible: !root.files && !root.confirm
            width: parent.width
            text: "Open the trash"
            ink: Theme.accentText
            onClicked: { Files.open("trash:///"); root.done() }
        }
    }
}
