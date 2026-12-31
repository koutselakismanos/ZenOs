import QtQuick
import qs.core

// One thing that was copied: a picture, a colour, a link or up to two lines of text.
Rectangle {
    id: root
    property var item
    property bool selected
    signal hovered(point at)
    signal chosen()

    readonly property bool picture: item.kind === "image"
    readonly property string body: (item.text ?? "").trim()
    readonly property bool code: item.kind === "color" || item.kind === "text"
        && /[{};]\s*$|^\s*(\$ |sudo |git |cd |ls |dnf |npm |const |let |def |class |import |#include|<\/?\w+)|=>|\)\s*\{|^ {4}|\t/m.test(item.text)

    height: picture ? 76 : Math.max(46, words.implicitHeight + 22)
    radius: 12
    color: selected ? Theme.fill : "transparent"

    // The picture, the colour itself, or a small icon.
    Item {
        id: tile
        x: 12
        width: root.picture ? 108 : 32
        height: root.picture ? 62 : 32
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            anchors.fill: parent
            radius: root.picture ? 8 : 9
            color: root.item.kind === "color" ? hex(root.body) : Theme.line
            border { width: root.item.kind === "color" ? 1 : 0; color: Theme.edge }
            // Qt reads eight digits as alpha first; the web writes it last.
            function hex(s) { return s.length === 9 ? "#" + s.slice(7) + s.slice(1, 7) : s }
        }
        Image {
            visible: root.picture
            anchors { fill: parent; margins: 3 }
            source: root.picture ? "file://" + root.item.thumb : ""
            sourceSize.width: 216
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }
        Glyph {
            visible: !root.picture && root.item.kind !== "color"
            anchors.centerIn: parent
            size: 18
            path: root.item.kind === "link"
                ? "M10 14a4 4 0 0 0 5.700 0l3-3a4 4 0 0 0-5.700-5.700l-1 1M14 10a4 4 0 0 0-5.700 0l-3 3A4 4 0 0 0 11 18.700l1-1"
                : "M5 7h14M5 12h14M5 17h9"
        }
    }
    Label {
        id: words
        anchors { left: tile.right; leftMargin: 13; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        text: root.picture ? `Picture, ${root.item.width} × ${root.item.height}` : root.body
        quiet: root.picture
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        maximumLineCount: 2
        font.family: root.code ? "monospace" : Theme.font
        font.pixelSize: root.code ? 14 : 15
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: mouse => root.hovered(mapToItem(null, mouse.x, mouse.y))
        onClicked: root.chosen()
    }
}
